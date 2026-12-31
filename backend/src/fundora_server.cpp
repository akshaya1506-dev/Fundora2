#include "fundora_server.hpp"
#include "fundora_security.hpp"

#include <json/json.h>
#include <curl/curl.h>

#include <sstream>

namespace fundora {

namespace {

std::string serialize_json(const Json::Value& value) {
    Json::StreamWriterBuilder builder;
    builder["indentation"] = "";
    return Json::writeString(builder, value);
}

bool parse_json_body(const std::string& raw, Json::Value& root, std::string& error) {
    Json::CharReaderBuilder builder;
    std::istringstream stream(raw);
    return Json::parseFromStream(builder, stream, &root, &error);
}

ApiResponse json_error(int code, const std::string& message) {
    Json::Value payload;
    payload["status"] = "error";
    payload["message"] = message;
    return {code, "application/json", serialize_json(payload)};
}

std::string extract_bearer_token(const std::string& header) {
    const std::string prefix = "Bearer ";
    if (header.rfind(prefix, 0) != 0) return "";
    return header.substr(prefix.size());
}

std::string col_text(sqlite3_stmt* stmt, int idx) {
    const unsigned char* txt = sqlite3_column_text(stmt, idx);
    return txt != nullptr ? reinterpret_cast<const char*>(txt) : "";
}

struct SessionUser {
    bool valid = false;
    int id = 0;
    std::string email;
    std::string name;
    std::string role;
};

SessionUser lookup_session(sqlite3* db, const std::string& token) {
    if (db == nullptr || token.empty()) return {};
    const char* sql =
        "SELECT u.id, u.email, u.name, u.role "
        "FROM sessions s JOIN users u ON s.user_id = u.id "
        "WHERE s.token = ? LIMIT 1;";
    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return {};
    }
    sqlite3_bind_text(stmt, 1, token.c_str(), -1, SQLITE_TRANSIENT);
    SessionUser user;
    if (sqlite3_step(stmt) == SQLITE_ROW) {
        user.valid = true;
        user.id = sqlite3_column_int(stmt, 0);
        user.email = col_text(stmt, 1);
        user.name = col_text(stmt, 2);
        user.role = col_text(stmt, 3);
    }
    sqlite3_finalize(stmt);
    return user;
}

} // namespace

FundoraServer::FundoraServer(ServerConfig config)
    : config_(std::move(config)) {
    if (init_database()) {
        seed_initial_data();
    }
}

FundoraServer::~FundoraServer() {
    if (db_ != nullptr) {
        sqlite3_close(db_);
        db_ = nullptr;
    }
}

const ServerConfig& FundoraServer::config() const noexcept {
    return config_;
}

bool FundoraServer::exec_sql(const char* sql) const {
    if (db_ == nullptr) return false;
    char* err = nullptr;
    const int rc = sqlite3_exec(db_, sql, nullptr, nullptr, &err);
    if (err != nullptr) {
        sqlite3_free(err);
    }
    return rc == SQLITE_OK;
}

bool FundoraServer::init_database() {
    const int rc = sqlite3_open_v2(
        config_.database_path.c_str(),
        &db_,
        SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE,
        nullptr
    );
    if (rc != SQLITE_OK) {
        if (db_ != nullptr) {
            sqlite3_close(db_);
            db_ = nullptr;
        }
        return false;
    }

    const char* schema =
        "PRAGMA foreign_keys = ON;"
        "CREATE TABLE IF NOT EXISTS users ("
        "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  name TEXT NOT NULL,"
        "  email TEXT NOT NULL UNIQUE,"
        "  phone TEXT NOT NULL,"
        "  password_hash TEXT NOT NULL,"
        "  role TEXT NOT NULL DEFAULT 'member',"
        "  community_name TEXT NOT NULL DEFAULT 'Neighborhood Chit'"
        ");"
        "CREATE TABLE IF NOT EXISTS sessions ("
        "  token TEXT PRIMARY KEY,"
        "  user_id INTEGER NOT NULL,"
        "  created_at TEXT NOT NULL DEFAULT (datetime('now')),"
        "  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE"
        ");"
        "CREATE TABLE IF NOT EXISTS communities ("
        "  id TEXT PRIMARY KEY,"
        "  name TEXT NOT NULL,"
        "  invite_code TEXT NOT NULL UNIQUE,"
        "  description TEXT NOT NULL,"
        "  city TEXT NOT NULL,"
        "  pooled_amount REAL NOT NULL DEFAULT 0,"
        "  target_pool REAL NOT NULL DEFAULT 50000,"
        "  member_count INTEGER NOT NULL DEFAULT 1"
        ");"
        "CREATE TABLE IF NOT EXISTS funds ("
        "  id TEXT PRIMARY KEY,"
        "  name TEXT NOT NULL,"
        "  category TEXT NOT NULL,"
        "  target_amount REAL NOT NULL,"
        "  current_balance REAL NOT NULL DEFAULT 0,"
        "  allocated_amount REAL NOT NULL DEFAULT 0"
        ");"
        "CREATE TABLE IF NOT EXISTS contributions ("
        "  id TEXT PRIMARY KEY,"
        "  member_name TEXT NOT NULL,"
        "  community_name TEXT NOT NULL,"
        "  amount REAL NOT NULL,"
        "  date_label TEXT NOT NULL,"
        "  payment_reference TEXT NOT NULL,"
        "  receipt_file TEXT NOT NULL,"
        "  status TEXT NOT NULL DEFAULT 'pending'"
        ");"
        "CREATE TABLE IF NOT EXISTS expenses ("
        "  id TEXT PRIMARY KEY,"
        "  category TEXT NOT NULL,"
        "  amount REAL NOT NULL,"
        "  date_label TEXT NOT NULL,"
        "  description TEXT NOT NULL,"
        "  receipt_file TEXT,"
        "  approved_by TEXT NOT NULL DEFAULT 'Awaiting review',"
        "  approval_status TEXT NOT NULL DEFAULT 'pending',"
        "  review_reason TEXT NOT NULL DEFAULT ''"
        ");";

    return exec_sql(schema);
}

void FundoraServer::seed_initial_data() {
    if (db_ == nullptr) return;

    sqlite3_stmt* count_stmt = nullptr;
    int user_count = 0;
    if (sqlite3_prepare_v2(db_, "SELECT COUNT(*) FROM users;", -1, &count_stmt, nullptr) == SQLITE_OK) {
        if (sqlite3_step(count_stmt) == SQLITE_ROW) {
            user_count = sqlite3_column_int(count_stmt, 0);
        }
        sqlite3_finalize(count_stmt);
    }

    if (user_count == 0) {
        const auto insert_user = [this](const char* name, const char* email, const char* phone,
                                        const char* pw, const char* role, const char* community) {
            const char* sql =
                "INSERT INTO users (name, email, phone, password_hash, role, community_name) "
                "VALUES (?, ?, ?, ?, ?, ?);";
            sqlite3_stmt* stmt = nullptr;
            if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
                const auto hash = security::hash_password(pw);
                sqlite3_bind_text(stmt, 1, name, -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 2, email, -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, phone, -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, hash.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 5, role, -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 6, community, -1, SQLITE_TRANSIENT);
                sqlite3_step(stmt);
                sqlite3_finalize(stmt);
            }
        };

        insert_user("Asha Rao", "member@fundora.app", "+919876543210", "secret123", "administrator", "Neighborhood Chit");
        insert_user("Meera Nair", "viewer@fundora.app", "+919900155678", "member123", "member", "Neighborhood Chit");
    }

    exec_sql(
        "INSERT OR IGNORE INTO communities (id, name, invite_code, description, city, pooled_amount, target_pool, member_count) VALUES "
        "('c1', 'Neighborhood Chit', 'FND-1024', 'Monthly community savings & rotating payout circle.', 'Bengaluru', 96000, 120000, 4),"
        "('c2', 'Festival Savings Circle', 'FND-2048', 'Seasonal pooled savings for annual celebrations.', 'Pune', 32500, 50000, 3),"
        "('c3', 'College Alumni Fund', 'FND-3096', 'Scholarship and reunion support reserve.', 'Chennai', 20000, 45000, 2);"
        "INSERT OR IGNORE INTO funds (id, name, category, target_amount, current_balance, allocated_amount) VALUES "
        "('f1', 'Neighborhood Chit Pool', 'Savings', 120000, 96000, 62000),"
        "('f2', 'Emergency Reserve Fund', 'Emergency', 60000, 32500, 15000),"
        "('f3', 'Festival Savings Pool', 'Community Event', 45000, 20000, 8000);"
        "INSERT OR IGNORE INTO contributions (id, member_name, community_name, amount, date_label, payment_reference, receipt_file, status) VALUES "
        "('ctr-101', 'Asha Rao', 'Neighborhood Chit', 5000, '31-12-2026', 'UPI-4361982014', 'receipt_asha_dec26.pdf', 'verified'),"
        "('ctr-102', 'Rohan Kulkarni', 'Neighborhood Chit', 5000, '30-12-2026', 'IMPS-9920148871', 'receipt_rohan_dec26.png', 'pending'),"
        "('ctr-103', 'Sneha Deshmukh', 'Festival Savings Circle', 2500, '29-12-2026', 'UPI-4359102248', 'receipt_sneha_fest.pdf', 'verified');"
        "INSERT OR IGNORE INTO expenses (id, category, amount, date_label, description, receipt_file, approved_by, approval_status, review_reason) VALUES "
        "('exp-101', 'Venue', 8500, '30-12-2026', 'Community Hall Booking for annual meetup', 'receipt_hall_booking.pdf', 'Administrator', 'approved', 'Verified invoice matches budget limit.'),"
        "('exp-102', 'Medical', 7500, '28-12-2026', 'Medical Aid Payout for member emergency', 'hospital_bill_dec26.png', 'Awaiting review', 'pending', ''),"
        "('exp-103', 'Audit', 2400, '22-12-2026', 'Quarterly Audit & Record Fee', 'audit_invoice_q4.pdf', 'Treasurer', 'approved', 'Recurring quarterly compliance charge.');"
    );
}

bool FundoraServer::check_database_connection(std::string* error_out) const {
    if (db_ == nullptr) {
        if (error_out != nullptr) *error_out = "SQLite database not initialized";
        return false;
    }
    return true;
}

ApiResponse FundoraServer::handle_request(
    const std::string& method,
    const std::string& path,
    const std::string& body,
    const std::string& authorization_header
) const {
    if (method == "OPTIONS") {
        return {204, "text/plain", ""};
    }

    if (method == "GET" && (path == "/api/health" || path == "/health")) {
        Json::Value payload;
        payload["status"] = "ok";
        payload["service"] = "fundora-backend";
        payload["sqlite_version"] = sqlite3_libversion();
        payload["curl_version"] = curl_version();
        payload["password_hashing"] = "PBKDF2-HMAC-SHA256";
        payload["database_connected"] = db_ != nullptr;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/version") {
        Json::Value languages(Json::arrayValue);
        languages.append("en");
        languages.append("ta");

        Json::Value locale;
        locale["country"] = "India";
        locale["currency"] = "INR";
        locale["currency_symbol"] = "₹";
        locale["dial_code"] = "+91";
        locale["date_format"] = "DD-MM-YYYY";
        locale["timezone"] = "Asia/Kolkata";
        locale["languages"] = languages;

        Json::Value payload;
        payload["name"] = "Fundora";
        payload["version"] = "1.0.0";
        payload["locale"] = locale;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/auth/register") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string name = req.get("name", "").asString();
        const std::string email = req.get("email", "").asString();
        const std::string phone = req.get("phone", "").asString();
        const std::string password = req.get("password", "").asString();
        const std::string community_name = req.get("community_name", "").asString();
        const std::string role = security::normalize_role(
            req.get("community_role", "member").asString()
        );

        if (name.size() < 2 || name.size() > 80) {
            return json_error(400, "Please enter a valid full name (2-80 characters)");
        }
        if (!security::is_valid_email(email)) {
            return json_error(400, "Please enter a valid email address");
        }
        if (!security::is_valid_indian_mobile(phone)) {
            return json_error(400, "Please enter a valid +91 10-digit mobile number");
        }
        if (!security::is_strong_password(password)) {
            return json_error(400, "Password must be at least 6 characters with letters and numbers");
        }
        if (community_name.size() < 3 || community_name.size() > 80) {
            return json_error(400, "Please enter a valid community name");
        }

        const std::string hashed = security::hash_password(password);
        if (hashed.empty()) {
            return json_error(500, "Failed to hash password securely");
        }

        const char* insert_sql =
            "INSERT INTO users (name, email, phone, password_hash, role, community_name) "
            "VALUES (?, ?, ?, ?, ?, ?);";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, insert_sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, email.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, phone.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 4, hashed.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 5, role.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 6, community_name.c_str(), -1, SQLITE_TRANSIENT);
        const int rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);

        if (rc != SQLITE_DONE) {
            return json_error(409, "An account with this email already exists");
        }

        const int user_id = static_cast<int>(sqlite3_last_insert_rowid(db_));
        const std::string token = security::generate_session_token();
        sqlite3_stmt* sess_stmt = nullptr;
        if (sqlite3_prepare_v2(db_, "INSERT INTO sessions (token, user_id) VALUES (?, ?);", -1, &sess_stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(sess_stmt, 1, token.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_int(sess_stmt, 2, user_id);
            sqlite3_step(sess_stmt);
            sqlite3_finalize(sess_stmt);
        }

        Json::Value user;
        user["name"] = name;
        user["email"] = email;
        user["phone"] = phone;
        user["community_name"] = community_name;
        user["role"] = role;

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Registration successful";
        payload["token"] = token;
        payload["user"] = user;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/auth/login") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string email = req.get("email", "").asString();
        const std::string phone = req.get("phone", "").asString();
        const std::string password = req.get("password", "").asString();

        if (!security::is_valid_email(email)) {
            return json_error(400, "Please enter a valid email address");
        }
        if (!security::is_valid_indian_mobile(phone)) {
            return json_error(400, "Please enter a valid +91 10-digit mobile number");
        }
        if (password.size() < 6) {
            return json_error(400, "Password must be at least 6 characters");
        }

        const char* sql =
            "SELECT id, name, phone, password_hash, role, community_name "
            "FROM users WHERE email = ? LIMIT 1;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, email.c_str(), -1, SQLITE_TRANSIENT);
        bool found = false;
        int user_id = 0;
        std::string name, stored_phone, stored_hash, role, community_name;
        if (sqlite3_step(stmt) == SQLITE_ROW) {
            found = true;
            user_id = sqlite3_column_int(stmt, 0);
            name = col_text(stmt, 1);
            stored_phone = col_text(stmt, 2);
            stored_hash = col_text(stmt, 3);
            role = col_text(stmt, 4);
            community_name = col_text(stmt, 5);
        }
        sqlite3_finalize(stmt);

        if (!found || stored_phone != phone || !security::verify_password(password, stored_hash)) {
            return json_error(401, "Invalid email, mobile number, or password");
        }

        const std::string token = security::generate_session_token();
        sqlite3_stmt* sess_stmt = nullptr;
        if (sqlite3_prepare_v2(db_, "INSERT INTO sessions (token, user_id) VALUES (?, ?);", -1, &sess_stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(sess_stmt, 1, token.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_int(sess_stmt, 2, user_id);
            sqlite3_step(sess_stmt);
            sqlite3_finalize(sess_stmt);
        }

        Json::Value user;
        user["email"] = email;
        user["phone"] = stored_phone;
        user["name"] = name;
        user["role"] = role;
        user["community_name"] = community_name;

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Login successful";
        payload["token"] = token;
        payload["user"] = user;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/auth/forgot-password") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string identifier = req.get("identifier", "").asString();
        if (!security::is_valid_email(identifier) && !security::is_valid_indian_mobile(identifier)) {
            return json_error(400, "Enter a valid email or +91 mobile number");
        }

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Password reset link sent";
        payload["identifier"] = identifier;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/communities") {
        Json::Value items(Json::arrayValue);
        const char* sql =
            "SELECT id, name, invite_code, description, city, pooled_amount, target_pool, member_count "
            "FROM communities ORDER BY rowid DESC;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            while (sqlite3_step(stmt) == SQLITE_ROW) {
                Json::Value item;
                item["id"] = col_text(stmt, 0);
                item["name"] = col_text(stmt, 1);
                item["invite_code"] = col_text(stmt, 2);
                item["description"] = col_text(stmt, 3);
                item["city"] = col_text(stmt, 4);
                item["pooled_amount"] = sqlite3_column_double(stmt, 5);
                item["target_pool"] = sqlite3_column_double(stmt, 6);
                item["member_count"] = sqlite3_column_int(stmt, 7);
                items.append(item);
            }
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["communities"] = items;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/communities") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const std::string name = req.get("name", "").asString();
        const std::string invite_code = req.get("invite_code", "").asString();
        const std::string description = req.get("description", "Shared community savings pool.").asString();
        const std::string city = req.get("city", "India").asString();
        const double target_pool = req.get("target_pool", 50000.0).asDouble();
        if (id.empty() || name.size() < 3 || invite_code.empty() || target_pool <= 0) {
            return json_error(400, "Invalid community data");
        }
        const char* sql =
            "INSERT INTO communities (id, name, invite_code, description, city, pooled_amount, target_pool, member_count) "
            "VALUES (?, ?, ?, ?, ?, 0, ?, 1);";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, id.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, invite_code.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 4, description.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 5, city.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 6, target_pool);
        const int rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);
        if (rc != SQLITE_DONE) {
            return json_error(409, "Community or invite code already exists");
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["id"] = id;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/communities/join") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string invite_code = req.get("invite_code", "").asString();
        if (invite_code.size() < 4) {
            return json_error(400, "Invalid invite code");
        }
        const char* sql =
            "UPDATE communities SET member_count = member_count + 1 WHERE UPPER(invite_code) = UPPER(?);";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, invite_code.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_step(stmt);
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["invite_code"] = invite_code;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/funds") {
        Json::Value items(Json::arrayValue);
        const char* sql =
            "SELECT id, name, category, target_amount, current_balance, allocated_amount "
            "FROM funds ORDER BY rowid DESC;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            while (sqlite3_step(stmt) == SQLITE_ROW) {
                Json::Value item;
                item["id"] = col_text(stmt, 0);
                item["name"] = col_text(stmt, 1);
                item["category"] = col_text(stmt, 2);
                item["target_amount"] = sqlite3_column_double(stmt, 3);
                item["current_balance"] = sqlite3_column_double(stmt, 4);
                item["allocated_amount"] = sqlite3_column_double(stmt, 5);
                items.append(item);
            }
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["funds"] = items;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/funds") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const std::string name = req.get("name", "").asString();
        const std::string category = req.get("category", "Savings").asString();
        const double target = req.get("target_amount", 0.0).asDouble();
        const double balance = req.get("current_balance", 0.0).asDouble();
        if (id.empty() || name.size() < 3 || target <= 0 || balance < 0) {
            return json_error(400, "Invalid fund parameters");
        }
        const char* sql =
            "INSERT INTO funds (id, name, category, target_amount, current_balance, allocated_amount) "
            "VALUES (?, ?, ?, ?, ?, 0);";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, id.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, category.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 4, target);
        sqlite3_bind_double(stmt, 5, balance);
        const int rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);
        if (rc != SQLITE_DONE) {
            return json_error(409, "Fund ID already exists");
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["id"] = id;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/funds/allocate") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const double amount = req.get("amount", 0.0).asDouble();
        if (id.empty() || amount <= 0) {
            return json_error(400, "Invalid allocation amount");
        }
        const char* sql =
            "UPDATE funds SET allocated_amount = allocated_amount + ? "
            "WHERE id = ? AND (current_balance - allocated_amount) >= ?;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_double(stmt, 1, amount);
        sqlite3_bind_text(stmt, 2, id.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 3, amount);
        sqlite3_step(stmt);
        const int changes = sqlite3_changes(db_);
        sqlite3_finalize(stmt);
        if (changes == 0) {
            return json_error(400, "Fund not found or insufficient unallocated balance");
        }
        Json::Value payload;
        payload["status"] = "ok";
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/contributions") {
        Json::Value items(Json::arrayValue);
        const char* sql =
            "SELECT id, member_name, community_name, amount, date_label, payment_reference, receipt_file, status "
            "FROM contributions ORDER BY rowid DESC;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            while (sqlite3_step(stmt) == SQLITE_ROW) {
                Json::Value item;
                item["id"] = col_text(stmt, 0);
                item["member_name"] = col_text(stmt, 1);
                item["community_name"] = col_text(stmt, 2);
                item["amount"] = sqlite3_column_double(stmt, 3);
                item["date_label"] = col_text(stmt, 4);
                item["payment_reference"] = col_text(stmt, 5);
                item["receipt_file"] = col_text(stmt, 6);
                item["status"] = col_text(stmt, 7);
                items.append(item);
            }
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["contributions"] = items;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/contributions") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const std::string member_name = req.get("member_name", "").asString();
        const std::string community_name = req.get("community_name", "").asString();
        const double amount = req.get("amount", 0.0).asDouble();
        const std::string date_label = req.get("date_label", "").asString();
        const std::string payment_ref = req.get("payment_reference", "").asString();
        const std::string receipt = req.get("receipt_file", "receipt.pdf").asString();
        if (id.empty() || member_name.size() < 2 || amount <= 0 || payment_ref.size() < 4) {
            return json_error(400, "Invalid contribution details");
        }
        const char* sql =
            "INSERT INTO contributions (id, member_name, community_name, amount, date_label, payment_reference, receipt_file, status) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, 'pending');";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, id.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, member_name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, community_name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 4, amount);
        sqlite3_bind_text(stmt, 5, date_label.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 6, payment_ref.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 7, receipt.c_str(), -1, SQLITE_TRANSIENT);
        const int rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);
        if (rc != SQLITE_DONE) {
            return json_error(409, "Contribution ID already exists");
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["id"] = id;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/contributions/status") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const std::string status = req.get("status", "").asString();
        if (id.empty() || (status != "verified" && status != "pending" && status != "rejected")) {
            return json_error(400, "Invalid contribution status");
        }
        const char* sql = "UPDATE contributions SET status = ? WHERE id = ?;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, status.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_text(stmt, 2, id.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_step(stmt);
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["id"] = id;
        payload["verification_status"] = status;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/expenses") {
        Json::Value items(Json::arrayValue);
        const char* sql =
            "SELECT id, category, amount, date_label, description, receipt_file, approved_by, approval_status, review_reason "
            "FROM expenses ORDER BY rowid DESC;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            while (sqlite3_step(stmt) == SQLITE_ROW) {
                Json::Value item;
                item["id"] = col_text(stmt, 0);
                item["category"] = col_text(stmt, 1);
                item["amount"] = sqlite3_column_double(stmt, 2);
                item["date_label"] = col_text(stmt, 3);
                item["description"] = col_text(stmt, 4);
                item["receipt_file"] = col_text(stmt, 5);
                item["approved_by"] = col_text(stmt, 6);
                item["approval_status"] = col_text(stmt, 7);
                item["review_reason"] = col_text(stmt, 8);
                items.append(item);
            }
            sqlite3_finalize(stmt);
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["expenses"] = items;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/expenses") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }
        const std::string id = req.get("id", "").asString();
        const std::string category = req.get("category", "Other").asString();
        const double amount = req.get("amount", 0.0).asDouble();
        const std::string date_label = req.get("date_label", "").asString();
        const std::string description = req.get("description", "").asString();
        const std::string receipt = req.get("receipt_file", "").asString();
        if (id.empty() || amount <= 0 || description.size() < 3) {
            return json_error(400, "Invalid expense details");
        }
        const char* sql =
            "INSERT INTO expenses (id, category, amount, date_label, description, receipt_file, approved_by, approval_status, review_reason) "
            "VALUES (?, ?, ?, ?, ?, ?, 'Awaiting review', 'pending', '');";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            return json_error(500, "Database error");
        }
        sqlite3_bind_text(stmt, 1, id.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, category.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 3, amount);
        sqlite3_bind_text(stmt, 4, date_label.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 5, description.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 6, receipt.c_str(), -1, SQLITE_TRANSIENT);
        const int rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);
        if (rc != SQLITE_DONE) {
            return json_error(409, "Expense ID already exists");
        }
        Json::Value payload;
        payload["status"] = "ok";
        payload["id"] = id;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/finance/records") {
        const std::string token = extract_bearer_token(authorization_header);
        const SessionUser user = lookup_session(db_, token);
        if (!user.valid) {
            return json_error(401, "Authentication required");
        }
        if (!security::is_authorized_finance_role(user.role)) {
            return json_error(403, "Access denied: Administrator or Treasurer role required");
        }

        Json::Value records(Json::arrayValue);
        const char* sql =
            "SELECT name, pooled_amount, target_pool FROM communities ORDER BY rowid ASC;";
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
            while (sqlite3_step(stmt) == SQLITE_ROW) {
                Json::Value r;
                r["community"] = col_text(stmt, 0);
                r["collected_inr"] = sqlite3_column_double(stmt, 1);
                r["target_inr"] = sqlite3_column_double(stmt, 2);
                records.append(r);
            }
            sqlite3_finalize(stmt);
        }

        Json::Value payload;
        payload["status"] = "ok";
        payload["authorized_role"] = user.role;
        payload["records"] = records;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/expenses/decision") {
        const std::string token = extract_bearer_token(authorization_header);
        const SessionUser user = lookup_session(db_, token);
        if (!user.valid) {
            return json_error(401, "Authentication required");
        }
        if (!security::is_authorized_finance_role(user.role)) {
            return json_error(403, "Access denied: Administrator or Treasurer role required");
        }

        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string expense_id = req.get("id", "").asString();
        const std::string decision = req.get("decision", "").asString();
        const std::string reason = req.get("reason", "").asString();
        if (decision != "approved" && decision != "rejected") {
            return json_error(400, "Decision must be approved or rejected");
        }
        if (decision == "rejected" && reason.size() < 4) {
            return json_error(400, "Rejection reason must be at least 4 characters");
        }

        if (!expense_id.empty()) {
            const char* sql =
                "UPDATE expenses SET approval_status = ?, review_reason = ?, approved_by = ? WHERE id = ?;";
            sqlite3_stmt* stmt = nullptr;
            if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) == SQLITE_OK) {
                sqlite3_bind_text(stmt, 1, decision.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 2, reason.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, user.role.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, expense_id.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_step(stmt);
                sqlite3_finalize(stmt);
            }
        }

        Json::Value payload;
        payload["status"] = "ok";
        payload["decision"] = decision;
        payload["reviewed_by"] = user.role;
        payload["reason"] = reason;
        return {200, "application/json", serialize_json(payload)};
    }

    return json_error(404, "not_found");
}

std::string FundoraServer::startup_banner() const {
    std::ostringstream out;
    out << "Fundora Backend v1.0.0\n"
        << "  Host: " << config_.host << '\n'
        << "  Port: " << config_.port << '\n'
        << "  Database: " << config_.database_path << '\n'
        << "  SQLite3: " << sqlite3_libversion() << '\n'
        << "  JsonCpp: linked\n"
        << "  libcurl: " << curl_version() << '\n'
        << "  Security: PBKDF2-HMAC-SHA256 + RBAC + SQLite3";
    return out.str();
}

} // namespace fundora

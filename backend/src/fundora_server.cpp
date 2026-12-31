#include "fundora_server.hpp"
#include "fundora_security.hpp"

#include <json/json.h>
#include <sqlite3.h>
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

} // namespace

FundoraServer::FundoraServer(ServerConfig config)
    : config_(std::move(config)) {
    // Seed default verified demo users with salted PBKDF2-HMAC-SHA256 hashes.
    users_by_email_["member@fundora.app"] = StoredUser{
        "Asha Rao",
        "member@fundora.app",
        "+919876543210",
        security::hash_password("secret123"),
        "administrator",
        "Neighborhood Chit",
    };
    users_by_email_["viewer@fundora.app"] = StoredUser{
        "Meera Nair",
        "viewer@fundora.app",
        "+919900155678",
        security::hash_password("member123"),
        "member",
        "Neighborhood Chit",
    };
}

const ServerConfig& FundoraServer::config() const noexcept {
    return config_;
}

bool FundoraServer::check_database_connection(std::string* error_out) const {
    sqlite3* db = nullptr;
    const int rc = sqlite3_open_v2(
        config_.database_path.c_str(),
        &db,
        SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE,
        nullptr
    );
    if (rc != SQLITE_OK) {
        if (error_out != nullptr) {
            *error_out = db != nullptr ? sqlite3_errmsg(db) : "failed to open SQLite database";
        }
        if (db != nullptr) {
            sqlite3_close(db);
        }
        return false;
    }

    sqlite3_close(db);
    return true;
}

ApiResponse FundoraServer::handle_request(
    const std::string& method,
    const std::string& path,
    const std::string& body,
    const std::string& authorization_header
) const {
    if (method == "GET" && path == "/api/health") {
        Json::Value payload;
        payload["status"] = "ok";
        payload["service"] = "fundora-backend";
        payload["sqlite_version"] = sqlite3_libversion();
        payload["curl_version"] = curl_version();
        payload["password_hashing"] = "PBKDF2-HMAC-SHA256";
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
        if (users_by_email_.find(email) != users_by_email_.end()) {
            return json_error(409, "An account with this email already exists");
        }

        const std::string hashed = security::hash_password(password);
        if (hashed.empty()) {
            return json_error(500, "Failed to hash password securely");
        }

        users_by_email_[email] = StoredUser{
            name,
            email,
            phone,
            hashed,
            role,
            community_name,
        };

        const std::string token = security::generate_session_token();
        sessions_to_email_[token] = email;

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

        const auto it = users_by_email_.find(email);
        if (it == users_by_email_.end() ||
            it->second.phone != phone ||
            !security::verify_password(password, it->second.password_hash)) {
            return json_error(401, "Invalid email, mobile number, or password");
        }

        const std::string token = security::generate_session_token();
        sessions_to_email_[token] = email;

        Json::Value user;
        user["email"] = it->second.email;
        user["phone"] = it->second.phone;
        user["name"] = it->second.name;
        user["role"] = it->second.role;
        user["community_name"] = it->second.community_name;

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

    if (method == "GET" && path == "/api/finance/records") {
        const std::string token = extract_bearer_token(authorization_header);
        const auto session_it = sessions_to_email_.find(token);
        if (token.empty() || session_it == sessions_to_email_.end()) {
            return json_error(401, "Authentication required");
        }

        const auto user_it = users_by_email_.find(session_it->second);
        if (user_it == users_by_email_.end()) {
            return json_error(401, "Session user not found");
        }

        if (!security::is_authorized_finance_role(user_it->second.role)) {
            return json_error(403, "Access denied: Administrator or Treasurer role required");
        }

        Json::Value records(Json::arrayValue);
        Json::Value r1;
        r1["community"] = "Neighborhood Chit";
        r1["collected_inr"] = 96000;
        r1["expenses_inr"] = 10900;
        r1["remaining_inr"] = 85100;
        records.append(r1);

        Json::Value payload;
        payload["status"] = "ok";
        payload["authorized_role"] = user_it->second.role;
        payload["records"] = records;
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/expenses/decision") {
        const std::string token = extract_bearer_token(authorization_header);
        const auto session_it = sessions_to_email_.find(token);
        if (token.empty() || session_it == sessions_to_email_.end()) {
            return json_error(401, "Authentication required");
        }

        const auto user_it = users_by_email_.find(session_it->second);
        if (user_it == users_by_email_.end() ||
            !security::is_authorized_finance_role(user_it->second.role)) {
            return json_error(403, "Access denied: Administrator or Treasurer role required");
        }

        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string decision = req.get("decision", "").asString();
        const std::string reason = req.get("reason", "").asString();
        if (decision != "approved" && decision != "rejected") {
            return json_error(400, "Decision must be approved or rejected");
        }
        if (decision == "rejected" && reason.size() < 4) {
            return json_error(400, "Rejection reason must be at least 4 characters");
        }

        Json::Value payload;
        payload["status"] = "ok";
        payload["decision"] = decision;
        payload["reviewed_by"] = user_it->second.role;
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
        << "  Security: PBKDF2-HMAC-SHA256 + RBAC";
    return out.str();
}

} // namespace fundora

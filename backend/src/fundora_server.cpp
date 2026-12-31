#include "fundora_server.hpp"

#include <json/json.h>
#include <sqlite3.h>
#include <curl/curl.h>

#include <cctype>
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

bool is_valid_email(const std::string& email) {
    const auto at = email.find('@');
    const auto dot = email.rfind('.');
    return at != std::string::npos && at > 0 && dot != std::string::npos && dot > at + 1 && dot + 1 < email.size();
}

bool is_valid_indian_mobile(const std::string& phone) {
    std::string digits = phone;
    if (digits.rfind("+91", 0) == 0) {
        digits = digits.substr(3);
    }
    std::string clean;
    for (char ch : digits) {
        if (std::isdigit(static_cast<unsigned char>(ch))) {
            clean.push_back(ch);
        } else if (ch != ' ' && ch != '-') {
            return false;
        }
    }
    return clean.size() == 10 && clean[0] >= '6' && clean[0] <= '9';
}

ApiResponse json_error(int code, const std::string& message) {
    Json::Value payload;
    payload["status"] = "error";
    payload["message"] = message;
    return {code, "application/json", serialize_json(payload)};
}

} // namespace

FundoraServer::FundoraServer(ServerConfig config)
    : config_(std::move(config)) {}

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
    const std::string& body
) const {
    if (method == "GET" && path == "/api/health") {
        Json::Value payload;
        payload["status"] = "ok";
        payload["service"] = "fundora-backend";
        payload["sqlite_version"] = sqlite3_libversion();
        payload["curl_version"] = curl_version();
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

    if (method == "POST" && path == "/api/auth/login") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string email = req.get("email", "").asString();
        const std::string phone = req.get("phone", "").asString();
        const std::string password = req.get("password", "").asString();

        if (!is_valid_email(email)) {
            return json_error(400, "Please enter a valid email address");
        }
        if (!is_valid_indian_mobile(phone)) {
            return json_error(400, "Please enter a valid +91 10-digit mobile number");
        }
        if (password.size() < 6) {
            return json_error(400, "Password must be at least 6 characters");
        }

        Json::Value user;
        user["email"] = email;
        user["phone"] = phone;
        user["name"] = "Fundora Member";

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Login successful";
        payload["token"] = "fundora_session_token_v1";
        payload["user"] = user;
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
        const std::string community_role = req.get("community_role", "Member").asString();

        if (name.size() < 2) {
            return json_error(400, "Please enter your full name");
        }
        if (!is_valid_email(email)) {
            return json_error(400, "Please enter a valid email address");
        }
        if (!is_valid_indian_mobile(phone)) {
            return json_error(400, "Please enter a valid +91 10-digit mobile number");
        }
        if (password.size() < 6) {
            return json_error(400, "Password must be at least 6 characters");
        }
        if (community_name.size() < 3) {
            return json_error(400, "Please enter your community name");
        }

        Json::Value user;
        user["name"] = name;
        user["email"] = email;
        user["phone"] = phone;
        user["community_name"] = community_name;
        user["community_role"] = community_role;

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Registration successful";
        payload["token"] = "fundora_session_token_v1";
        payload["user"] = user;
        return {201, "application/json", serialize_json(payload)};
    }

    if (method == "POST" && path == "/api/auth/forgot-password") {
        Json::Value req;
        std::string parse_err;
        if (!parse_json_body(body, req, parse_err)) {
            return json_error(400, "Invalid JSON payload");
        }

        const std::string identifier = req.get("identifier", "").asString();
        if (!is_valid_email(identifier) && !is_valid_indian_mobile(identifier)) {
            return json_error(400, "Enter a valid email or +91 mobile number");
        }

        Json::Value payload;
        payload["status"] = "ok";
        payload["message"] = "Password reset link sent";
        payload["identifier"] = identifier;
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
        << "  libcurl: " << curl_version();
    return out.str();
}

} // namespace fundora

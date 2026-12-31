#include "fundora_server.hpp"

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

ApiResponse FundoraServer::handle_request(const std::string& method, const std::string& path) const {
    if (method == "GET" && path == "/api/health") {
        Json::Value payload;
        payload["status"] = "ok";
        payload["service"] = "fundora-backend";
        payload["sqlite_version"] = sqlite3_libversion();
        payload["curl_version"] = curl_version();
        return {200, "application/json", serialize_json(payload)};
    }

    if (method == "GET" && path == "/api/version") {
        Json::Value payload;
        payload["name"] = "Fundora";
        payload["version"] = "1.0.0";
        return {200, "application/json", serialize_json(payload)};
    }

    Json::Value error;
    error["error"] = "not_found";
    return {404, "application/json", serialize_json(error)};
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

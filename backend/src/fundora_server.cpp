#include "fundora_server.hpp"

#include <sstream>

namespace fundora {

FundoraServer::FundoraServer(ServerConfig config)
    : config_(std::move(config)) {}

const ServerConfig& FundoraServer::config() const noexcept {
    return config_;
}

ApiResponse FundoraServer::handle_request(const std::string& method, const std::string& path) const {
    if (method == "GET" && path == "/api/health") {
        return {
            200,
            "application/json",
            R"({"status":"ok","service":"fundora-backend"})"
        };
    }

    if (method == "GET" && path == "/api/version") {
        return {
            200,
            "application/json",
            R"({"name":"Fundora","version":"1.0.0"})"
        };
    }

    return {
        404,
        "application/json",
        R"({"error":"not_found"})"
    };
}

std::string FundoraServer::startup_banner() const {
    std::ostringstream out;
    out << "Fundora Backend v1.0.0\n"
        << "  Host: " << config_.host << '\n'
        << "  Port: " << config_.port << '\n'
        << "  Database: " << config_.database_path << '\n'
        << "  SQLite3 linked: "
#if FUNDORA_HAS_SQLITE3
        << "yes";
#else
        << "no";
#endif
    return out.str();
}

} // namespace fundora

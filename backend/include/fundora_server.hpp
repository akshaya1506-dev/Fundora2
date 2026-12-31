#pragma once

#include <string>

namespace fundora {

struct ServerConfig {
    std::string host = "127.0.0.1";
    int port = 8080;
    std::string database_path = "database/fundora.db";
};

struct ApiResponse {
    int status_code = 200;
    std::string content_type = "application/json";
    std::string body;
};

class FundoraServer {
public:
    explicit FundoraServer(ServerConfig config = {});

    const ServerConfig& config() const noexcept;
    ApiResponse handle_request(
        const std::string& method,
        const std::string& path,
        const std::string& body = ""
    ) const;
    bool check_database_connection(std::string* error_out = nullptr) const;
    std::string startup_banner() const;

private:
    ServerConfig config_;
};

} // namespace fundora

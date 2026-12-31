#pragma once

#include <string>
#include <unordered_map>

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

struct StoredUser {
    std::string name;
    std::string email;
    std::string phone;
    std::string password_hash;
    std::string role;
    std::string community_name;
};

class FundoraServer {
public:
    explicit FundoraServer(ServerConfig config = {});

    const ServerConfig& config() const noexcept;
    ApiResponse handle_request(
        const std::string& method,
        const std::string& path,
        const std::string& body = "",
        const std::string& authorization_header = ""
    ) const;
    bool check_database_connection(std::string* error_out = nullptr) const;
    std::string startup_banner() const;

private:
    ServerConfig config_;
    mutable std::unordered_map<std::string, StoredUser> users_by_email_;
    mutable std::unordered_map<std::string, std::string> sessions_to_email_;
};

} // namespace fundora

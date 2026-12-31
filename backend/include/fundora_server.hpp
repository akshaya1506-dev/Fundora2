#pragma once

#include <sqlite3.h>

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
    ~FundoraServer();

    FundoraServer(const FundoraServer&) = delete;
    FundoraServer& operator=(const FundoraServer&) = delete;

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
    bool init_database();
    void seed_initial_data();
    bool exec_sql(const char* sql) const;

    ServerConfig config_;
    sqlite3* db_ = nullptr;
};

} // namespace fundora

#include "fundora_server.hpp"

#include <cstdlib>
#include <iostream>
#include <string>

int main(int argc, char* argv[]) {
    fundora::ServerConfig config;
    bool health_check = false;

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--health-check") {
            health_check = true;
        } else if (arg == "--port" && i + 1 < argc) {
            config.port = std::atoi(argv[++i]);
        } else if (arg == "--host" && i + 1 < argc) {
            config.host = argv[++i];
        } else if (arg == "--db" && i + 1 < argc) {
            config.database_path = argv[++i];
        }
    }

    fundora::FundoraServer server(config);
    std::cout << server.startup_banner() << '\n';

    if (health_check) {
        std::string db_error;
        const bool db_ok = server.check_database_connection(&db_error);
        const auto response = server.handle_request("GET", "/api/health");
        std::cout << "Health check [" << response.status_code << "]: " << response.body << '\n';
        std::cout << "Database check: " << (db_ok ? "ok" : db_error) << '\n';
        return (response.status_code == 200 && db_ok) ? 0 : 1;
    }

    std::cout << "Backend dependencies ready. Add HTTP listener routes to serve requests.\n";
    return 0;
}

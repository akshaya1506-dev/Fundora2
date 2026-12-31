#include "fundora_server.hpp"

#include <cassert>
#include <iostream>

int main() {
    fundora::FundoraServer server({
        .host = "127.0.0.1",
        .port = 9090,
        .database_path = "database/test.db",
    });

    assert(server.config().host == "127.0.0.1");
    assert(server.config().port == 9090);

    const auto health = server.handle_request("GET", "/api/health");
    assert(health.status_code == 200);
    assert(health.body.find("\"status\":\"ok\"") != std::string::npos);

    const auto version = server.handle_request("GET", "/api/version");
    assert(version.status_code == 200);
    assert(version.body.find("\"name\":\"Fundora\"") != std::string::npos);

    const auto missing = server.handle_request("GET", "/api/unknown");
    assert(missing.status_code == 404);

    std::cout << "All Fundora backend tests passed.\n";
    return 0;
}

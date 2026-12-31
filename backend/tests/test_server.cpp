#include "fundora_server.hpp"

#include <json/json.h>

#include <cassert>
#include <iostream>
#include <sstream>

static Json::Value parse_json(const std::string& raw) {
    Json::CharReaderBuilder builder;
    Json::Value root;
    std::string errs;
    std::istringstream stream(raw);
    const bool ok = Json::parseFromStream(builder, stream, &root, &errs);
    assert(ok && errs.empty());
    return root;
}

int main() {
    fundora::FundoraServer server({
        .host = "127.0.0.1",
        .port = 9090,
        .database_path = ":memory:",
    });

    assert(server.config().host == "127.0.0.1");
    assert(server.config().port == 9090);

    std::string db_error;
    assert(server.check_database_connection(&db_error));

    const auto health = server.handle_request("GET", "/api/health");
    assert(health.status_code == 200);
    const auto health_json = parse_json(health.body);
    assert(health_json["status"].asString() == "ok");
    assert(health_json["service"].asString() == "fundora-backend");
    assert(!health_json["sqlite_version"].asString().empty());
    assert(!health_json["curl_version"].asString().empty());

    const auto version = server.handle_request("GET", "/api/version");
    assert(version.status_code == 200);
    const auto version_json = parse_json(version.body);
    assert(version_json["name"].asString() == "Fundora");
    assert(version_json["version"].asString() == "1.0.0");

    const auto missing = server.handle_request("GET", "/api/unknown");
    assert(missing.status_code == 404);
    const auto missing_json = parse_json(missing.body);
    assert(missing_json["error"].asString() == "not_found");

    std::cout << "All Fundora backend dependency tests passed.\n";
    return 0;
}

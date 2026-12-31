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
    assert(version_json["locale"]["currency"].asString() == "INR");
    assert(version_json["locale"]["dial_code"].asString() == "+91");
    assert(version_json["locale"]["date_format"].asString() == "DD-MM-YYYY");
    assert(version_json["locale"]["timezone"].asString() == "Asia/Kolkata");

    // Valid login
    const auto login_ok = server.handle_request(
        "POST",
        "/api/auth/login",
        R"({"email":"member@fundora.app","phone":"+919876543210","password":"secret123"})"
    );
    assert(login_ok.status_code == 200);
    const auto login_json = parse_json(login_ok.body);
    assert(login_json["status"].asString() == "ok");
    assert(!login_json["token"].asString().empty());

    // Invalid phone number
    const auto bad_phone = server.handle_request(
        "POST",
        "/api/auth/login",
        R"({"email":"member@fundora.app","phone":"+9112345","password":"secret123"})"
    );
    assert(bad_phone.status_code == 400);

    // Invalid password
    const auto bad_pw = server.handle_request(
        "POST",
        "/api/auth/login",
        R"({"email":"member@fundora.app","phone":"+919876543210","password":"123"})"
    );
    assert(bad_pw.status_code == 400);

    // Valid registration
    const auto reg_ok = server.handle_request(
        "POST",
        "/api/auth/register",
        R"({"name":"Asha Rao","email":"asha@fundora.app","phone":"+919876543210","password":"secret123","community_name":"Sunrise Chit Circle","community_role":"Organizer"})"
    );
    assert(reg_ok.status_code == 201);
    const auto reg_json = parse_json(reg_ok.body);
    assert(reg_json["status"].asString() == "ok");
    assert(reg_json["user"]["community_name"].asString() == "Sunrise Chit Circle");

    // Forgot password
    const auto forgot_ok = server.handle_request(
        "POST",
        "/api/auth/forgot-password",
        R"({"identifier":"+919876543210"})"
    );
    assert(forgot_ok.status_code == 200);
    const auto forgot_json = parse_json(forgot_ok.body);
    assert(forgot_json["status"].asString() == "ok");

    const auto missing = server.handle_request("GET", "/api/unknown");
    assert(missing.status_code == 404);
    const auto missing_json = parse_json(missing.body);
    assert(missing_json["message"].asString() == "not_found");

    std::cout << "All Fundora backend auth and dependency tests passed.\n";
    return 0;
}

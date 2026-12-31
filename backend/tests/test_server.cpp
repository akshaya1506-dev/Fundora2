#include "fundora_security.hpp"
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
    // 1. Unit-test PBKDF2-HMAC-SHA256 password hashing & verification
    const std::string hash1 = fundora::security::hash_password("Fundora#2026");
    const std::string hash2 = fundora::security::hash_password("Fundora#2026");
    assert(hash1.rfind("pbkdf2_sha256$100000$", 0) == 0);
    assert(hash1 != hash2); // unique random salt per hash
    assert(fundora::security::verify_password("Fundora#2026", hash1));
    assert(!fundora::security::verify_password("WrongPass1", hash1));

    // 2. Unit-test input validation helpers
    assert(fundora::security::is_strong_password("secret123"));
    assert(!fundora::security::is_strong_password("abcdef"));
    assert(!fundora::security::is_strong_password("123456"));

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
    assert(health_json["password_hashing"].asString() == "PBKDF2-HMAC-SHA256");

    const auto version = server.handle_request("GET", "/api/version");
    assert(version.status_code == 200);
    const auto version_json = parse_json(version.body);
    assert(version_json["name"].asString() == "Fundora");
    assert(version_json["locale"]["currency"].asString() == "INR");
    assert(version_json["locale"]["dial_code"].asString() == "+91");
    assert(version_json["locale"]["date_format"].asString() == "DD-MM-YYYY");
    assert(version_json["locale"]["timezone"].asString() == "Asia/Kolkata");

    // 3. Login with seeded administrator credentials
    const auto login_ok = server.handle_request(
        "POST",
        "/api/auth/login",
        R"({"email":"member@fundora.app","phone":"+919876543210","password":"secret123"})"
    );
    assert(login_ok.status_code == 200);
    const auto login_json = parse_json(login_ok.body);
    const std::string admin_token = login_json["token"].asString();
    assert(admin_token.rfind("fnd_", 0) == 0);
    assert(login_json["user"]["role"].asString() == "administrator");

    // Wrong password rejected with 401
    const auto login_bad_pw = server.handle_request(
        "POST",
        "/api/auth/login",
        R"({"email":"member@fundora.app","phone":"+919876543210","password":"wrongpassword1"})"
    );
    assert(login_bad_pw.status_code == 401);

    // 4. Protected financial records: unauthenticated -> 401
    const auto finance_unauth = server.handle_request("GET", "/api/finance/records");
    assert(finance_unauth.status_code == 401);

    // Protected financial records: administrator -> 200
    const auto finance_admin = server.handle_request(
        "GET",
        "/api/finance/records",
        "",
        "Bearer " + admin_token
    );
    assert(finance_admin.status_code == 200);

    // 5. Register a Member and verify RBAC blocks protected financial records (403)
    const auto reg_member = server.handle_request(
        "POST",
        "/api/auth/register",
        R"({"name":"Asha Member","email":"asha.member@fundora.app","phone":"+919876543211","password":"pass1234","community_name":"Sunrise Chit Circle","community_role":"Member"})"
    );
    assert(reg_member.status_code == 201);
    const auto reg_json = parse_json(reg_member.body);
    const std::string member_token = reg_json["token"].asString();

    const auto finance_member = server.handle_request(
        "GET",
        "/api/finance/records",
        "",
        "Bearer " + member_token
    );
    assert(finance_member.status_code == 403);

    // Member cannot approve/reject expenses (403)
    const auto decision_member = server.handle_request(
        "POST",
        "/api/expenses/decision",
        R"({"decision":"approved","reason":"ok"})",
        "Bearer " + member_token
    );
    assert(decision_member.status_code == 403);

    // Administrator can approve/reject; rejection requires >= 4 char reason
    const auto decision_bad_reason = server.handle_request(
        "POST",
        "/api/expenses/decision",
        R"({"decision":"rejected","reason":"no"})",
        "Bearer " + admin_token
    );
    assert(decision_bad_reason.status_code == 400);

    const auto decision_ok = server.handle_request(
        "POST",
        "/api/expenses/decision",
        R"({"decision":"rejected","reason":"Missing itemized receipt"})",
        "Bearer " + admin_token
    );
    assert(decision_ok.status_code == 200);

    // Invalid weak password during registration -> 400
    const auto weak_pw = server.handle_request(
        "POST",
        "/api/auth/register",
        R"({"name":"Weak User","email":"weak@fundora.app","phone":"+919876543212","password":"abcdef","community_name":"Sunrise Circle","community_role":"Member"})"
    );
    assert(weak_pw.status_code == 400);

    const auto missing = server.handle_request("GET", "/api/unknown");
    assert(missing.status_code == 404);

    std::cout << "All Fundora security, PBKDF2 hashing, RBAC, and validation tests passed.\n";
    return 0;
}

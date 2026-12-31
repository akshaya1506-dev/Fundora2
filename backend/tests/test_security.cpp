#include "fundora_security.hpp"

#include <cassert>
#include <iostream>

int main() {
    const std::string hash_a = fundora::security::hash_password("Fundora#479");
    const std::string hash_b = fundora::security::hash_password("Fundora#479");
    assert(hash_a != hash_b);
    assert(fundora::security::verify_password("Fundora#479", hash_a));
    assert(!fundora::security::verify_password("WrongPass1", hash_a));

    const std::string token = fundora::security::generate_session_token();
    assert(token.rfind("fnd_", 0) == 0);
    assert(token.size() == 68);

    assert(fundora::security::is_authorized_finance_role("Administrator"));
    assert(fundora::security::is_authorized_finance_role("Treasurer"));
    assert(!fundora::security::is_authorized_finance_role("Member"));

    assert(fundora::security::is_valid_indian_mobile("+919876543210"));
    assert(!fundora::security::is_valid_indian_mobile("+915123456789"));

    std::cout << "Fundora C++ security unit tests passed.\n";
    return 0;
}

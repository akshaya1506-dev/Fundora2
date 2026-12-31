#include "fundora_security.hpp"

#include <openssl/crypto.h>
#include <openssl/evp.h>
#include <openssl/rand.h>

#include <algorithm>
#include <cctype>
#include <sstream>
#include <vector>

namespace fundora::security {

namespace {

constexpr int kPbkdf2Iterations = 100000;
constexpr int kSaltBytes = 16;
constexpr int kHashBytes = 32;

std::string to_hex(const unsigned char* data, size_t len) {
    static constexpr char kHex[] = "0123456789abcdef";
    std::string out;
    out.reserve(len * 2);
    for (size_t i = 0; i < len; ++i) {
        out.push_back(kHex[(data[i] >> 4) & 0xF]);
        out.push_back(kHex[data[i] & 0xF]);
    }
    return out;
}

bool from_hex(const std::string& hex, std::vector<unsigned char>& out) {
    if (hex.size() % 2 != 0) return false;
    out.clear();
    out.reserve(hex.size() / 2);
    for (size_t i = 0; i < hex.size(); i += 2) {
        auto hex_val = [](char c) -> int {
            if (c >= '0' && c <= '9') return c - '0';
            if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
            if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
            return -1;
        };
        const int hi = hex_val(hex[i]);
        const int lo = hex_val(hex[i + 1]);
        if (hi < 0 || lo < 0) return false;
        out.push_back(static_cast<unsigned char>((hi << 4) | lo));
    }
    return true;
}

std::vector<std::string> split(const std::string& input, char delim) {
    std::vector<std::string> parts;
    std::istringstream stream(input);
    std::string item;
    while (std::getline(stream, item, delim)) {
        parts.push_back(item);
    }
    return parts;
}

} // namespace

std::string hash_password(const std::string& password) {
    unsigned char salt[kSaltBytes];
    if (RAND_bytes(salt, kSaltBytes) != 1) {
        return "";
    }

    unsigned char derived[kHashBytes];
    if (PKCS5_PBKDF2_HMAC(
            password.c_str(),
            static_cast<int>(password.size()),
            salt,
            kSaltBytes,
            kPbkdf2Iterations,
            EVP_sha256(),
            kHashBytes,
            derived) != 1) {
        return "";
    }

    std::ostringstream out;
    out << "pbkdf2_sha256$" << kPbkdf2Iterations << '$'
        << to_hex(salt, kSaltBytes) << '$'
        << to_hex(derived, kHashBytes);
    return out.str();
}

bool verify_password(const std::string& password, const std::string& stored_hash) {
    const auto parts = split(stored_hash, '$');
    if (parts.size() != 4 || parts[0] != "pbkdf2_sha256") {
        return false;
    }

    int iterations = 0;
    try {
        iterations = std::stoi(parts[1]);
    } catch (...) {
        return false;
    }
    if (iterations <= 0) return false;

    std::vector<unsigned char> salt;
    std::vector<unsigned char> expected;
    if (!from_hex(parts[2], salt) || !from_hex(parts[3], expected)) {
        return false;
    }
    if (salt.empty() || expected.empty()) return false;

    std::vector<unsigned char> actual(expected.size());
    if (PKCS5_PBKDF2_HMAC(
            password.c_str(),
            static_cast<int>(password.size()),
            salt.data(),
            static_cast<int>(salt.size()),
            iterations,
            EVP_sha256(),
            static_cast<int>(actual.size()),
            actual.data()) != 1) {
        return false;
    }

    return CRYPTO_memcmp(actual.data(), expected.data(), actual.size()) == 0;
}

std::string generate_session_token() {
    unsigned char bytes[32];
    if (RAND_bytes(bytes, sizeof(bytes)) != 1) {
        return "";
    }
    return "fnd_" + to_hex(bytes, sizeof(bytes));
}

bool is_valid_email(const std::string& email) {
    if (email.size() < 5 || email.size() > 120) return false;
    if (email.find(' ') != std::string::npos) return false;
    const auto at = email.find('@');
    const auto dot = email.rfind('.');
    return at != std::string::npos && at > 0 && dot != std::string::npos &&
           dot > at + 1 && dot + 1 < email.size();
}

bool is_valid_indian_mobile(const std::string& phone) {
    std::string digits = phone;
    if (digits.rfind("+91", 0) == 0) {
        digits = digits.substr(3);
    }
    std::string clean;
    for (char ch : digits) {
        if (std::isdigit(static_cast<unsigned char>(ch))) {
            clean.push_back(ch);
        } else if (ch != ' ' && ch != '-') {
            return false;
        }
    }
    return clean.size() == 10 && clean[0] >= '6' && clean[0] <= '9';
}

bool is_strong_password(const std::string& password) {
    if (password.size() < 6 || password.size() > 128) return false;
    bool has_alpha = false;
    bool has_digit = false;
    for (unsigned char ch : password) {
        if (std::isalpha(ch)) has_alpha = true;
        if (std::isdigit(ch)) has_digit = true;
    }
    return has_alpha && has_digit;
}

std::string normalize_role(const std::string& raw_role) {
    std::string lower = raw_role;
    std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
    });
    if (lower == "administrator" || lower == "admin") return "administrator";
    if (lower == "treasurer") return "treasurer";
    return "member";
}

bool is_authorized_finance_role(const std::string& role) {
    const auto normalized = normalize_role(role);
    return normalized == "administrator" || normalized == "treasurer";
}

} // namespace fundora::security

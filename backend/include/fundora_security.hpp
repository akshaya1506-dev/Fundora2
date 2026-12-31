#pragma once

#include <string>

namespace fundora::security {

/// Generates a salted PBKDF2-HMAC-SHA256 hash formatted as:
/// pbkdf2_sha256$<iterations>$<salt_hex>$<hash_hex>
std::string hash_password(const std::string& password);

/// Verifies a plaintext password against a stored PBKDF2-HMAC-SHA256 hash
/// using constant-time comparison.
bool verify_password(const std::string& password, const std::string& stored_hash);

/// Generates a cryptographically random 32-byte hex session token.
std::string generate_session_token();

/// Input validation helpers
bool is_valid_email(const std::string& email);
bool is_valid_indian_mobile(const std::string& phone);
bool is_strong_password(const std::string& password);
std::string normalize_role(const std::string& raw_role);
bool is_authorized_finance_role(const std::string& role);

} // namespace fundora::security

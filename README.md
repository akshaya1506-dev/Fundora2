# Fundora

<p align="center">
  <img src="assets/images/fundora_logo.png" alt="Fundora Logo" width="380" />
</p>

## 1. Application Name
**Fundora** (Community Finance & Shared Savings Platform)

## 2. Application ID
**479**

## 3. Application Features
- **Brand Identity & Responsive UI:** Royal Purple (`#35205B`), Lavender (`#A78BFA`), Coral (`#FF8066`), and Warm Ivory (`#FFF9F2`) Material 3 theme across Mobile, Tablet, and Desktop layouts, plus a realistic iPhone preview frame in browser mode.
- **Professional Left Sidebar & Navigation:** Collapsible sidebar (and mobile drawer) with **Dashboard**, **Community**, **Funds**, **Contributions**, **Expenses**, **Analytics**, **Reports**, **Notifications**, **Settings**, **Profile**, **Layouts**, and **Activity History**.
- **Authentication & Persistent Sessions:** Login (`email`, `+91` Indian mobile number, password show/hide toggle, Forgot Password), User Registration with community details and form validation, 7-day persistent sessions (`SessionStorage`), and Logout with confirmation.
- **Dashboard & Interactive Charts:** INR (`₹`) KPI cards (Total Funds, Contributions, Expenses, Available Balance), filterable Recent Activities, and tap-to-inspect charts (`CashFlowBarChart`, `FundAllocationDonutChart`, `FundBalanceLineChart`, `CommunityPerformanceChart`).
- **Community Management:** Create and join communities via invite codes (`FND-XXXX`), member directory, member profile sheets, and **Administrator**, **Treasurer**, and **Member** roles.
- **Fund Management:** Create funds with target amounts and opening balances, track current/unallocated balances, allocate funds, and filter transaction history.
- **Contribution Tracking:** Record member contributions with INR amount, date, payment reference, receipt file, and live **Verified / Pending / Rejected** status updates.
- **Expense Management & Approval System:** Submit categorized expenses with receipt uploads and allow authorized Administrators and Treasurers to approve or reject requests with reasons.
- **Financial Reports & Export:** Generate monthly and yearly Contribution, Expense, and Combined reports with **CSV** and **PDF 1.4** export.
- **Notifications & Global Search:** Unread-badged alerts for contributions, expenses, approvals, rejections, and announcements, plus global search with date, amount, and category filters.
- **User Profile & Activity History:** Profile photo style picker, editable personal and community details, password change, 2FA/privacy toggles, and an audit trail with IST timestamps and user details.
- **India Localization:** `₹ INR`, Indian numbering (`₹1,48,500`), `+91` mobile numbers, `DD-MM-YYYY` dates, `Asia/Kolkata` (`IST`) time zone, and **English / தமிழ் (Tamil)** language switching.
- **Security:** Salted **PBKDF2-HMAC-SHA256** (`100,000` iterations) password hashing, bearer-token authentication, role-based access control (RBAC), protected financial endpoints, and input validation.

## 4. End Users
- **Community Administrators:** Create and manage savings circles, assign member roles, oversee financial analytics, and approve or reject expense requests.
- **Community Treasurers:** Verify member contributions and payment references, manage fund allocations, review expense requests with reasons, and generate monthly/yearly PDF and CSV reports.
- **Community Members:** Contribute to shared funds, upload payment receipts, submit expense requests, track balances and notifications, and view community activity history.

## 5. Technical Flow
```text
[Flutter Frontend (Android / Web)]
        │  REST (HTTP/JSON + Bearer Token)
        ▼
[C++20 REST API Server (fundora_server.exe --serve)]
        │  PBKDF2-HMAC-SHA256 + RBAC + Input Validation
        ▼
[SQLite3 Database (database/fundora.db)]
```

1. **Client Layer (`frontend/`):**
   - Built with Flutter (`fundora`, `org: com.fundora`) using `http`, `sqflite`, `shared_preferences`, and `json_annotation`.
   - `FundoraApiClient` (`frontend/lib/services/fundora_api_client.dart`) sends JSON requests to the C++ backend (`http://127.0.0.1:8080` on Web / `http://10.0.2.2:8080` on Android) and caches responses in local SQLite (`fundora_local.db`) on mobile/desktop.
   - `AuthService` & `SessionStorage` persist authenticated sessions across app restarts until logout or 7-day expiry.
2. **Backend & Security Layer (`backend/`):**
   - C++20 server built with CMake + Ninja, linking **SQLite3**, **JsonCpp**, **libcurl**, and **OpenSSL Crypto**.
   - `fundora_security.cpp` hashes passwords with salted **PBKDF2-HMAC-SHA256**, verifies in constant time (`CRYPTO_memcmp`), generates random `fnd_...` session tokens, and enforces Administrator/Treasurer RBAC on `/api/finance/records` and `/api/expenses/decision`.
3. **Database Layer (`database/` & `fundora.db`):**
   - Stores `users`, `sessions`, `communities`, `funds`, `contributions`, and `expenses` using parameterized SQLite3 prepared statements (`sqlite3_prepare_v2`).
4. **Build & Run:**
   - **Local Dev (Backend + Web iPhone Preview):** run `.\run-local.bat`
   - **Android Release APK:** `apk/fundora-1.0.0.apk` (built via `flutter build apk --release`)

#include "fundora_server.hpp"

#include <cctype>
#include <cstdlib>
#include <iostream>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
using SocketHandle = SOCKET;
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
using SocketHandle = int;
#endif

namespace {

void close_socket(SocketHandle fd) {
#ifdef _WIN32
    closesocket(fd);
#else
    close(fd);
#endif
}

void set_socket_timeouts(SocketHandle fd, int timeout_ms) {
#ifdef _WIN32
    DWORD tv = static_cast<DWORD>(timeout_ms);
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, reinterpret_cast<const char*>(&tv), sizeof(tv));
    setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, reinterpret_cast<const char*>(&tv), sizeof(tv));
#else
    timeval tv{};
    tv.tv_sec = timeout_ms / 1000;
    tv.tv_usec = (timeout_ms % 1000) * 1000;
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
    setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof(tv));
#endif
}

void handle_client(
    SocketHandle client_fd,
    const fundora::FundoraServer& server,
    std::mutex& server_mutex
) {
    set_socket_timeouts(client_fd, 5000);

    std::string raw;
    char buffer[4096];
    size_t header_end = std::string::npos;
    size_t content_length = 0;

    while (true) {
        const int received = recv(client_fd, buffer, sizeof(buffer), 0);
        if (received <= 0) break;
        raw.append(buffer, received);

        if (header_end == std::string::npos) {
            header_end = raw.find("\r\n\r\n");
            if (header_end != std::string::npos) {
                std::istringstream hstream(raw.substr(0, header_end));
                std::string hline;
                while (std::getline(hstream, hline)) {
                    if (!hline.empty() && hline.back() == '\r') hline.pop_back();
                    std::string lower = hline;
                    for (char& c : lower) {
                        c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
                    }
                    if (lower.rfind("content-length:", 0) == 0) {
                        content_length = static_cast<size_t>(std::strtoul(lower.substr(15).c_str(), nullptr, 10));
                    }
                    if (lower == "expect: 100-continue") {
                        const char* cont = "HTTP/1.1 100 Continue\r\n\r\n";
                        send(client_fd, cont, 25, 0);
                    }
                }
            }
        }

        if (header_end != std::string::npos) {
            const size_t body_have = raw.size() - (header_end + 4);
            if (body_have >= content_length) break;
        }
    }

    if (!raw.empty()) {
        std::istringstream stream(raw);
        std::string method, path;
        stream >> method >> path;

        std::string auth_header;
        std::string line;
        while (std::getline(stream, line)) {
            if (!line.empty() && line.back() == '\r') line.pop_back();
            if (line.empty()) break;
            if (line.rfind("Authorization: ", 0) == 0 || line.rfind("authorization: ", 0) == 0) {
                auth_header = line.substr(15);
            }
        }

        std::string req_body;
        if (header_end != std::string::npos && raw.size() >= header_end + 4) {
            req_body = raw.substr(header_end + 4, content_length);
        }

        fundora::ApiResponse res;
        {
            std::lock_guard<std::mutex> lock(server_mutex);
            res = server.handle_request(method, path, req_body, auth_header);
        }

        std::ostringstream http_res;
        http_res << "HTTP/1.1 " << res.status_code << " OK\r\n"
                 << "Content-Type: " << res.content_type << "; charset=utf-8\r\n"
                 << "Access-Control-Allow-Origin: *\r\n"
                 << "Access-Control-Allow-Methods: GET, POST, PATCH, OPTIONS\r\n"
                 << "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
                 << "Content-Length: " << res.body.size() << "\r\n"
                 << "Connection: close\r\n\r\n"
                 << res.body;
        const std::string out = http_res.str();
        send(client_fd, out.c_str(), static_cast<int>(out.size()), 0);
    }

    close_socket(client_fd);
}

int run_http_loop(const fundora::FundoraServer& server) {
#ifdef _WIN32
    WSADATA wsa_data;
    if (WSAStartup(MAKEWORD(2, 2), &wsa_data) != 0) {
        std::cerr << "WSAStartup failed\n";
        return 1;
    }
    SocketHandle listen_fd = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (listen_fd == INVALID_SOCKET) {
        WSACleanup();
        return 1;
    }
#else
    SocketHandle listen_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (listen_fd < 0) return 1;
#endif

    int opt = 1;
    setsockopt(listen_fd, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(static_cast<unsigned short>(server.config().port));
    addr.sin_addr.s_addr = INADDR_ANY;

    if (bind(listen_fd, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) != 0 ||
        listen(listen_fd, 64) != 0) {
        std::cerr << "Failed to bind/listen on port " << server.config().port << '\n';
        close_socket(listen_fd);
#ifdef _WIN32
        WSACleanup();
#endif
        return 1;
    }

    std::cout << "Listening on http://" << server.config().host << ":" << server.config().port
              << " (local: http://127.0.0.1:" << server.config().port << ")\n";

    std::mutex server_mutex;
    while (true) {
        SocketHandle client_fd = accept(listen_fd, nullptr, nullptr);
#ifdef _WIN32
        if (client_fd == INVALID_SOCKET) continue;
#else
        if (client_fd < 0) continue;
#endif
        std::thread(handle_client, client_fd, std::cref(server), std::ref(server_mutex)).detach();
    }
}

} // namespace

int main(int argc, char* argv[]) {
    fundora::ServerConfig config;
    bool health_check = false;
    bool serve = false;

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--health-check") {
            health_check = true;
        } else if (arg == "--serve") {
            serve = true;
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

    if (serve) {
        return run_http_loop(server);
    }

    std::cout << "Pass --serve to start HTTP REST listener or --health-check to verify.\n";
    return 0;
}

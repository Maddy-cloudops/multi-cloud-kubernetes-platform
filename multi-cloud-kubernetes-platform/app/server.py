"""Small portable HTTP workload with health checks and Prometheus-format metrics."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
import threading
from time import monotonic
from urllib.parse import urlsplit

STARTED = monotonic()
LOCK = threading.Lock()
COUNTS = {}
ENVIRONMENT = os.getenv("PLATFORM_ENV", "local")


def record(route, status):
    # Route names are fixed; untrusted URLs never become metric labels.
    with LOCK:
        key = (route, status)
        COUNTS[key] = COUNTS.get(key, 0) + 1


def metrics():
    with LOCK:
        rows = sorted(COUNTS.items())
    lines = [
        "# HELP platform_http_requests_total HTTP requests served by this replica.",
        "# TYPE platform_http_requests_total counter",
    ]
    lines.extend(
        f'platform_http_requests_total{{route="{route}",status="{code}"}} {count}'
        for (route, code), count in rows
    )
    lines.extend([
        "# HELP platform_uptime_seconds Uptime of this replica in seconds.",
        "# TYPE platform_uptime_seconds gauge",
        f"platform_uptime_seconds {max(0, monotonic() - STARTED):.3f}",
    ])
    return ("\n".join(lines) + "\n").encode()


class Handler(BaseHTTPRequestHandler):
    server_version = "PlatformDemo/1.0"
    sys_version = ""

    def do_GET(self):
        path = urlsplit(self.path).path
        if path == "/metrics":
            record("/metrics", 200)
            self.respond(200, metrics(), "text/plain; version=0.0.4; charset=utf-8")
            return
        payloads = {
            "/": {"service": "platform-demo", "environment": ENVIRONMENT, "status": "ok"},
            "/healthz": {"status": "healthy"},
            "/readyz": {"status": "ready"},
        }
        status = 200 if path in payloads else 404
        record(path if path in payloads else "unknown", status)
        payload = payloads.get(path, {"error": "not found"})
        self.respond(status, json.dumps(payload).encode(), "application/json")

    def respond(self, status, body, content_type):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    ThreadingHTTPServer(("0.0.0.0", port), Handler).serve_forever()

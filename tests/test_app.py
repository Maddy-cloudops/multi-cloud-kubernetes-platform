import json
from http.server import ThreadingHTTPServer
from pathlib import Path
import sys
import threading
import unittest
from urllib.error import HTTPError
from urllib.request import urlopen
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "app"))
import server


class PlatformServiceTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), server.Handler)
        cls.url = f"http://127.0.0.1:{cls.server.server_port}"
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join(timeout=2)

    def get_json(self, path):
        with urlopen(self.url + path, timeout=4) as response:
            self.assertEqual(200, response.status)
            return json.load(response)

    def test_service(self):
        self.assertEqual("platform-demo", self.get_json("/")["service"])

    def test_health_and_readiness(self):
        self.assertEqual("healthy", self.get_json("/healthz")["status"])
        self.assertEqual("ready", self.get_json("/readyz")["status"])

    def test_unknown_route_is_404(self):
        with self.assertRaises(HTTPError) as result:
            urlopen(self.url + "/unknown-user-path-123", timeout=4)
        self.assertEqual(404, result.exception.code)
        result.exception.close()

    def test_metrics_and_bounded_labels(self):
        self.get_json("/healthz")
        with self.assertRaises(HTTPError) as result:
            urlopen(self.url + "/arbitrary-label-123", timeout=4)
        result.exception.close()
        with urlopen(self.url + "/metrics", timeout=4) as response:
            text = response.read().decode()
        self.assertIn('platform_http_requests_total{route="/healthz",status="200"}', text)
        self.assertIn('route="unknown",status="404"', text)
        self.assertIn("platform_uptime_seconds", text)
        self.assertNotIn("arbitrary-label-123", text)


if __name__ == "__main__":
    unittest.main()

import json
import unittest

from fn.router.spec_validator import (
    audit_spec,
    handle,
    validate_cors,
    validate_path,
    validate_rate_limit,
    validate_route,
)

GOOD_ROUTE = {
    "path": "/items/{id}",
    "methods": ["GET", "POST"],
    "backend_url": "https://functions.example.com/items",
}


class TestPath(unittest.TestCase):
    def test_good_path(self):
        self.assertEqual(validate_path("/items/{id}"), [])

    def test_must_start_with_slash(self):
        self.assertTrue(validate_path("items"))

    def test_illegal_chars(self):
        self.assertTrue(validate_path("/items?q=1"))

    def test_empty_segments(self):
        self.assertTrue(validate_path("/a//b"))

    def test_malformed_param(self):
        self.assertTrue(validate_path("/items/{id"))
        self.assertTrue(validate_path("/items/{9bad}"))

    def test_too_long(self):
        self.assertTrue(validate_path("/" + "a" * 300))


class TestCors(unittest.TestCase):
    def test_none_ok(self):
        self.assertEqual(validate_cors(None, "/x"), [])

    def test_wildcard_with_credentials_rejected(self):
        cors = {"allowed_origins": ["*"], "allow_credentials": True}
        self.assertTrue(validate_cors(cors, "/x"))

    def test_wildcard_without_credentials_ok(self):
        cors = {"allowed_origins": ["*"]}
        self.assertEqual(validate_cors(cors, "/x"), [])

    def test_bad_type(self):
        self.assertTrue(validate_cors(["*"], "/x"))


class TestRoute(unittest.TestCase):
    def test_good_route(self):
        self.assertEqual(validate_route(dict(GOOD_ROUTE)), [])

    def test_bad_method(self):
        self.assertTrue(validate_route({**GOOD_ROUTE, "methods": ["YEET"]}))

    def test_no_methods(self):
        self.assertTrue(validate_route({**GOOD_ROUTE, "methods": []}))

    def test_http_backend_rejected(self):
        self.assertTrue(validate_route({**GOOD_ROUTE, "backend_url": "http://x"}))

    def test_non_dict_rejected(self):
        self.assertTrue(validate_route(["x"]))


class TestRateLimit(unittest.TestCase):
    def test_missing_rejected(self):
        self.assertTrue(validate_rate_limit(None))

    def test_good(self):
        self.assertEqual(validate_rate_limit({"requests_per_second": 100}), [])

    def test_zero_rejected(self):
        self.assertTrue(validate_rate_limit({"requests_per_second": 0}))

    def test_bool_rejected(self):
        self.assertTrue(validate_rate_limit({"requests_per_second": True}))

    def test_absurd_rejected(self):
        self.assertTrue(validate_rate_limit({"requests_per_second": 999999}))


class TestAuditAndHandle(unittest.TestCase):
    def test_good_spec_passes(self):
        spec = {"rate_limit": {"requests_per_second": 50}, "routes": [dict(GOOD_ROUTE)]}
        self.assertEqual(audit_spec(spec), [])

    def test_empty_routes_flagged(self):
        self.assertTrue(audit_spec({"rate_limit": {"requests_per_second": 50}}))

    def test_duplicate_routes_flagged(self):
        spec = {
            "rate_limit": {"requests_per_second": 50},
            "routes": [dict(GOOD_ROUTE), dict(GOOD_ROUTE)],
        }
        self.assertTrue(any("duplicate" in f for f in audit_spec(spec)))

    def test_handle_good(self):
        spec = {"rate_limit": {"requests_per_second": 50}, "routes": [dict(GOOD_ROUTE)]}
        out = handle(json.dumps(spec))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")
        self.assertEqual(out["route_count"], 1)

    def test_handle_bad_spec(self):
        out = handle(json.dumps({"routes": [dict(GOOD_ROUTE)]}))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("[oops")["ok"])

    def test_handle_non_object(self):
        self.assertFalse(handle(json.dumps([1]))["ok"])


if __name__ == "__main__":
    unittest.main()

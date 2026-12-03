"""API deployment spec validator (dependency-free).

Checks an API Gateway deployment spec (JSON) against security guardrails:
HTTPS-only backends, mandatory rate limiting, no wildcard CORS combined with
credentials, valid path syntax, allowed HTTP methods. Runs offline; input is
a JSON document shaped like:

  {"routes": [{"path": "/items/{id}", "methods": ["GET"],
               "backend_url": "https://...", "cors": {...}}],
   "rate_limit": {"requests_per_second": 100}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import re
import sys

ALLOWED_METHODS = ("GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS")
PATH_RE = re.compile(r"^/[a-zA-Z0-9\-_/{}]*$")
PARAM_RE = re.compile(r"\{[a-zA-Z_][a-zA-Z0-9_]*\}")


def validate_path(path):
    """Return a list of problems with one route path."""
    problems = []
    if not isinstance(path, str) or not path.startswith("/"):
        return ["path must be a string starting with /"]
    if not PATH_RE.match(path):
        problems.append("path %r contains illegal characters" % path)
    if "//" in path:
        problems.append("path %r contains empty segments" % path)
    stripped = PARAM_RE.sub("", path)
    if "{" in stripped or "}" in stripped:
        problems.append("path %r has a malformed {param}" % path)
    if len(path) > 256:
        problems.append("path %r exceeds 256 characters" % path)
    return problems


def validate_cors(cors, route_path):
    """Return problems with a route's CORS block (may be None)."""
    if cors is None:
        return []
    if not isinstance(cors, dict):
        return ["route %r cors must be an object" % route_path]
    origins = cors.get("allowed_origins", [])
    credentials = bool(cors.get("allow_credentials", False))
    problems = []
    if credentials and "*" in origins:
        problems.append(
            "route %r combines wildcard origin with credentials" % route_path
        )
    if not isinstance(origins, list):
        problems.append("route %r cors allowed_origins must be a list" % route_path)
    return problems


def validate_route(route):
    """Return problems with one route object."""
    if not isinstance(route, dict):
        return ["route must be a JSON object"]
    problems = []
    path = route.get("path", "")
    problems.extend(validate_path(path))
    methods = route.get("methods")
    if not isinstance(methods, list) or not methods:
        problems.append("route %r must declare at least one method" % path)
    else:
        for m in methods:
            if m not in ALLOWED_METHODS:
                problems.append("route %r uses unsupported method %r" % (path, m))
    backend = route.get("backend_url")
    if backend is not None and not str(backend).startswith("https://"):
        problems.append("route %r backend is not HTTPS: %r" % (path, backend))
    problems.extend(validate_cors(route.get("cors"), path))
    return problems


def validate_rate_limit(rate_limit):
    """Return problems with the spec's rate limit policy (required)."""
    if rate_limit is None:
        return ["spec has no rate_limit policy; deployments must be rate-limited"]
    if not isinstance(rate_limit, dict):
        return ["rate_limit must be an object"]
    rps = rate_limit.get("requests_per_second")
    if isinstance(rps, bool) or not isinstance(rps, (int, float)) or rps <= 0:
        return ["rate_limit.requests_per_second must be a positive number"]
    if rps > 10000:
        return ["rate_limit %r is implausibly high; double-check" % rps]
    return []


def audit_spec(spec):
    """Audit a parsed spec and return a list of findings."""
    findings = []
    routes = spec.get("routes", [])
    if not routes:
        findings.append("spec declares no routes")
        return findings
    seen = set()
    for route in routes:
        findings.extend(validate_route(route))
        if isinstance(route, dict):
            key = (route.get("path", ""), tuple(sorted(route.get("methods", []) or [])))
            if key in seen:
                findings.append("duplicate route %r" % (route.get("path", ""),))
            seen.add(key)
    findings.extend(validate_rate_limit(spec.get("rate_limit")))
    return findings


def handle(raw):
    """Entry point: raw JSON spec -> result dict."""
    try:
        spec = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(spec, dict):
        return {"ok": False, "error": "spec must be a JSON object"}
    findings = audit_spec(spec)
    return {
        "ok": True,
        "route_count": len(spec.get("routes", [])),
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))

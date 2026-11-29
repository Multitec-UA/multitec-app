#!/usr/bin/env python3
"""Live end-to-end check of api.multitecua.com with REAL Firebase ID tokens of
multitecweb, minted without anyone's phone.

Interactive credential only (Sergio's gcloud, ADR 0016): it creates a throw-away
Identity Platform user `m6-e2e-<random>@multitecua.com` (email verified,
password provider), signs it in through the public Identity Toolkit REST API to
get a real ID token, runs the checks, and deletes the user in `finally`.

What it proves:
- live host: a REAL token signed by Google, right audience and issuer, verified
  @multitecua.com email, but provider `password` -> 401 (only Google sign-in
  counts); no token -> 401; IAP header -> 401; web files -> 404; /salud 200.
- optional `--local-image IMG`: the same real token against the real image run
  locally with the provider list widened to `password` IN THE TEST ONLY -> 200
  /api/v1/me, i.e. the signature/aud/iss/email checks accept a genuine token.

Usage: e2e_api_host.py --api-key <browser key> [--local-image mt-app:local]
Prints no token.
"""

from __future__ import annotations

import argparse
import json
import secrets
import subprocess
import sys
import time
import urllib.error
import urllib.request

PROJECT = "multitecweb"
HOST = "https://api.multitecua.com"
IDT = "https://identitytoolkit.googleapis.com"


def gcloud_token() -> str:
    return subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()


def call(method, url, body=None, headers=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={"Content-Type": "application/json", **(headers or {})})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            raw = r.read()
            return r.status, raw
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def check(name, ok, detail=""):
    print(("PASS " if ok else "FAIL ") + name + (f"  ({detail})" if detail else ""))
    return ok


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--api-key", required=True)
    ap.add_argument("--local-image")
    a = ap.parse_args()

    admin = {"Authorization": f"Bearer {gcloud_token()}", "x-goog-user-project": PROJECT}
    email = f"m6-e2e-{secrets.token_hex(4)}@multitecua.com"
    password = secrets.token_urlsafe(24)
    st, raw = call("POST", f"{IDT}/v1/projects/{PROJECT}/accounts", {"email": email, "password": password, "emailVerified": True}, admin)
    if st != 200:
        print("cannot create the test user:", st, raw[:200])
        return 2
    uid = json.loads(raw)["localId"]
    results = []
    try:
        st, raw = call("POST", f"{IDT}/v1/accounts:signInWithPassword?key={a.api_key}", {"email": email, "password": password, "returnSecureToken": True})
        if st != 200:
            print("cannot sign in the test user:", st, raw[:200])
            return 2
        tok = json.loads(raw)["idToken"]
        # Show the claims that matter (no signature, no token).
        import base64
        body = tok.split(".")[1]
        claims = json.loads(base64.urlsafe_b64decode(body + "=" * (-len(body) % 4)))
        print("token claims:", {k: claims.get(k) for k in ("iss", "aud", "email_verified")}, "provider:", claims["firebase"]["sign_in_provider"])

        bearer = {"Authorization": f"Bearer {tok}"}
        st, raw = call("GET", f"{HOST}/salud")
        results.append(check("live /salud 200", st == 200, st))
        st, raw = call("GET", f"{HOST}/api/v1/me")
        results.append(check("live no token -> 401", st == 401 and json.loads(raw) == {"code": "unauthenticated"}, st))
        st, raw = call("GET", f"{HOST}/api/v1/me", headers=bearer)
        results.append(check("live REAL token, password provider -> 401", st == 401 and json.loads(raw) == {"code": "unauthenticated"}, st))
        st, raw = call("GET", f"{HOST}/api/v1/me", headers={"Authorization": "Bearer " + tok[:-4] + "AAAA"})
        results.append(check("live tampered signature -> 401", st == 401, st))
        st, raw = call("GET", f"{HOST}/api/v1/me", headers={"X-Goog-IAP-JWT-Assertion": "fake:ana@multitecua.com"})
        results.append(check("live IAP header -> 401", st == 401, st))
        st, raw = call("GET", f"{HOST}/")
        results.append(check("live web files not served (404)", st == 404, st))

        if a.local_image:
            name = f"m6-e2e-{secrets.token_hex(3)}"
            code = (
                "import app.main as m, app.identity as i\n"
                "orig = i.FirebaseVerifier.__init__\n"
                "def init(self, p, **k):\n"
                "    orig(self, p, providers=('google.com', 'password'))\n"
                "i.FirebaseVerifier.__init__ = init\n"
                "import uvicorn; uvicorn.run(m.create_app(), host='0.0.0.0', port=8080)\n"
            )
            subprocess.run(["docker", "run", "-d", "--rm", "--name", name, "-p", "127.0.0.1:18080:8080",
                            "-e", "MT_AUTH_MODE=firebase", "-e", f"FIREBASE_PROJECT_ID={PROJECT}",
                            a.local_image, "python", "-c", code], check=True, stdout=subprocess.DEVNULL)
            try:
                for _ in range(30):
                    try:
                        if call("GET", "http://127.0.0.1:18080/salud")[0] == 200:
                            break
                    except OSError:
                        pass
                    time.sleep(1)
                st, raw = call("GET", "http://127.0.0.1:18080/api/v1/me", headers=bearer)
                # No feeds mounted locally: past identity the answer is 200 or
                # 503 feed_unavailable (with feeds, a throw-away user that is
                # in no member feed gets 403 not_member, audit R2 security 3);
                # a rejected token would be 401.
                ok = st == 200 or (st == 503 and b"feed_unavailable" in raw) or (
                    st == 403 and b"not_member" in raw)
                results.append(check("real image, real token (password allowed in test only) passes identity", ok, f"{st} {raw[:60]!r}"))
                st, _ = call("GET", "http://127.0.0.1:18080/api/v1/me", headers={"Authorization": "Bearer " + tok[:-4] + "AAAA"})
                results.append(check("real image, tampered signature -> 401", st == 401, st))
            finally:
                subprocess.run(["docker", "rm", "-f", name], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    finally:
        st, _ = call("POST", f"{IDT}/v1/projects/{PROJECT}/accounts:delete", {"localId": uid}, admin)
        print("test user deleted:", st == 200)
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())

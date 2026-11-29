#!/bin/sh
# Break one guard at a time, run the suite, restore. Proves each negative test bites.
# Run from server/ after: docker build -t mt-app-server-test -f Dockerfile.test .
# Every BROKEN line must report failures; RESTORED must be all passed.
set -u
IMAGE=${IMAGE:-mt-app-server-test}
run() { docker run --rm -v "$PWD":/s "$IMAGE" python -m pytest -q -p no:warnings -p no:cacheprovider "$@" 2>&1 | tail -1; }
brk() { # file python-replace-old python-replace-new label
  cp "$1" /tmp/mt-bak; python3 -c "import sys;p,o,n=sys.argv[1:4];s=open(p).read();assert o in s,'pattern';open(p,'w').write(s.replace(o,n,1))" "$1" "$2" "$3"
  echo "== BROKEN: $4"; run; cp /tmp/mt-bak "$1"
}
brk app/identity.py '    if not assertion:
        raise _unauthenticated()' '    if not assertion:
        return Identity(email=(request.headers.get("x-goog-authenticated-user-email") or "ana@multitecua.com").split(":")[-1])' "no-header guard (trust the plain email header)"
brk app/members.py 'return [c for c in customers if c.belongs_to(email) or (hint and c.id == hint)]' 'return list(customers)' "customer ownership filter"
brk app/members.py '        if fresh.customer not in {c.id for c in customers}:' '        if False:' "fresh-copy owner check before write"
brk app/members.py '        if not self.admins.contains(email):
            raise ApiError(403, "forbidden")' '        return None' "junta role guard"
brk app/adapters/billing.py '-cape-{int(value)}-{uuid.uuid4().hex}' '-cape-{int(value)}-{int(time.time() // 60)}' "idempotency key per minute (cancel-resume-cancel replays)"
brk app/main.py '        logging.getLogger(name).setLevel(logging.WARNING)' '        pass' "quiet httpx/stripe loggers (emails in logs)"
brk app/adapters/events.py 'out = [(until, item) for until, item in rows if until >= now]' 'out = [(until, item) for until, item in rows]' "past events filter"
brk app/members.py '        except BillingForbidden:
            log.warning("stripe key cannot write subscriptions: portal fallback")' '        except BillingForbidden:
            raise ApiError(503, "billing_unavailable") from None' "permission fallback to the billing portal"
brk app/identity.py '            if certs:
                log.warning' '            if False:
                log.warning' "IAP keys: keep the last good keys"
brk app/identity.py '        if claims.get("email_verified") is not True:' '        if False:' "firebase: email_verified"
brk app/identity.py '        if not local or not at or "@" in domain or domain != ALLOWED_DOMAIN:' '        if not local or not at:' "firebase: @multitecua.com only"
brk app/identity.py '        if provider not in self._providers:' '        if False:' "firebase: Google sign-in only (no password/custom users)"
brk app/identity.py '        claims = self._decode(token, self._project, clock_skew=self.SKEW)' '        claims = self._decode(token, None, clock_skew=self.SKEW)' "firebase: audience = the project"
brk app/identity.py '        if claims.get("iss") != self._issuer:' '        if False:' "firebase: issuer = securetoken/<project>"
brk app/identity.py '        if request.headers.get(IAP_HEADER) is not None:
            raise _unauthenticated()' '        pass' "api host refuses an IAP header"
brk app/identity.py '        assertion = request.headers.get(IAP_HEADER)
    if not assertion:' '        assertion = request.headers.get(IAP_HEADER) or _bearer(request)
    if not assertion:' "IAP host never reads Authorization"
brk app/identity.py '    if limiter is not None and not limiter.allow(identity.uid or identity.email):' '    if False:' "per-uid rate limit"
brk app/main.py '        if not api_only:
            identity_from_request(request)
            return' '        return' "event photos: token still required behind IAP"
brk app/main.py '        if not app.state.image_limiter.allow("anonymous-images"):' '        if False:' "event photos: shared anonymous limit on the api host"
brk app/main.py '    if api_only:
        # The phone host' '    if False:
        # The phone host' "api host serves no web files"
brk app/members.py '        return s.metadata.get("member_email", email).strip().lower() == email.strip().lower()' '        return True' "seat ownership: metadata.member_email must be the caller's"
brk app/members.py '            if s.id == seat_id:' '            if True:' "per-seat actions: the id must be one of the caller's own seats"
brk app/members.py '        if not isinstance(seat_id, str) or not SEAT_ID.match(seat_id):' '        if False:' "per-seat actions: id shape checked before any Stripe call"
brk app/members.py '        if seat_owner is not None and not self._seat_mine(fresh, seat_owner):' '        if False:' "per-seat write: owner re-check on the fresh copy"
brk app/photos.py '        and host.endswith(ALLOWED_SUFFIX)' '        and True' "photo SSRF guard: host must end .googleusercontent.com"
brk app/photos.py '        parts.scheme == "https"' '        True' "photo SSRF guard: https only" 
brk app/photos.py '                    if not allowed_url(url):
                        return None
                    with client.stream' '                    with client.stream' "photo SSRF guard: every redirect hop is checked"
brk app/photos.py '                        if media not in TYPES:' '                        if False:' "photo: image content types only"
brk app/main.py '        if not api_only and cross_site_write(request, public_base_url):' '        if False:' "R2: cross-site writes refused behind IAP (CSRF)"
brk app/main.py '        return site.strip().lower() != "same-origin"' '        return site.strip().lower() not in ("same-origin", "same-site", "cross-site")' "R2: only Sec-Fetch-Site same-origin may write"
brk app/main.py '    return origin.strip().lower().rstrip("/") not in allowed' '    return False' "R2: Origin fallback when there is no fetch metadata"
brk app/main.py '    if ctype != "application/json":
        raise ApiError(400, "bad_request")' '    pass' "R2: a body must be sent as application/json"
brk app/members.py '        done = self._write_cape(email, sub, customers, value, seat_owner=email)' '        done = self._write_cape(email, sub, customers, value)' "R2: old seat routes re-check member_email on the fresh copy"
brk app/main.py '        if api_only and not service.known_account(identity.email):' '        if False:' "R2: api host wants a known account (member feeds or board)"
brk app/adapters/events.py '        rows = self.rows + self.unconfirmed if include_tentative else self.rows' '        rows = self.rows + self.unconfirmed' "R2: provisional events only on ?include=tentative"
brk app/adapters/billing.py '                self._invoices_forbidden_until = time.monotonic() + self._forbidden_ttl' '                pass' "R2: an invoices 403 is remembered"
brk app/adapters/events.py '            if last_month is not None and last_month > first:' '            if False:' "R3: a month-only event keeps its end month"
echo "== RESTORED"; run

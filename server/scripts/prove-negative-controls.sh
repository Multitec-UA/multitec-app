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
        raise HTTPException(status_code=401, detail={"code": "unauthenticated"})' '    if not assertion:
        return Identity(email=(request.headers.get("x-goog-authenticated-user-email") or "ana@multitecua.com").split(":")[-1])' "no-header guard (trust the plain email header)"
brk app/members.py 'return [c for c in customers if c.belongs_to(email) or (hint and c.id == hint)]' 'return list(customers)' "customer ownership filter"
brk app/members.py '        if fresh.customer not in {c.id for c in customers}:' '        if False:' "fresh-copy owner check before write"
brk app/members.py '        if not self.admins.contains(email):
            raise ApiError(403, "forbidden")' '        return None' "junta role guard"
brk app/adapters/billing.py '-cape-{int(value)}-{uuid.uuid4().hex}' '-cape-{int(value)}-{int(time.time() // 60)}' "idempotency key per minute (cancel-resume-cancel replays)"
brk app/main.py '        logging.getLogger(name).setLevel(logging.WARNING)' '        pass' "quiet httpx/stripe loggers (emails in logs)"
brk app/adapters/events.py 'return [item for until, item in self.rows if until >= now]' 'return [item for until, item in self.rows]' "past events filter"
brk app/members.py '        except BillingForbidden:
            log.warning("stripe key cannot write subscriptions: portal fallback")' '        except BillingForbidden:
            raise ApiError(503, "billing_unavailable") from None' "permission fallback to the billing portal"
brk app/identity.py '            if certs:
                log.warning' '            if False:
                log.warning' "IAP keys: keep the last good keys"
echo "== RESTORED"; run

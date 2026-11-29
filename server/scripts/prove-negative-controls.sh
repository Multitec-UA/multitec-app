#!/bin/sh
# Break one guard at a time, run the suite, restore. Proves each negative test bites.
set -u
run() { docker run --rm -v $PWD:/s mt-app-server-test python -m pytest -q -p no:warnings "$@" 2>&1 | tail -1; }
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
echo "== RESTORED"; run

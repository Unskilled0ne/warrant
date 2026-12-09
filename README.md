> **Moved.** This guard is now `warrant` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# warrant

**Object-level authorization that proves — in CI — it closes the IDOR a naive handler leaves open.**

Broken Object-Level Authorization (IDOR/BOLA) is the most common serious web
bug: an endpoint looks a record up by an id from the request and returns it
without checking the caller is allowed to see *that* record. Change the id, read
someone else's data. `warrant` shows the leak **actually happening**, then shows
the ownership check closing it — on every push.

```
fetch_unsafe(store, "doc-1")                 ─► returns alice's record to anyone  → IDOR (the risk)
fetch_safe(store, "doc-1", caller="alice")   ─► returns it                         → ALLOW (owner)
fetch_safe(store, "doc-1", caller="bob")     ─► Denied                             → BLOCK (not owner)
fetch_safe(store, "doc-1", "root", admin)    ─► returns it                         → ALLOW (role override)
fetch_safe(store, "doc-404", "alice")        ─► NotFound                           → not a leak
```

## How it works

[`warrant.py`](warrant.py):

- **`fetch_safe`** — looks the record up, then authorizes **on the object**: the
  caller must be the record's owner, or an admin. A non-owner gets `Denied`; a
  missing id gets `NotFound`. The key idea is that authenticating the request
  (knowing *who* is calling) is not the same as authorizing the object (may they
  touch *this* one) — the check must use the record's owner, not just the route.
- **`fetch_unsafe`** — returns any record by id, included only to demonstrate
  the IDOR in the tests.

## Run it

Requires Docker.

```bash
bash tests/run_authz.sh
```

Expected tail:

```
 warrant object authz: 6 passed, 0 failed
```

## Layout

```
warrant.py             fetch_safe (ownership/role check) + fetch_unsafe (the demo)
tests/test_warrant.py  the two-way proof (IDOR demonstrated, then denied; owner/admin allowed)
tests/run_authz.sh     runs it in a pinned Python image
.github/workflows/     CI: the object-authz proof + shellcheck
```

## Limits (what this does and does not prove)

- **Authorize every object access, not just this one shape.** The check must sit
  on every read *and* write of every object type — list endpoints, nested
  resources and bulk operations included. A single unguarded handler reopens the
  hole. warrant shows the pattern to apply uniformly.
- **Ownership here is a simple field; real models are richer.** Teams, sharing,
  roles and hierarchical resources need a real policy (RBAC/ReBAC/ABAC); the
  point is that the decision is made from the object's own attributes, not from
  a trusted-looking id.
- **NotFound vs Denied can leak existence.** warrant returns `NotFound` for
  missing ids and `Denied` for others' records, which is readable for a demo;
  where object existence is itself sensitive, return a uniform `NotFound` for
  both so an attacker cannot enumerate which ids exist.
- **Never rely on unguessable ids as the control.** UUIDs raise the bar but are
  not authorization — they leak via logs, referrers and sharing. The server must
  still check.

## License

MIT — see [LICENSE](LICENSE).

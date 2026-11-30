# 06 · Templates, sed & validating

## How `templates/` works

Each file in `templates/` is a commented, valid-shaped manifest with
**named placeholders** for everything that changes per app:

| Placeholder | Meaning | Example |
|---|---|---|
| `__APP__` | app name, also the namespace | `code-server` |
| `__VOLUME__` | what a disk holds; the PVC name becomes `__APP__-__VOLUME__` | `data`, `config`, `db` |
| `__SIZE__` | disk size | `10Gi` |
| `__STORAGE_CLASS__` | who provides the disk | `local-path` |
| `__COMPONENT__` | role of the workload | `ide`, `web`, `db` |
| `__IMAGE__` | image with a pinned tag | `codercom/code-server:4.146.0` |
| `__PORT__` | port the app listens on | `8080` |
| `__HEALTH_PATH__` | HTTP path that answers 200 when healthy | `/healthz` |
| `__MOUNT_PATH__` | where the disk appears in the container | `/home/coder` |
| `__SECRET_ENV__` | env var the app reads; also the key in the `__APP__-auth` Secret | `PASSWORD` |
| `__MEM_REQUEST__` / `__MEM_LIMIT__` / `__CPU_REQUEST__` | resource budget | `256Mi` / `2Gi` / `100m` |
| `__SERVICE_TYPE__` | how the Service is exposed | `NodePort` (later `LoadBalancer`/`ClusterIP`) |
| `__NODE_PORT__` | port on the machine, 30000–32767 | `30880` |
| `__RUN_AS_USER__` | numeric uid of the image's user (hardened securityContext) | `1000` |
| `__AUTOMOUNT_TOKEN__` | mount a Kubernetes API token into the pod? (`false` for most apps) | `true` for code-server |

**Adding a new placeholder** takes three edits: use it in a template, add a
variable to each app's `values.sh`, and add its name to `REQUIRED` in
`scripts/render.sh`. Forget one and the script stops with an error saying which.

**Values containing `/`** (images, paths) need a different sed delimiter,
because `/` would end the expression early: `s|__IMAGE__|codercom/code-server:4.146.0|g`.
`s|old|new|g` works exactly like `s/old/new/g`.

**Naming conventions the templates share,** so files connect without extra
wiring: namespace = `__APP__`, PVC = `__APP__-__VOLUME__`, Secret = `__APP__-auth`.

Lab-wide values (`part-of: k3s-lab`, `managed-by: argocd`) are written in
directly, since they never change.

Placeholders use `_` and capitals on purpose: Kubernetes names can't contain
them, so a missed one gets rejected by the server.

## Filling a template

```bash
sed -e 's/__APP__/code-server/g' \
    -e 's/__VOLUME__/data/g' \
    -e 's/__SIZE__/10Gi/g' \
    -e 's/__STORAGE_CLASS__/local-path/g' \
    templates/pvc.yaml > apps/code-server/pvc.yaml

grep -v '^\s*#' apps/code-server/pvc.yaml | grep '__'   # leftovers? should print nothing
kubectl apply --dry-run=client -f apps/code-server/pvc.yaml
```

## sed, explained

`sed` = **s**tream **ed**itor. It reads text line by line, edits it, and
prints the result.

```
s / __APP__ / code-server / g
│      │           │        └─ g = global: EVERY match on the line, not just the first
│      │           └────────── the replacement
│      └────────────────────── what to search for
└───────────────────────────── s = substitute
```

```bash
echo "__APP__ and __APP__" | sed 's/__APP__/x/'     # → x and __APP__
echo "__APP__ and __APP__" | sed 's/__APP__/x/g'    # → x and x
echo "hello world" | sed 's/o/0/g'                  # → hell0 w0rld
```

| Piece | Meaning |
|---|---|
| `-e '...'` | one edit expression; several run in order on every line |
| `\` at line end | the command continues on the next line |
| `sed ... file` | reads the file and prints to the screen. **The file is unchanged** |
| `> out.yaml` | shell redirect: write the output to a file, **overwriting** it |
| `sed -i ...` | edit **in place**, changing the file itself. No undo |

**Never** use `-i` or `>` on a file in `templates/`.

## cp vs mv

| Command | Result |
|---|---|
| `cp a b` | two files; the original stays |
| `mv a b` | one file; the original moves (this is also how you rename) |

A template once vanished because `mv` was used instead of `cp`. Generating
with `sed ... > file` avoids that entirely.

## Dry runs: client vs server

Neither creates anything.

| Command | Checks | Misses |
|---|---|---|
| `kubectl apply --dry-run=client -f f.yaml` | YAML structure, known fields | **names** (accepts `__APP__`), whether namespaces and other objects exist |
| `kubectl apply --dry-run=server -f f.yaml` | everything the real API server checks, including naming rules | nothing, but fails with `namespace not found` until the namespace exists |

Use `client` for files whose namespace doesn't exist yet, plus the `grep`
leftover check. Use `server` whenever you can.

Validate a whole folder: `kubectl apply --dry-run=client -f apps/code-server/`

## Shell habits

- `echo $?` right after a command prints its exit code: `0` = success.
- `ls -l file` shows that a file exists, its size, and who owns it.
- `sudo` needs a real terminal to ask for a password. In Claude Code's `!`
  prompt it fails silently, so run sudo commands in a normal terminal.

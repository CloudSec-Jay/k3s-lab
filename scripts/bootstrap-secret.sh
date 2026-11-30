#!/usr/bin/env bash
# =============================================================================
# bootstrap-secret.sh: create an app's password Secret in the cluster
# -----------------------------------------------------------------------------
# USAGE
#   ./scripts/bootstrap-secret.sh <app>       e.g.  ./scripts/bootstrap-secret.sh code-server
#
# WHAT IT DOES
#   reads   apps/<app>/values.sh   (APP, SECRET_ENV)
#   creates namespace <APP>        if missing (Argo CD adopts it on first sync)
#   creates Secret <APP>-auth      with one key, <SECRET_ENV>, from a hidden prompt
#
# The password goes straight from the prompt to the cluster. It is never
# written to a file, to git, or to your shell history.
#
# Safe to re-run: if the Secret already exists it does nothing.
# To CHANGE a password: delete the Secret, re-run, then restart the app
#   kubectl delete secret <APP>-auth -n <APP>
#   ./scripts/bootstrap-secret.sh <app>
#   kubectl rollout restart deployment/<APP> -n <APP>
#
# Temporary: replaced by Sealed Secrets later (see docs/README.md roadmap).
# =============================================================================
set -euo pipefail
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

die() { printf '\e[31mERROR:\e[0m %s\n' "$*" >&2; exit 1; }

# --- 1. which app; load its values -------------------------------------------
app="${1:-}"
[[ -n "$app" ]] || die "no app given. Usage: ./scripts/bootstrap-secret.sh <app>"

cd "$(dirname "${BASH_SOURCE[0]}")/.."
values="apps/$app/values.sh"
[[ -f "$values" ]] || die "$values not found"

# shellcheck source=/dev/null
source "$values"
[[ -n "${APP:-}" && -n "${SECRET_ENV:-}" ]] || die "$values must set APP and SECRET_ENV"
[[ "$APP" == "$app" ]] || die "APP=$APP in $values, but you asked for '$app'"

# Same naming convention the Deployment template uses (secretKeyRef.name: __APP__-auth)
secret="$APP-auth"
ns="$APP"

# --- 2. namespace: create only if missing --------------------------------------
# ">/dev/null 2>&1" hides output and errors; "||" runs the right side only if
# the left side failed. So: "if it doesn't exist, create it".
kubectl get namespace "$ns" >/dev/null 2>&1 || kubectl create namespace "$ns"

# --- 3. never overwrite an existing password ------------------------------------
if kubectl get secret "$secret" -n "$ns" >/dev/null 2>&1; then
  echo "Secret $ns/$secret already exists, nothing to do."
  exit 0
fi

# --- 4. ask twice, hidden ---------------------------------------------------------
#   -r  take input literally (backslashes aren't special)
#   -s  silent: nothing echoes while you type
#   -p  the prompt text
read -rsp "$APP $SECRET_ENV: " pw1; echo
read -rsp "again: " pw2; echo
[[ -n "$pw1" ]]        || die "empty password"
[[ "$pw1" == "$pw2" ]] || die "passwords didn't match"

# --- 5. create the Secret, then forget the password -------------------------------
kubectl create secret generic "$secret" -n "$ns" --from-literal="$SECRET_ENV=$pw1"
unset pw1 pw2

echo "created $ns/$secret (key: $SECRET_ENV)"
echo "check:  kubectl describe secret $secret -n $ns   (shows key + size, never the value)"

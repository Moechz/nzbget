#!/bin/sh
# ===========================================================================
# Functional smoke test for the NZBGet TOS package (run inside stage.py's
# isolated staging: one container, a free loopback port and a temp data dir).
#
# Usage: bash test/smoke.sh http://127.0.0.1:<port>
# Exit code 0 = the core flow works, non-zero = the package is not usable.
#
# It checks the authentication boundary and the API, not just "the port
# answers": the upstream image ships a well-known password, the wrapper must
# replace it, publish the generated password in /config/control-password.txt
# (F10: never in the log) and accept it for both the web UI and JSON-RPC.
# ===========================================================================
set -u

BASE="${1:?usage: smoke.sh <base-url>}"
DOCKER="${TOSDOCKER_DOCKER:-/Volume1/@apps/DockerEngine/dockerd/bin/docker}"
[ -w /var/run/docker.sock ] 2>/dev/null || SUDO="sudo -n"
SUDO="${SUDO:-}"

fail() { echo "  [FAIL] $*"; exit 1; }
cleanup() { rm -f /tmp/nzbget-smoke.$$; }
trap cleanup EXIT

# stage.py uses project stage<appid>, smoke.py uses smoke<appid>.
CONTAINER=""
for project in stagenzbgetdocker smokenzbgetdocker; do
  CONTAINER=$($SUDO "$DOCKER" ps --filter "label=com.docker.compose.project=$project" \
              --format '{{.Names}}' 2>/dev/null | head -n 1)
  [ -n "$CONTAINER" ] && break
done
[ -n "$CONTAINER" ] || fail "staging container not found (project stagenzbgetdocker)"

# 1. unauthenticated access must be rejected
code=$(curl -s -o /dev/null -w '%{http_code}' -m 5 "$BASE/" || true)
[ "$code" = 401 ] || fail "GET / without credentials -> $code (expected 401)"

# 2. a wrong password must be rejected
code=$(curl -s -o /dev/null -w '%{http_code}' -m 5 -u nzbget:definitely-wrong "$BASE/" || true)
[ "$code" = 401 ] || fail "GET / with a wrong password -> $code (expected 401)"

# 3. the generated password must exist, be private and work (F10: file, not log)
pw=$($SUDO "$DOCKER" exec "$CONTAINER" cat /config/control-password.txt 2>/dev/null | tr -d '\r\n')
[ -n "$pw" ] || fail "/config/control-password.txt is missing or empty"
mode=$($SUDO "$DOCKER" exec "$CONTAINER" stat -c '%a' /config/control-password.txt 2>/dev/null)
[ "$mode" = 600 ] || fail "control-password.txt mode is ${mode:-unknown} (expected 600)"
code=$(curl -s -o /tmp/nzbget-smoke.$$ -w '%{http_code}' -m 10 -u "nzbget:$pw" "$BASE/")
[ "$code" = 200 ] || fail "GET / with the generated password -> $code (expected 200)"
grep -qi 'nzbget' /tmp/nzbget-smoke.$$ || fail "the authenticated page contains no NZBGet markup"

# 4. the authenticated API must answer (version is a side-effect-free call)
rpc=$(curl -s -m 10 -u "nzbget:$pw" -H 'Content-Type: application/json' \
      -d '{"method":"version","params":[]}' "$BASE/jsonrpc" || true)
printf '%s' "$rpc" | grep -q '"result"' || fail "authenticated JSON-RPC version call failed: $rpc"

# 5. the generated password must not be in the container log (F10)
if $SUDO "$DOCKER" logs "$CONTAINER" 2>&1 | grep -qF "$pw"; then
  fail "the generated password appears in the container log (F10)"
fi

echo "  [ OK ] 401 unauthenticated, 401 wrong password, 200 + JSON-RPC with the generated file password, no password in the log"
exit 0

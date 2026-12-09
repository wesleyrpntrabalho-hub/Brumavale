#!/usr/bin/env bash
set -euo pipefail
# Keep every test isolated from other tests and from a real local save.
logs="$(mktemp -d)"
export BRUMAVALE_TEST_LOGS="$logs"
export BRUMAVALE_TEST_JOBS="${BRUMAVALE_TEST_JOBS:-3}"
trap 'rm -rf "$logs"' EXIT
find tests -maxdepth 1 -name 'test_*.gd' ! -name test_coop.gd -print0 | sort -z | xargs -0 -r -P "$BRUMAVALE_TEST_JOBS" -n1 bash -c '
  file="$1"
  log="$BRUMAVALE_TEST_LOGS/$(basename "$file").log"
  home="$(mktemp -d)"
  if XDG_DATA_HOME="$home" timeout 180 godot --headless --script "$file" >"$log" 2>&1; then
    echo "PASS $file"
  else
    status=$?
    echo "FAIL $file (exit $status)"
    cat "$log"
    rm -rf "$home"
    exit "$status"
  fi
  # Godot can exit zero for a script error; do not let that pass.
  if grep -E "SCRIPT ERROR|Parse Error|Failed loading resource" "$log"; then
    cat "$log"
    rm -rf "$home"
    exit 1
  fi
  rm -rf "$home"
' _
# Keep network tests paired, but saves and logs separate.
mkdir -p "$logs/host-home" "$logs/guest-home"
XDG_DATA_HOME="$logs/host-home" timeout 60 godot --headless --script tests/test_coop.gd -- --host >"$logs/host.log" 2>&1 &
host=$!
sleep 1
if ! XDG_DATA_HOME="$logs/guest-home" timeout 60 godot --headless --script tests/test_coop.gd >"$logs/guest.log" 2>&1; then
  cat "$logs/host.log" "$logs/guest.log"
  wait "$host" || true
  exit 1
fi
wait "$host" || { status=$?; cat "$logs/host.log" "$logs/guest.log"; echo "COOP host process exited $status"; exit "$status"; }
cat "$logs/host.log" "$logs/guest.log"
grep -q 'HOST OK' "$logs/host.log" || { echo "Missing host success marker"; exit 1; }
grep -q 'COOP OK:' "$logs/guest.log" || { echo "Missing guest success marker"; exit 1; }
if grep -E 'SCRIPT ERROR|Parse Error|Failed loading resource' "$logs/"{host,guest}.log; then exit 1; fi
echo "ALL REGRESSION TESTS PASSED"

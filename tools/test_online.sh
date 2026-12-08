#!/usr/bin/env bash
set -euo pipefail
export PORT="${BRUMAVALE_RELAY_PORT:-18263}"
export BRUMAVALE_RELAY_TEST="ws://127.0.0.1:$PORT/ws"
logs="$(mktemp -d)"
python server/relay.py >"$logs/relay.log" 2>&1 &
relay=$!
trap 'kill "$relay" 2>/dev/null || true; wait "$relay" 2>/dev/null || true; rm -rf "$logs"' EXIT
for i in $(seq 1 30); do
  if curl -fsS --noproxy '*' "http://127.0.0.1:$PORT/health" >/dev/null 2>&1; then break; fi
  sleep .2
done
curl -fsS --noproxy '*' "http://127.0.0.1:$PORT/health"
if ! XDG_DATA_HOME="$logs/data" timeout 90 godot --headless --script tests/online_integration.gd >"$logs/game.log" 2>&1; then
  cat "$logs/game.log" "$logs/relay.log"; exit 1
fi
cat "$logs/game.log"
grep -q 'ONLINE GAMEPLAY: .* · OK' "$logs/game.log"
if grep -E "SCRIPT ERROR|Parse Error|Failed loading resource" "$logs/game.log"; then exit 1; fi

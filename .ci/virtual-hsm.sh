#!/usr/bin/env bash
# Each GitHub Actions test job has its own runner and private device state.
set -euo pipefail

case "${1:-}" in
  stop)
    kill "$VIRTUAL_HSM_PID" 2>/dev/null || true
    exit 0
    ;;
  start) ;;
  *) echo "Usage: $0 start|stop" >&2; exit 2 ;;
esac

connector="$RUNNER_TEMP/virtual-hsm/pkcs11rs-connector"
chmod +x "$connector"
state=$(mktemp -d "$RUNNER_TEMP/yubihsm.XXXXXXXX")
serial=98765432
address=127.0.0.1:12346
"$connector" --listen "$address" --hardware-discovery false \
  --serials "$serial" --legacy-serial "$serial" \
  --virtual-yubihsm "$serial=$state" > "$state/connector.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT

# Never direct the reset step at a default connector or an unverified device.
for attempt in {1..100}; do
  kill -0 "$pid" 2>/dev/null || break
  if status=$(curl --noproxy '*' -fs --max-time 1 "http://$address/connector/status") &&
     grep -qx 'status=OK' <<< "$status" &&
     grep -qx "serial=$serial" <<< "$status" &&
     kill -0 "$pid" 2>/dev/null; then
    echo "DEFAULT_CONNECTOR_URL=http://$address" >> "$GITHUB_ENV"
    echo "VIRTUAL_HSM_PID=$pid" >> "$GITHUB_ENV"
    trap - EXIT
    exit 0
  fi
  sleep 0.1
done
cat "$state/connector.log" >&2
echo "Virtual YubiHSM did not become ready" >&2
exit 1

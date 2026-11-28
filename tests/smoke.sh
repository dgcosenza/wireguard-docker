#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:?Usage: $0 <image-ref>}"
CTR="wg-smoke-$$"
TMPDIR="$(mktemp -d)"

cleanup() {
  docker rm -f "$CTR" >/dev/null 2>&1 || true
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "==> Starting WireGuard container in server mode (2 named peers)"
docker run -d --name "$CTR" \
  --cap-add NET_ADMIN \
  --device /dev/net/tun:/dev/net/tun \
  --sysctl net.ipv4.conf.all.src_valid_mark=1 \
  -e SERVERURL="wireguard.example.test" \
  -e SERVERPORT="51820" \
  -e PEERS="alice,bob" \
  -e LOG_CONFS="false" \
  -v "${TMPDIR}:/config" \
  "$IMAGE" >/dev/null

echo "==> Waiting for Docker HEALTHCHECK status=healthy"
for _ in $(seq 1 40); do
  st="$(docker inspect -f '{{.State.Health.Status}}' "$CTR")"
  [ "$st" = "healthy" ] && break
  sleep 1
done
if [ "$(docker inspect -f '{{.State.Health.Status}}' "$CTR")" != "healthy" ]; then
  docker logs "$CTR" || true
  exit 1
fi

echo "==> Verifying live wg0 interface and generated peer artifacts"
docker exec "$CTR" wg show wg0 | grep -q "public key:"
[ "$(docker exec "$CTR" wg show wg0 peers | wc -l)" -eq 2 ]
test -s "${TMPDIR}/peer_alice/peer_alice.conf"
test -s "${TMPDIR}/peer_alice/peer_alice.png"
test -s "${TMPDIR}/peer_bob/peer_bob.conf"

echo "==> Negative healthcheck test (tearing down wg0)"
docker exec "$CTR" wg-quick down /etc/wireguard/wg0.conf >/dev/null
if docker exec "$CTR" /usr/local/bin/wireguard-healthcheck; then
  echo "ERROR: healthcheck passed after wg0 was torn down!" >&2
  exit 1
fi
echo "==> WireGuard smoke test PASSED."

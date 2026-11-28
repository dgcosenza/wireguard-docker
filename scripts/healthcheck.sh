#!/usr/bin/env bash
set -euo pipefail
[ -r /tmp/wireguard.ifaces ] || exit 1
count=0
while IFS= read -r iface; do
  [ -z "$iface" ] && continue
  wg show "$iface" public-key >/dev/null 2>&1 || exit 1
  count=$((count + 1))
done < /tmp/wireguard.ifaces
[ "$count" -gt 0 ] || exit 1

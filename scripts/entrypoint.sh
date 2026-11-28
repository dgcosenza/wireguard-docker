#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/wg_confs /config/server /etc/wireguard
chmod 700 /config/wg_confs /config/server

# Detect native kernel WireGuard; fall back cleanly to patched wireguard-go userspace.
if ! ip link add dev wgtest0 type wireguard 2>/dev/null; then
  export WG_QUICK_USERSPACE_IMPLEMENTATION=/usr/local/bin/wireguard-go
  echo "Kernel WireGuard unavailable; using patched wireguard-go userspace implementation."
else
  ip link del dev wgtest0 2>/dev/null || true
  echo "Using native Linux kernel WireGuard module."
fi

generate_server_configs() {
  local server_url="${SERVERURL}"
  local server_port="${SERVERPORT:-51820}"
  local subnet_prefix
  subnet_prefix="$(echo "${INTERNAL_SUBNET:-172.20.13.0}" | awk -F. '{print $1"."$2"."$3}')"
  local peer_dns="${PEERDNS:-1.1.1.1}"
  [ "${peer_dns}" = "auto" ] && peer_dns="${subnet_prefix}.1"
  local allowed_ips="${ALLOWEDIPS:-0.0.0.0/0, ::/0}"

  if [ ! -f /config/server/privatekey-server ]; then
    umask 077
    wg genkey | tee /config/server/privatekey-server | wg pubkey > /config/server/publickey-server
  fi
  local srv_priv srv_pub
  srv_priv="$(cat /config/server/privatekey-server)"
  srv_pub="$(cat /config/server/publickey-server)"

  # Parse PEERS: integer N -> 1..N, or comma-separated peer names
  local peer_list=()
  if [[ "${PEERS:-1}" =~ ^[0-9]+$ ]]; then
    local i
    for i in $(seq 1 "${PEERS}"); do peer_list+=("${i}"); done
  else
    IFS=',' read -r -a peer_list <<< "${PEERS}"
  fi

  umask 077
  cat > /config/wg_confs/wg0.conf <<EOF
[Interface]
Address = ${subnet_prefix}.1/24
ListenPort = ${server_port}
PrivateKey = ${srv_priv}
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth+ -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth+ -j MASQUERADE
EOF

  local octet=2
  local p
  for p in "${peer_list[@]}"; do
    p="$(echo "$p" | tr -cd 'A-Za-z0-9_-')"
    [ -z "$p" ] && continue
    local pdir="/config/peer_${p}"
    mkdir -p "$pdir"
    if [ ! -f "${pdir}/privatekey-peer_${p}" ]; then
      wg genkey | tee "${pdir}/privatekey-peer_${p}" | wg pubkey > "${pdir}/publickey-peer_${p}"
      wg genpsk > "${pdir}/presharedkey-peer_${p}"
    fi
    local p_priv p_pub p_psk p_ip
    p_priv="$(cat "${pdir}/privatekey-peer_${p}")"
    p_pub="$(cat "${pdir}/publickey-peer_${p}")"
    p_psk="$(cat "${pdir}/presharedkey-peer_${p}")"
    p_ip="${subnet_prefix}.${octet}"
    octet=$((octet + 1))

    cat >> /config/wg_confs/wg0.conf <<EOF

[Peer]
# peer_${p}
PublicKey = ${p_pub}
PresharedKey = ${p_psk}
AllowedIPs = ${p_ip}/32
EOF

    local keepalive_line=""
    if [ "${PERSISTENTKEEPALIVE_PEERS:-}" = "all" ] || [[ ",${PERSISTENTKEEPALIVE_PEERS:-}," == *",${p},"* ]]; then
      keepalive_line="PersistentKeepalive = 25"
    fi

    cat > "${pdir}/peer_${p}.conf" <<EOF
[Interface]
Address = ${p_ip}/32
PrivateKey = ${p_priv}
ListenPort = ${server_port}
DNS = ${peer_dns}

[Peer]
PublicKey = ${srv_pub}
PresharedKey = ${p_psk}
Endpoint = ${server_url}:${server_port}
AllowedIPs = ${allowed_ips}
${keepalive_line}
EOF
    qrencode -o "${pdir}/peer_${p}.png" < "${pdir}/peer_${p}.conf"
    if [ "${LOG_CONFS:-true}" = "true" ]; then
      echo "=== PEER ${p} (${p_ip}) ==="
      qrencode -t ansiutf8 < "${pdir}/peer_${p}.conf" || true
    fi
  done
}

# Generate server config only when SERVERURL is set and no custom wg0.conf exists yet
if [ -n "${SERVERURL:-}" ] && [ ! -f /config/wg_confs/wg0.conf ]; then
  generate_server_configs
fi

shopt -s nullglob
CONFS=(/config/wg_confs/*.conf)
if [ "${#CONFS[@]}" -eq 0 ]; then
  echo "ERROR: No /config/wg_confs/*.conf found and SERVERURL is unset." >&2
  exit 1
fi

ACTIVE_IFACES=()
cleanup() {
  echo "Shutting down WireGuard interfaces..."
  local iface
  for iface in "${ACTIVE_IFACES[@]}"; do
    wg-quick down "/etc/wireguard/${iface}.conf" || true
  done
  exit 0
}
trap cleanup TERM INT

for cfg in "${CONFS[@]}"; do
  base="$(basename "$cfg")"
  iface="${base%.conf}"
  cp -f "$cfg" "/etc/wireguard/${base}"
  chmod 600 "/etc/wireguard/${base}"
  echo "Bringing up WireGuard interface ${iface}..."
  wg-quick up "/etc/wireguard/${base}"
  ACTIVE_IFACES+=("${iface}")
done

printf '%s\n' "${ACTIVE_IFACES[@]}" > /tmp/wireguard.ifaces
echo "WireGuard ready (${#ACTIVE_IFACES[@]} interface(s): ${ACTIVE_IFACES[*]})."

# Stay resident until SIGTERM/SIGINT
while true; do
  sleep 30 &
  wait $! || true
done

# WireGuard - Hardened Debian 13 (trixie-slim) VPN Server & Client

[![Daily CI](https://github.com/dgcosenza/wireguard-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/wireguard-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/wireguard-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/wireguard-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/wireguard-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/wireguard-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/wireguard-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/17215/badge)](https://www.bestpractices.dev/projects/17215)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fwireguard%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fwireguard%2Fsupply-chain.json)](https://github.com/dgcosenza/wireguard-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fwireguard%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/wireguard-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/wireguard-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/wireguard-docker?label=version&logo=github)](https://github.com/dgcosenza/wireguard-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/wireguard-docker?label=released&logo=github)](https://github.com/dgcosenza/wireguard-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/wireguard-docker?logo=github)](https://github.com/dgcosenza/wireguard-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/wireguard?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/wireguard)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/wireguard/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/wireguard)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/pkgs/container/wireguard)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/wireguard-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-GPL--2.0--only-green?logo=opensourceinitiative&logoColor=white)](https://github.com/WireGuard/wireguard-tools/blob/master/COPYING)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/wireguard-docker?logo=github)](https://github.com/dgcosenza/wireguard-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Networking, DNS & VPN):** Fast, modern kernel/userspace WireGuard VPN server and client container (wireguard-tools + wireguard-go fallback) for encrypted site-to-site and remote access tunnels.

A hardened, source-built multi-arch **WireGuard** VPN server and client container on **Debian 13 (`trixie-slim`)**, combining official `WireGuard/wireguard-tools` and a Go-patched `WireGuard/wireguard-go` userspace fallback - maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/wireguard`](https://hub.docker.com/r/dgcosenza/wireguard)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/wireguard`](https://github.com/dgcosenza/wireguard-docker/pkgs/container/wireguard) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/wireguard`](https://gitlab.com/dgcosenza/containers/container_registry/13089937) (identical signed digest)
- **Source Repository:** [`dgcosenza/wireguard-docker`](https://github.com/dgcosenza/wireguard-docker)

## Overview

`dgcosenza/wireguard` is a drop-in replacement for `lscr.io/linuxserver/wireguard` supporting both **server mode** (automatic key/PSK/peer config and QR code generation under `/config`) and **client mode** (mounting pre-existing `/config/wg_confs/*.conf`). It uses the native Linux kernel WireGuard module automatically whenever present and falls back transparently to a source-built, Go-patched `wireguard-go` binary in unprivileged or kernel-module-less environments.

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| wireguard-tools | `1.0.20260223` |
| Go toolchain | `1.27.5` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Uncompressed size (per arch) | `amd64: 38.9 MB, arm64: 130.1 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/wireguard@sha256:700f2dd3fd2094bd295eae078d4f1f45907777bcfd3f3c82c65568625da82f70` |
| GHCR mirror | `ghcr.io/dgcosenza/wireguard@sha256:700f2dd3fd2094bd295eae078d4f1f45907777bcfd3f3c82c65568625da82f70` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/wireguard@sha256:700f2dd3fd2094bd295eae078d4f1f45907777bcfd3f3c82c65568625da82f70` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (20 upstream-unfixed) |
<!-- versions:end -->

## Supported Tags

Identical signed multi-arch digests are published to **Docker Hub** (`dgcosenza/wireguard`), **GHCR** (`ghcr.io/dgcosenza/wireguard`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/wireguard`).

| Tag | Policy | Description |
| --- | --- | --- |
| `latest` | Moving | Latest verified multi-arch build passing all CVE, Dive, and live-tunnel smoke gates. |
| `<version>` (e.g. `1.0.20260223`) | Moving | Latest verified build for that `wireguard-tools` release. |
| `<version>-<YYYYMMDD>` | **Immutable** | Date-stamped daily security rebuild. |
| `sha-<short>` | **Immutable** | Git commit tag from this repository. |

**Retention policy:** Floating/series tags (`latest`, version series) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays - see the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).
## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Live `wg0` tunnel bring-up, peer config + QR generation, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |
| `linux/arm64` | **Published & natively tested** | Live `wg0` tunnel bring-up, peer config + QR generation, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |

## Quick Start

> **Volume ownership note:** `docker-compose.example.yml` defaults to a named Docker volume so non-root runtime permissions (`1000:1000`) are initialized automatically; if switching to a host bind mount, pre-create the directory owned by `1000:1000` (`mkdir -p ./data && chown 1000:1000 ./data`) before `docker compose up -d`.

```bash
docker run -d --name wireguard --restart unless-stopped \
  --cap-drop ALL --cap-add NET_ADMIN --cap-add SYS_MODULE \
  --device /dev/net/tun:/dev/net/tun \
  --sysctl net.ipv4.conf.all.src_valid_mark=1 --sysctl net.ipv4.ip_forward=1 \
  -p 51820:51820/udp -v "$(pwd)/config:/config" \
  -e SERVERURL="vpn.example.test" -e PEERS="laptop,phone" -e LOG_CONFS="false" \
  dgcosenza/wireguard:latest
```

## Compose Example

See [`docker-compose.example.yml`](https://github.com/dgcosenza/wireguard-docker/blob/main/docker-compose.example.yml).

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `SERVERURL` | *(empty)* | External hostname/IP for server mode. Leave unset for client mode (`/config/wg_confs/*.conf`). |
| `SERVERPORT` | `51820` | UDP listening port. |
| `PEERS` | `1` | Peer count (`3`) or comma-separated peer names (`laptop,phone`). |
| `PEERDNS` | `1.1.1.1` | DNS server pushed to peers (`auto` uses tunnel gateway `.1`). |
| `INTERNAL_SUBNET` | `172.20.13.0` | Internal `/24` VPN subnet. |
| `ALLOWEDIPS` | `0.0.0.0/0, ::/0` | Peer AllowedIPs routing policy. |
| `PERSISTENTKEEPALIVE_PEERS` | *(empty)* | `all` or comma-separated peer names to enable `PersistentKeepalive = 25`. |
| `LOG_CONFS` | `true` | Print ASCII QR codes to stdout on generation (`false` recommended in production). |
| `TZ` | `Etc/UTC` | Container timezone. |

**Ports:** `51820/udp`. **Volumes:** `/config` (keys, `wg_confs/*.conf`, `peer_*/*.{conf,png}`). **Privileges:** Requires `NET_ADMIN` (and `/dev/net/tun` for userspace fallback) to manage network interfaces and iptables/nftables NAT rules. **PID 1:** `tini`.

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["/usr/local/bin/wireguard-healthcheck"]
```

Probes `wg show <iface> public-key` for every configured WireGuard interface. Tested live on both `amd64` and `arm64`; do not disable in Compose.

## Upgrade / Migration from `linuxserver/wireguard`

1. Back up `/config` (`wg_confs/`, `server/`, `peer_*/`).
2. Switch the image to `dgcosenza/wireguard@sha256:<digest>` keeping existing `/config` mounted - existing `/config/wg_confs/wg0.conf` is preserved and brought up automatically.

## Supply-Chain Verification

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/wireguard-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/wireguard:latest

# Identical signed digests are also verifiable on Docker Hub (dgcosenza/wireguard:latest) and GitLab (registry.gitlab.com/dgcosenza/containers/wireguard:latest)

gh attestation verify oci://ghcr.io/dgcosenza/wireguard:latest --owner dgcosenza
```

## Security

- **0 fixable vulnerabilities of any severity:** Hard-gated by **Trivy** (`UNKNOWN`–`CRITICAL`, `--ignore-unfixed`, exit 1) and **Grype** on Syft SPDX SBOM (`--only-fixed --fail-on negligible`) on both `amd64` and `arm64`.
- **Strict key permissions:** All generated private/preshared keys and configs are written with `umask 077` (`0600`).
- **Patched Go modules:** `wireguard-go` is compiled with current Go LTS and updated `golang.org/x/{crypto,net,sys}` modules.
- Report issues via [`SECURITY.md`](https://github.com/dgcosenza/wireguard-docker/blob/main/SECURITY.md).

## Build Locally

```bash
docker buildx build --platform linux/amd64 --load -t dgcosenza/wireguard:local .
./tests/smoke.sh dgcosenza/wireguard:local
```

## Update Policy

[`.github/workflows/daily.yml`](https://github.com/dgcosenza/wireguard-docker/blob/main/.github/workflows/daily.yml) runs daily at **05:19 UTC** with `--no-cache`: resolves latest `WireGuard/wireguard-tools` tag, Go toolchain, and `debian:13.8-slim` digest; runs live `wg0` smoke + Dive + Trivy + Grype gates on `amd64` and `arm64`; publishes identical Cosign-signed SLSA L3 digests to Docker Hub, GHCR, and GitLab Container Registry; syncs docs & Hub overview; and manages a single `ci-failure` issue.

## Design Decisions

- **Native kernel first, `wireguard-go` fallback:** Zero performance overhead on hosts with kernel WireGuard while still working seamlessly in userspace and CI verification.
- **No compilers in runtime:** `golang` and `build-essential` remain strictly in builder stages.

## License

- **Packaging, scripts, workflows, and documentation (`packaging: MIT`):** [MIT License](https://github.com/dgcosenza/wireguard-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream `WireGuard/wireguard-tools` (`upstream: GPL-2.0-only`):** [GPL-2.0](https://github.com/WireGuard/wireguard-tools/blob/master/COPYING). `WireGuard/wireguard-go` is MIT. See [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/wireguard-docker/blob/main/THIRD-PARTY-NOTICES.md).

## Credits

Maintained by **Daniel G. Cosenza from FNX Labs**. Built from official [WireGuard](https://www.wireguard.com/) sources.

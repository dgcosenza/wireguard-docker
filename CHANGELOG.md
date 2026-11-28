# Changelog

All notable changes to this image are documented in this file.
Maintainer: **Daniel G. Cosenza from FNX Labs**.

<!-- changelog:auto -->

## [1.0.20260223] — 2026-11-28

### Automated Daily Build
- Verified components: wireguard-tools `1.0.20260223`, Go toolchain `1.27.4`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: no new upstream release since previous build; refreshed base OS and dependencies.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (13 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR): `dgcosenza/wireguard@sha256:311dbee12f54038eeb32fad310d86e572ee6a99fc6b3592f84be9eec9a8b6873` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).
---

## [1.0.20260223] — 2026-11-27

### Added
- Initial hardened multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) WireGuard image compiling `wireguard-tools` and Go-patched `wireguard-go` from source, with live `wg0` CI healthcheck verification, Cosign OIDC signing, SPDX/CycloneDX SBOMs, and SLSA Build L3 provenance.

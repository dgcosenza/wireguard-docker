# Changelog

All notable changes to this image are documented in this file.
Maintainer: **Daniel G. Cosenza from FNX Labs**.

<!-- changelog:auto -->

## [1.0.20260223] — 2026-11-27

### Added
- Initial hardened multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) WireGuard image compiling `wireguard-tools` and Go-patched `wireguard-go` from source, with live `wg0` CI healthcheck verification, Cosign OIDC signing, SPDX/CycloneDX SBOMs, and SLSA Build L3 provenance.

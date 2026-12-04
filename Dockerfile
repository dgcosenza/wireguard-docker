# syntax=docker/dockerfile:1.7

ARG GO_BASE=golang:1.27.4-trixie@sha256:0265811751813d84b20ece57dc7af6c2f9832595c5e8dc3d138f05aca9f9bf28
ARG DEBIAN_BASE=debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
ARG WG_TOOLS_VERSION=1.0.20260223
ARG WG_GO_COMMIT=b3bc704ef0ee21a36298601a9e1e5ff90377ac52
ARG GO_VERSION=1.27.4

# ---- Stage 1: build wireguard-go userspace fallback from source with patched Go modules ----
FROM ${GO_BASE} AS go-builder

ARG WG_GO_COMMIT
WORKDIR /src

# hadolint ignore=DL3062
RUN git clone --depth 1 https://github.com/WireGuard/wireguard-go.git . \
    && git fetch --depth 1 origin "${WG_GO_COMMIT}" \
    && git checkout --detach "${WG_GO_COMMIT}" \
    && go get golang.org/x/crypto@v0.59.1-0.20261202032733-168022f7de66 golang.org/x/net@v0.63.1-0.20261130221642-b0d03812f6bf golang.org/x/sys@v0.50.1-0.20261202160119-705e4ffdf943 \
    && go mod tidy \
    && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/wireguard-go .

# ---- Stage 2: build official WireGuard/wireguard-tools from source ----
FROM ${DEBIAN_BASE} AS tools-builder

ARG WG_TOOLS_VERSION
ARG DEBIAN_FRONTEND=noninteractive
WORKDIR /src

RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends build-essential ca-certificates git \
    && rm -rf /var/lib/apt/lists/* \
    && git clone --depth 1 --branch "v${WG_TOOLS_VERSION}" https://github.com/WireGuard/wireguard-tools.git . \
    && make -C src -j"$(nproc)" \
    && make -C src DESTDIR=/out PREFIX=/usr WITH_BASHCOMPLETION=no WITH_SYSTEMDUNITS=no WITH_WGQUICK=yes install \
    && strip /out/usr/bin/wg

# ---- Stage 3: hardened Debian 13 runtime ----
FROM ${DEBIAN_BASE} AS runtime-root

ARG WG_TOOLS_VERSION
ARG WG_GO_COMMIT
ARG GO_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/wireguard-docker"
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        iproute2 \
        iptables \
        iputils-ping \
        nftables \
        openresolv \
        procps \
        qrencode \
        tini \
        tzdata \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /config/wg_confs /etc/wireguard

COPY --from=tools-builder /out/usr/bin/wg /usr/bin/wg
COPY --from=tools-builder /out/usr/bin/wg-quick /usr/bin/wg-quick
COPY --from=go-builder /out/wireguard-go /usr/local/bin/wireguard-go
COPY --chmod=0755 scripts/entrypoint.sh /usr/local/bin/wireguard-entrypoint
COPY --chmod=0755 scripts/healthcheck.sh /usr/local/bin/wireguard-healthcheck

# ---- Final stage: flattened rootfs (zero base-upgrade waste in Dive) ----
FROM scratch AS runtime

ARG WG_TOOLS_VERSION
ARG WG_GO_COMMIT
ARG GO_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/wireguard-docker"

# hadolint ignore=DL3067
COPY --from=runtime-root / /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ENV TZ=Etc/UTC \
    SERVERURL="" \
    SERVERPORT="51820" \
    PEERS="1" \
    PEERDNS="1.1.1.1" \
    INTERNAL_SUBNET="172.20.13.0" \
    ALLOWEDIPS="0.0.0.0/0, ::/0" \
    PERSISTENTKEEPALIVE_PEERS="" \
    LOG_CONFS="true"

EXPOSE 51820/udp
VOLUME ["/config"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["/usr/local/bin/wireguard-healthcheck"]

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/wireguard-entrypoint"]

LABEL org.opencontainers.image.title="WireGuard VPN (Debian 13)" \
      org.opencontainers.image.description="Hardened, source-built multi-arch WireGuard VPN server/client image on Debian 13 (trixie-slim) with wireguard-go fallback, maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/wireguard" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${WG_TOOLS_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      io.github.dgcosenza.wireguard.tools_version="${WG_TOOLS_VERSION}" \
      io.github.dgcosenza.wireguard.go_commit="${WG_GO_COMMIT}"

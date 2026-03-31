ARG FRP_VERSION=v0.68.0
FROM --platform=$BUILDPLATFORM alpine:3.18 AS builder

ARG FRP_VERSION
ARG FRP_SHA256
ARG TARGETOS
ARG TARGETARCH
RUN apk add --no-cache ca-certificates curl tar
WORKDIR /tmp
RUN set -eux \
    && FRP_TAG="${FRP_VERSION#v}" \
    && TARGET_OS="${TARGETOS:-linux}" \
    && case "${TARGETARCH:-amd64}" in \
        amd64) FRP_ARCH="amd64" ;; \
        arm64) FRP_ARCH="arm64" ;; \
        arm) FRP_ARCH="arm" ;; \
        386) FRP_ARCH="386" ;; \
        *) echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && curl -fSL "https://github.com/fatedier/frp/releases/download/v${FRP_TAG}/frp_${FRP_TAG}_${TARGET_OS}_${FRP_ARCH}.tar.gz" -o frp.tar.gz \
    && if [ -n "${FRP_SHA256:-}" ]; then echo "${FRP_SHA256}  frp.tar.gz" | sha256sum -c -; fi \
    && tar -xzf frp.tar.gz --strip-components=1 -C /tmp \
    && test -x /tmp/frps \
    && test -x /tmp/frpc \
    && rm -f frp.tar.gz

FROM alpine:3.18
ARG FRP_VERSION
ARG BUILD_DATE
ARG VCS_REF
LABEL org.opencontainers.image.title="frp"
LABEL org.opencontainers.image.description="frp proxy, client and server"
LABEL org.opencontainers.image.url="https://github.com/fatedier/frp"
LABEL org.opencontainers.image.source="https://github.com/fatedier/frp"
LABEL org.opencontainers.image.licenses="Apache-2.0"
LABEL org.opencontainers.image.version="${FRP_VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.revision="${VCS_REF}"

RUN apk add --no-cache ca-certificates

# 安全用户/目录
RUN addgroup -S frp && adduser -S -G frp frp \
    && mkdir -p /etc/frp /usr/share/frp/examples \
    && chown -R frp:frp /etc/frp /usr/share/frp/examples

COPY --from=builder /tmp/frps /usr/local/bin/frps
COPY --from=builder /tmp/frpc /usr/local/bin/frpc
COPY --chown=frp:frp examples/ /usr/share/frp/examples/
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY --chmod=0755 docker-healthcheck.sh /usr/local/bin/docker-healthcheck.sh

RUN chmod +x /usr/local/bin/frps /usr/local/bin/frpc

ENV FRP_MODE=frps
ENV FRP_CONFIG_DIR=/etc/frp
ENV FRP_VERIFY_CONFIG=1

USER frp
WORKDIR /etc/frp

EXPOSE 7000 7500 6080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 CMD ["/usr/local/bin/docker-healthcheck.sh"]

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["frps"]

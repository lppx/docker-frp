#!/bin/sh
set -eu

if [ -n "${FRP_HEALTHCHECK_ADDR:-}" ]; then
    case "$FRP_HEALTHCHECK_ADDR" in
        *:*)
            HOST="${FRP_HEALTHCHECK_ADDR%:*}"
            PORT="${FRP_HEALTHCHECK_ADDR##*:}"
            TIMEOUT="${FRP_HEALTHCHECK_TIMEOUT:-2}"
            exec nc -z -w "$TIMEOUT" "$HOST" "$PORT"
            ;;
        *)
            echo "ERROR: FRP_HEALTHCHECK_ADDR must be host:port" >&2
            exit 1
            ;;
    esac
fi

pidof frps >/dev/null 2>&1 || pidof frpc >/dev/null 2>&1

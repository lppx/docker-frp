#!/bin/sh
set -eu

MODE="${FRP_MODE:-frps}"
CONFIG_DIR="${FRP_CONFIG_DIR:-/etc/frp}"

case "${1:-}" in
    frps|frpc)
        MODE="$1"
        shift
        ;;
    ""|-*)
        ;;
    *)
        exec "$@"
        ;;
esac

case "$MODE" in
    frps|frpc)
        ;;
    *)
        echo "ERROR: FRP_MODE must be frps or frpc" >&2
        exit 1
        ;;
esac

MODE_CONFIG=""
if [ "$MODE" = "frps" ]; then
    MODE_CONFIG="${FRPS_CONFIG:-}"
else
    MODE_CONFIG="${FRPC_CONFIG:-}"
fi

CONFIG="${FRP_CONFIG:-$MODE_CONFIG}"
if [ -z "$CONFIG" ]; then
    CONFIG="${CONFIG_DIR}/${MODE}.toml"
fi
if [ ! -f "$CONFIG" ] && [ -f "${CONFIG_DIR}/frp.toml" ]; then
    CONFIG="${CONFIG_DIR}/frp.toml"
fi

if [ ! -f "$CONFIG" ]; then
    echo "ERROR: config file not found: $CONFIG" >&2
    echo "INFO: mount a config to ${CONFIG_DIR}/${MODE}.toml or set FRP_CONFIG/FRPS_CONFIG/FRPC_CONFIG" >&2
    echo "INFO: example configs are available under /usr/share/frp/examples" >&2
    exit 1
fi

if [ "${FRP_VERIFY_CONFIG:-1}" != "0" ]; then
    "/usr/local/bin/${MODE}" verify -c "$CONFIG" >/dev/null
fi

exec "/usr/local/bin/${MODE}" -c "$CONFIG" "$@"

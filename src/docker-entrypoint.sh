#!/bin/sh
set -eu

if [ "$#" -ne 0 ] && [ "${1#-}" = "$1" ]; then
    exec "$@"
fi

export VARNISH_HTTP_PORT="${VARNISH_HTTP_PORT:-6081}"
if [ -z "${VARNISH_SIZE:-}" ] && [ -n "${CACHE_SIZE:-}" ]; then
    export VARNISH_SIZE="$CACHE_SIZE"
fi

if [ -n "${AUTOKILL_CRON:-}" ]; then
    echo "WARNING: AUTOKILL_CRON is ignored in non-root mode; schedule restarts externally" >&2
fi

has_varnish_config=0
if [ -d /varnish-config ] && [ -n "$(find -L /varnish-config -maxdepth 2 -type f -name '*.vcl' 2>/dev/null)" ]; then
    has_varnish_config=1
fi

has_vcl_vars=0
if env | grep -E '^VARNISH_' | grep -Ev '^(VARNISH_HTTP_PORT|VARNISH_PROXY_PORT|VARNISH_SIZE|VARNISH_STORAGE_BACKEND|VARNISH_VCL_FILE|VARNISH_WORK_DIR|VARNISH_TRANSIENT_SIZE|VARNISH_CFG_CONTENT)=' >/dev/null 2>&1; then
    has_vcl_vars=1
fi

if [ -n "${VARNISH_CFG_CONTENT:-}" ] || [ "$has_varnish_config" -eq 1 ] || [ "$has_vcl_vars" -eq 1 ]; then
    if [ -n "${VARNISH_WORK_DIR:-}" ]; then
        vcl_dir="$VARNISH_WORK_DIR"
    elif [ -w /tmp ]; then
        vcl_dir="/tmp/varnish"
    elif [ -w /var/lib/varnish ]; then
        vcl_dir="/var/lib/varnish/vcl"
    else
        echo "ERROR: no writable directory available for runtime VCL rendering (/tmp or /var/lib/varnish)" >&2
        exit 1
    fi

    mkdir -p "$vcl_dir"
    rm -rf "${vcl_dir:?}"/*

    if [ "$has_varnish_config" -eq 1 ]; then
        echo "Found /varnish-config volume templates. Rendering into $vcl_dir"
        find /varnish-config -mindepth 1 -maxdepth 1 ! -name '..*' -exec cp -rL {} "$vcl_dir/" \;
    else
        find /etc/varnish -mindepth 1 -maxdepth 1 ! -name '..*' -exec cp -rL {} "$vcl_dir/" \;
    fi
    find "$vcl_dir" -type f -name '*.vcl' -exec chmod u+w {} +

    if [ -n "${VARNISH_CFG_CONTENT:-}" ]; then
        printf "%b\n" "$VARNISH_CFG_CONTENT" > "$vcl_dir/default.vcl"
        unset VARNISH_CFG_CONTENT
    fi

    if [ "$has_vcl_vars" -eq 1 ]; then
        /update_vcl_from_env.sh "$vcl_dir"
    fi

    export VARNISH_VCL_FILE="${VARNISH_VCL_FILE:-$vcl_dir/default.vcl}"
fi

exec /usr/local/bin/docker-varnish-entrypoint "$@"

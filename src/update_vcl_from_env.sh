#!/bin/bash
set -euo pipefail

vcl_dir="${1:-/etc/varnish}"

while IFS='=' read -r var_name _; do
    case "$var_name" in
        VARNISH_HTTP_PORT|VARNISH_PROXY_PORT|VARNISH_SIZE|VARNISH_STORAGE_BACKEND|VARNISH_VCL_FILE|VARNISH_WORK_DIR|VARNISH_TRANSIENT_SIZE|VARNISH_CFG_CONTENT)
            continue
            ;;
        VARNISH_*)
            val="${!var_name}"
            escaped="$(printf '%s' "$val" | sed -e 's/[\\&|]/\\&/g')"
            find "$vcl_dir" -type f -name "*.vcl" -exec sed -i "s|<${var_name}>|${escaped}|g" {} +
            ;;
    esac
done < <(env)

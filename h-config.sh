#!/usr/bin/env bash
mds_config() {
    local tpl="$CUSTOM_TEMPLATE" pool="${CUSTOM_URL#stratum+tcp://}" worker="${WORKER_NAME:-rig}" tmp
    pool=${pool%/}
    if [[ $tpl == *.* ]]; then worker=${tpl#*.}; fi
    [[ ${tpl%%.*} =~ ^[a-fA-F0-9]{72}$ && $worker =~ ^[A-Za-z0-9_.-]+$ ]] || { echo "Invalid MSS address or worker" >&2; return 1; }
    [[ $pool =~ ^[a-zA-Z0-9.-]+:([0-9]{1,5})$ ]] && (( 10#${BASH_REMATCH[1]} > 0 && 10#${BASH_REMATCH[1]} <= 65535 )) || { echo "Invalid pool" >&2; return 1; }
    local -a args=(miner --pool-url "$pool" --payout-address "${tpl%%.*}" --worker "$worker" --backend gpu --dashboard 127.0.0.1:8546)
    case "$CUSTOM_PASS" in
        mwpq1*) args+=(--midwimble-pq-address "$CUSTOM_PASS");;
        mw1*) args+=(--midwimble-address "$CUSTOM_PASS");;
        ""|x) ;;
        *) echo "Unexpected Midwimble address format" >&2; return 1;;
    esac
    if [[ -n $CUSTOM_USER_CONFIG ]]; then
        [[ $CUSTOM_USER_CONFIG =~ ^[0-9]+(,[0-9]+)*$ ]] || { echo "Expected CUDA IDs, e.g. 0,1" >&2; return 1; }
        args+=(--cuda-devices "$CUSTOM_USER_CONFIG")
    fi
    tmp=$(mktemp "$CUSTOM_CONFIG_FILENAME.XXXXXX") || return 1
    printf '%s\0' "${args[@]}" > "$tmp" && mv -f "$tmp" "$CUSTOM_CONFIG_FILENAME"
}
mds_config

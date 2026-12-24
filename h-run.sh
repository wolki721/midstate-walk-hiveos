#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")"
source ./h-manifest.conf
[[ -s $CUSTOM_CONFIG_FILENAME ]] || { echo "Reapply Flight Sheet"; exit 1; }
mapfile -d '' -t args < "$CUSTOM_CONFIG_FILENAME"
[[ ${args[0]} == miner ]] || exit 1
if [[ ! -x ./midstate ]]; then
    tmp=$(mktemp -d ./install.XXXXXXXX)
    trap 'rm -f "$tmp/linux.tgz" "$tmp/midstate"; rmdir "$tmp"' EXIT
    curl -fsSL --retry 2 --max-time 120 "https://github.com/ciphernom/midstate/releases/download/v$CUSTOM_VERSION/midstate-linux-amd64.tar.gz" -o "$tmp/linux.tgz"
    echo "a71509f02104bb9806981419a0ddac0682c03217bbf39c7508522f9adff472b2  $tmp/linux.tgz" | sha256sum -c -
    tar -xzf "$tmp/linux.tgz" -C "$tmp" --strip-components=1 midstate-linux-amd64/midstate
    chmod 755 "$tmp/midstate"
    mv "$tmp/midstate" ./midstate
    rm -f "$tmp/linux.tgz"
    rmdir "$tmp"
    trap - EXIT
fi
mkdir -p "$(dirname "$CUSTOM_LOG_BASENAME")"
export CUDA_DEVICE_ORDER=PCI_BUS_ID
exec ./midstate "${args[@]}" > >(tee "$CUSTOM_LOG_BASENAME.log") 2>&1

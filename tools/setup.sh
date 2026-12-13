#!/usr/bin/env bash
# Linux x86_64. Keep downloaded tools and libraries outside the Git history.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .ciq
base=https://developer.garmin.com/downloads/connect-iq

download() {
    curl -fsSL --retry 2 "$1" -o "$2"
    echo "$3  $2" | sha256sum -c -
}

if [[ ${1:-} == manager ]]; then
    if [[ ! -x .ciq/manager/bin/sdkmanager ]]; then
        curl -fsSL --retry 2 "$base/sdk-manager/connectiq-sdk-manager-linux.zip" -o .ciq/manager.zip
        unzip -qo .ciq/manager.zip -d .ciq/manager
    fi
    binary=.ciq/manager/bin/sdkmanager
else
    if [[ ! -x .ciq/sdk/bin/monkeyc ]]; then
        download "$base/sdks/connectiq-sdk-lin-9.3.1-2026-12-07-7ab200325.zip" .ciq/sdk.zip \
            3547bb543c276a1bdf9a5c28638ebec83cb473cd92174994c2e08297882488f4
        unzip -qo .ciq/sdk.zip -d .ciq/sdk
    fi
    .ciq/sdk/bin/monkeyc --version
    binary=.ciq/sdk/bin/simulator
fi

# Fedora ships the .62 ABI. Extract the .8 library locally for Garmin's GUI.
if ldd "$binary" 2>/dev/null | grep -F 'libjpeg.so.8 => not found' >/dev/null; then
    download https://archive.ubuntu.com/ubuntu/pool/main/libj/libjpeg-turbo/libjpeg-turbo8_2.1.5-4ubuntu4_amd64.deb \
        .ciq/libjpeg.deb 07672ce1f4d187e005ea0cc35d03e515ba056f3d3e7a9a25d3ef386e184da8c5
    ar p .ciq/libjpeg.deb data.tar.zst | tar --zstd -xf - -C .ciq ./usr/lib/x86_64-linux-gnu
fi

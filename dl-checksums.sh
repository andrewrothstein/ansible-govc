#!/usr/bin/env sh
set -e
MIRROR=https://github.com/vmware/govmomi/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

fetch() {
    curl -fsSL --proto '=https' --tlsv1.2 -o "$2" "$1"
}

dl() {
    local ver="$1"
    local lchecksums="$2"
    local os="$3"
    local arch="$4"
    local archive_type="${5:-tar.gz}"
    local platform="${os}_${arch}"
    local file="govc_${platform}.${archive_type}"
    local url="$MIRROR/$ver/$file"
    local hash
    hash=$(awk -v f="$file" '$2 == f || $2 == "*" f { print $1 }' "$lchecksums")
    if ! printf '%s\n' "$hash" | grep -Eqx '[0-9a-f]{64}'; then
        echo "ERROR: no valid sha256 for $file in checksums of $ver (got '$hash')" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$hash"
}

dl_ver() {
    local ver="$1"
    local url="$MIRROR/$ver/checksums.txt"
    local lchecksums="$DIR/govc_${ver}_checksums.txt"
    fetch "$url" "$lchecksums"

    printf "  # %s\n" "$url"
    printf "  %s:\n" "$ver"

    dl "$ver" "$lchecksums" Darwin x86_64
    dl "$ver" "$lchecksums" Darwin arm64
    dl "$ver" "$lchecksums" Freebsd arm64
    dl "$ver" "$lchecksums" Freebsd arm
    dl "$ver" "$lchecksums" Freebsd x86_64
    dl "$ver" "$lchecksums" Linux arm64
    dl "$ver" "$lchecksums" Linux arm
    dl "$ver" "$lchecksums" Linux mips64le
    dl "$ver" "$lchecksums" Linux x86_64
    dl "$ver" "$lchecksums" Windows arm64 zip
    dl "$ver" "$lchecksums" Windows x86_64 zip
}

for v in "${@:-v0.56.2}"; do
    dl_ver "$v"
done

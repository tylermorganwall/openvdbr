#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output="$1"; shift
vendor="$repo/src/vendor/blosc"
lz="$vendor/internal-complibs/lz4-1.9.4"
zs="$vendor/internal-complibs/zstd-1.5.6"
src="$vendor/blosc"
"${CC:-gcc}" -O2 -g -pthread -I"$repo/src" -I"$repo/inst/include" -I"$src" -I"$lz" -I"$zs" -I"$zs/common" \
  -DHAVE_LZ4 -DHAVE_ZLIB -DHAVE_ZSTD -DZSTD_DISABLE_ASM "$@" "$repo/dev/test-blosc-roundtrip.c" \
  "$src"/{blosc,blosclz,fastcopy,shuffle-generic,bitshuffle-generic,shuffle}.c \
  "$lz"/*.c "$zs"/{common,compress,decompress,dictBuilder}/*.c -lz -o "$output"

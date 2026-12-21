#!/bin/bash
# Builds Rattle's compiler from source, as third_party/rattle/rattle/build/rattle.
# Run it in the dev container. It takes four to six hours on 12 cores and needs 32 GiB of memory.
set -euo pipefail

cd "$(dirname "$0")/../third_party/rattle/rattle"

if [ -x build/rattle ]; then
  echo "The compiler is already built: $PWD/build/rattle"
  exit 0
fi

[ "$(uname -m)" = x86_64 ] || { echo "Rattle needs x86-64 Linux. Open this repo in the dev container." >&2; exit 1; }
grep -qw avx2 /proc/cpuinfo || { echo "Rattle needs a processor with AVX2." >&2; exit 1; }
memory_gib=$(awk '/^MemTotal:/ { print int($2 / 1024 / 1024) }' /proc/meminfo)
if [ "$memory_gib" -lt 31 ]; then
  echo "Warning: this machine has ${memory_gib} GiB of memory, and the bootstrap needs 32 GiB." >&2
fi

(cd ../antt && rustup target add x86_64-unknown-linux-musl)
./bootstrap.sh

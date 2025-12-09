#!/bin/bash

set -e

echo "Starting cross-compilation for all architectures..."

# Build for x86_64
echo "Building for x86_64..."
docker run --rm -v $(pwd):/nymyaOS -v $(pwd)/linux-kernel-src:/kernel-src --user root nymyaos-x86_64 /bin/bash -c "cd /nymyaOS/nymya-core && ./compile_x86_64.sh"

# Build for arm64
echo "Building for arm64..."
docker run --rm -v $(pwd):/nymyaOS -v $(pwd)/linux-kernel-src:/kernel-src --user root nymyaos-arm64 /bin/bash -c "cd /nymyaOS/nymya-core && ./compile_arm64_generic.sh"

# Build for riscv64
echo "Building for riscv64..."
docker run --rm -v $(pwd):/nymyaOS -v $(pwd)/linux-kernel-src:/kernel-src --user root nymyaos-riscv64 /bin/bash -c "cd /nymyaOS/nymya-core && ./compile_riscv64.sh"

echo "Cross-compilation completed for all architectures!"
echo "The .deb packages should be in the nymya-core directory."
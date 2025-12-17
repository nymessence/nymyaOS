#!/bin/bash
set -euo pipefail

# This script compiles the nymya-core for RISC-V 64-bit
echo "🚀 Starting build for riscv64..."

# Create necessary directories
mkdir -p kernel_build_riscv64

# Build the userland library
echo "🔨 Building userland library..."
make -C /nymyaOS/nymya-core userland PKG_ARCH=riscv64

# Build the kernel module
echo "🔨 Building kernel module..."
cd /nymyaOS/nymya-core
make kernel PKG_ARCH=riscv64

# Ensure kernel source is properly configured and build the kernel module
if [ -d "/kernel-src" ]; then
    # Clean kernel source to ensure it's not contaminated by other architectures
    cd /kernel-src
    # Since the kernel build system remembers the previous ARCH used to configure,
    # we need to clean with the same ARCH first, then clean again
    # Try cleaning with x86_64 ARCH first (the expected previous one) then with the target ARCH
    make ARCH=x86_64 mrproper 2>/dev/null || true  # Clean any potential x86_64 artifacts
    # Remove any remaining configuration files
    rm -f .config .config.old
    make ARCH=riscv64 mrproper  # Clean properly for RISC-V

    # Use out-of-tree build to avoid conflicts with other architectures
    cd /nymyaOS/nymya-core/kernel_build_riscv64
    # Configure the kernel in the build directory, not in the source
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_riscv64 ARCH=riscv64 defconfig
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_riscv64 ARCH=riscv64 olddefconfig
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_riscv64 ARCH=riscv64 modules_prepare

    # Build the kernel module with the kernel build system using out-of-tree build
    make -C /kernel-src M=/nymyaOS/nymya-core/kernel_syscalls/riscv64 O=/nymyaOS/nymya-core/kernel_build_riscv64 ARCH=riscv64 CROSS_COMPILE=riscv64-linux-gnu- modules
fi

# Create .deb package
echo "📦 Creating .deb package for riscv64..."
make -C /nymyaOS/nymya-core deb-userland VERSION=0.1.0 PKG_ARCH=riscv64 DESCRIPTION="NymyaOS Core SDK" MAINTAINER="NymyaOS Team"

echo "✅ Build completed for riscv64."
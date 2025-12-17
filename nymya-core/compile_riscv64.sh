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
    cd /kernel-src
    # Clean any previous configuration thoroughly
    make ARCH=riscv64 distclean 2>/dev/null || make mrproper
    # Configure for riscv64 specifically
    make ARCH=riscv64 defconfig
    make ARCH=riscv64 olddefconfig
    make ARCH=riscv64 modules_prepare

    # Build the kernel module with the kernel build system
    cd kernel_build_riscv64
    make -C /kernel-src M=/nymyaOS/nymya-core/kernel_syscalls/riscv64 ARCH=riscv64 CROSS_COMPILE=riscv64-linux-gnu- modules
fi

# Create .deb package
echo "📦 Creating .deb package for riscv64..."
make -C /nymyaOS/nymya-core deb-userland VERSION=0.1.0 PKG_ARCH=riscv64 DESCRIPTION="NymyaOS Core SDK" MAINTAINER="NymyaOS Team"

echo "✅ Build completed for riscv64."
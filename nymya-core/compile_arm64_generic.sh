#!/bin/bash
set -euo pipefail

# This script compiles the nymya-core for ARM64
echo "🚀 Starting build for arm64..."

# Create necessary directories
mkdir -p kernel_build_arm64

# Build the userland library
echo "🔨 Building userland library..."
make -C /nymyaOS/nymya-core userland PKG_ARCH=arm64

# Build the kernel module
echo "🔨 Building kernel module..."
cd /nymyaOS/nymya-core
make kernel PKG_ARCH=arm64

# Ensure kernel source is properly configured and build the kernel module
if [ -d "/kernel-src" ]; then
    cd /kernel-src
    # Clean any previous configuration thoroughly
    make ARCH=arm64 distclean 2>/dev/null || make mrproper
    # Configure for arm64 specifically
    make ARCH=arm64 defconfig
    make ARCH=arm64 olddefconfig
    make ARCH=arm64 modules_prepare

    # Build the kernel module with the kernel build system
    cd kernel_build_arm64
    make -C /kernel-src M=/nymyaOS/nymya-core/kernel_syscalls/arm64 ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules
fi

# Create .deb package
echo "📦 Creating .deb package for arm64..."
make -C /nymyaOS/nymya-core deb-userland VERSION=0.1.0 PKG_ARCH=arm64 DESCRIPTION="NymyaOS Core SDK" MAINTAINER="NymyaOS Team"

echo "✅ Build completed for arm64."
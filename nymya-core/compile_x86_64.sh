#!/bin/bash
set -euo pipefail

# This script compiles the nymya-core for x86_64
echo "🚀 Starting build for x86_64..."

# Create necessary directories
mkdir -p kernel_build_x86_64

# Build the userland library
echo "🔨 Building userland library..."
make -C /nymyaOS/nymya-core userland PKG_ARCH=amd64

# Build the kernel module
echo "🔨 Building kernel module..."
cd /nymyaOS/nymya-core
make kernel PKG_ARCH=amd64

# Ensure kernel source is properly configured and build the kernel module
if [ -d "/kernel-src" ]; then
    # Clean kernel source to ensure it's not contaminated by other architectures
    cd /kernel-src
    # For the first run, clean with any potential previous ARCH settings to be safe
    make ARCH=arm64 mrproper 2>/dev/null || true  # Clean any potential arm64 artifacts
    make ARCH=riscv64 mrproper 2>/dev/null || true  # Clean any potential riscv64 artifacts
    # Remove any remaining configuration files
    rm -f .config .config.old
    make ARCH=x86_64 mrproper  # Clean properly for x86_64

    # Use out-of-tree build to avoid conflicts with other architectures
    cd /nymyaOS/nymya-core/kernel_build_x86_64
    # Configure the kernel in the build directory, not in the source
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_x86_64 ARCH=x86_64 x86_64_defconfig
    sed -i 's/CONFIG_RETPOLINE=y/# CONFIG_RETPOLINE is not set/' .config
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_x86_64 ARCH=x86_64 olddefconfig
    make -C /kernel-src O=/nymyaOS/nymya-core/kernel_build_x86_64 ARCH=x86_64 modules_prepare

    # Build the kernel module with the kernel build system using out-of-tree build
    make -C /kernel-src M=/nymyaOS/nymya-core/kernel_syscalls/amd64 O=/nymyaOS/nymya-core/kernel_build_x86_64 ARCH=x86_64 CROSS_COMPILE=x86_64-linux-gnu- modules
fi

# Create .deb package
echo "📦 Creating .deb package for x86_64..."
make -C /nymyaOS/nymya-core deb-userland VERSION=0.1.0 PKG_ARCH=amd64 DESCRIPTION="NymyaOS Core SDK" MAINTAINER="NymyaOS Team"

echo "✅ Build completed for x86_64."
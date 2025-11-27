#!/bin/bash
set -e

echo "=========================================="
echo "  librealsense ARM64 Cross-Compiler"
echo "=========================================="
echo ""

# Build the Docker image
echo "Step 1: Building Docker image (this may take 10-20 minutes)..."
docker build --platform linux/arm64 -t librealsense-arm64-builder .

# Create output directory
echo ""
echo "Step 2: Extracting built files..."
rm -rf ./realsense-arm64
mkdir -p ./realsense-arm64

# Create a temporary container and copy files out
docker create --name rs-temp librealsense-arm64-builder
docker cp rs-temp:/output/. ./realsense-arm64/
docker rm rs-temp

echo ""
echo "=========================================="
echo "  Build Complete!"
echo "=========================================="
echo ""
echo "Output directory: ./realsense-arm64/"
echo ""
echo "Contents:"
ls -la ./realsense-arm64/
echo ""
echo "To install on your Raspberry Pi:"
echo "  1. Copy the 'realsense-arm64' folder to your Pi"
echo "  2. cd realsense-arm64"
echo "  3. ./install.sh"
echo ""

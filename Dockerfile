FROM arm64v8/ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install all build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libssl-dev \
    libusb-1.0-0-dev \
    libudev-dev \
    pkg-config \
    libgtk-3-dev \
    libglfw3-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    python3-dev \
    python3-setuptools \
    python3-pip \
    patchelf \
    && rm -rf /var/lib/apt/lists/*

# Clone librealsense
RUN git clone --depth 1 https://github.com/IntelRealSense/librealsense.git /librealsense

WORKDIR /librealsense/build

# Configure with all options - builds both SDK and Python bindings
RUN cmake ../ \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_PYTHON_BINDINGS=bool:true \
    -DPYTHON_EXECUTABLE=/usr/bin/python3 \
    -DFORCE_RSUSB_BACKEND=true \
    -DBUILD_EXAMPLES=true \
    -DBUILD_GRAPHICAL_EXAMPLES=true \
    -DCMAKE_INSTALL_PREFIX=/opt/realsense

# Build (this will take a while)
RUN make -j$(nproc)

# Install to /opt/realsense
RUN make install

# Create a clean output directory structure
RUN mkdir -p /output/lib \
    && mkdir -p /output/bin \
    && mkdir -p /output/python \
    && mkdir -p /output/include \
    && mkdir -p /output/udev

# Copy libraries
RUN cp -P /opt/realsense/lib/*.so* /output/lib/

# Copy binaries (realsense-viewer, rs-enumerate-devices, etc.)
RUN cp /opt/realsense/bin/* /output/bin/ 2>/dev/null || true

# Copy Python bindings
RUN cp -r /librealsense/build/wrappers/python/pyrealsense2 /output/python/ 2>/dev/null || true
RUN find /librealsense/build -name "pyrealsense2*.so" -exec cp {} /output/python/ \; 2>/dev/null || true
RUN find /librealsense/build -name "pybackend2*.so" -exec cp {} /output/python/ \; 2>/dev/null || true

# Copy headers (in case you need them for development)
RUN cp -r /opt/realsense/include/* /output/include/

# Copy udev rules
RUN cp /librealsense/config/99-realsense-libusb.rules /output/udev/

# Create an install script for the Pi
RUN cat > /output/install.sh << 'EOF'
#!/bin/bash
set -e

echo "Installing librealsense and pyrealsense2..."

# Copy libraries
sudo cp -P lib/*.so* /usr/local/lib/
sudo ldconfig

# Copy binaries
sudo cp bin/* /usr/local/bin/

# Copy headers
sudo cp -r include/* /usr/local/include/

# Install udev rules
sudo cp udev/99-realsense-libusb.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger

# Install Python bindings
PYTHON_SITE=$(python3 -c "import site; print(site.getsitepackages()[0])")
sudo cp -r python/* "$PYTHON_SITE/"

echo ""
echo "Installation complete!"
echo ""
echo "Test with:"
echo "  realsense-viewer"
echo "  python3 -c 'import pyrealsense2 as rs; print(rs)'"
EOF
RUN chmod +x /output/install.sh

# Create a simple test script
RUN cat > /output/test_realsense.py << 'EOF'
#!/usr/bin/env python3
import pyrealsense2 as rs

print(f"pyrealsense2 version: {rs.__version__}")

# Try to find connected devices
ctx = rs.context()
devices = ctx.query_devices()
print(f"Found {len(devices)} device(s)")

for dev in devices:
    print(f"  - {dev.get_info(rs.camera_info.name)}")
    print(f"    Serial: {dev.get_info(rs.camera_info.serial_number)}")
    print(f"    Firmware: {dev.get_info(rs.camera_info.firmware_version)}")
EOF
RUN chmod +x /output/test_realsense.py

CMD ["echo", "Build complete! Copy /output to your Pi."]

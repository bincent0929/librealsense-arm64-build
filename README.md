Compilation For Raspberry Pi 5. Assisted By [Claude](https://claude.ai/share/f7469059-6bd0-42c1-8914-0d1a63da76d6)

!!!!!Verified to work as of Nov. 27 2025 on my Pi 5!!!!!

# librealsense ARM64 Cross-Compiler

Build librealsense and pyrealsense2 for Raspberry Pi on your ARM Mac.

## Prerequisites

- Docker Desktop for Mac
- ARM-based Mac (M1/M2/M3/M4)

## Build

```bash
chmod +x build.sh
./build.sh
```

This will:
1. Build librealsense inside an ARM64 Ubuntu container (native speed, no emulation!)
2. Extract all compiled files to `./realsense-arm64/`

Build time: ~10-20 minutes depending on your Mac.

## Install on Raspberry Pi

1. Copy the `realsense-arm64` folder to your Pi:
   ```bash
   scp -r realsense-arm64 pi@<your-pi-ip>:~/
   ```

2. SSH into your Pi and run the install script:
   ```bash
   ssh pi@<your-pi-ip>
   cd realsense-arm64
   ./install.sh
   ```

3. Test the installation:
   ```bash
   # Test CLI tools
   rs-enumerate-devices

   # Test Python
   python3 test_realsense.py

   # Test viewer (if you have a display)
   realsense-viewer
   ```

## What's Included

- `lib/` - Shared libraries (librealsense2.so, etc.)
- `bin/` - Executables (realsense-viewer, rs-enumerate-devices, etc.)
- `python/` - Python bindings (pyrealsense2)
- `include/` - Header files for C++ development
- `udev/` - udev rules for USB device permissions
- `install.sh` - Installation script
- `test_realsense.py` - Python test script

## Troubleshooting

### "Permission denied" when accessing camera
Make sure udev rules are installed and you've rebooted (or run `sudo udevadm control --reload-rules && sudo udevadm trigger`).

### Python can't find pyrealsense2
Check that the Python site-packages path is correct. You can manually add it:
```bash
export PYTHONPATH=$PYTHONPATH:/usr/local/lib/python3.12/dist-packages
```

### realsense-viewer won't start
Make sure you have a display connected or are using X11 forwarding. The graphical viewer requires OpenGL support.

Some packages also need to be installed. I need to add them to the `install.sh` script.

Seems like downloading whatever is required here for building it resolves the problem:
https://github.com/realsenseai/librealsense/blob/master/doc/installation.md

I'll have to look into it.
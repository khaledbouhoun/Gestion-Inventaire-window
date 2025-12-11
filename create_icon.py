#!/usr/bin/env python3
import struct
import os

# Create a minimal valid icon
data = bytearray()

# ICO file header (6 bytes)
data.extend(struct.pack('<H', 0))      # Reserved (0)
data.extend(struct.pack('<H', 1))      # Type (1 = ICO)
data.extend(struct.pack('<H', 1))      # Number of images (1)

# Icon directory entry (16 bytes)
data.extend(struct.pack('<B', 32))     # Width
data.extend(struct.pack('<B', 32))     # Height
data.extend(struct.pack('<B', 0))      # Number of colors
data.extend(struct.pack('<B', 0))      # Reserved
data.extend(struct.pack('<H', 1))      # Planes
data.extend(struct.pack('<H', 32))     # Bits per pixel
data.extend(struct.pack('<I', 4168))   # Size of image data
data.extend(struct.pack('<I', 22))     # Offset to image data

# BMP info header (40 bytes)
data.extend(struct.pack('<I', 40))     # Header size
data.extend(struct.pack('<I', 32))     # Width
data.extend(struct.pack('<I', 64))     # Height (doubled)
data.extend(struct.pack('<H', 1))      # Planes
data.extend(struct.pack('<H', 32))     # Bits per pixel
data.extend(struct.pack('<I', 0))      # Compression (none)
data.extend(struct.pack('<I', 0))      # Image size
data.extend(struct.pack('<i', 0))      # X pixels per meter
data.extend(struct.pack('<i', 0))      # Y pixels per meter
data.extend(struct.pack('<I', 0))      # Colors used
data.extend(struct.pack('<I', 0))      # Important colors

# Pixel data (32x32 = 1024 pixels, 4 bytes per pixel = 4096 bytes)
# Blue pixels: BGRA format
for i in range(1024):
    data.extend(b'\x00\x88\xFF\xFF')  # Blue with full alpha

# AND mask (32x4 bytes = 128 bytes)
data.extend(b'\x00' * 128)

icon_path = os.path.join(os.path.dirname(__file__), 'windows', 'runner', 'resources', 'app_icon.ico')
with open(icon_path, 'wb') as f:
    f.write(data)

print(f'Icon file created: {len(data)} bytes')

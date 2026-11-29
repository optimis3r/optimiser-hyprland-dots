#!/usr/bin/python
"""Write a standards-compatible Xcursor from the Vesper plus artwork."""

from pathlib import Path
import struct
import subprocess
import sys


def main(source, destination):
    sizes = (16, 24, 32, 48, 64)
    image_type = 0xfffd0002
    header = struct.pack("<4sIII", b"Xcur", 16, 0x10000, len(sizes))
    table = bytearray()
    chunks = bytearray()
    for size in sizes:
        pixels = subprocess.check_output([
            "magick", "-background", "none", "-density", "384", str(source),
            "-resize", f"{size}x{size}!", "-depth", "8", "rgba:-",
        ])
        table.extend(struct.pack("<III", image_type, size, 16 + 12 * len(sizes) + len(chunks)))
        chunks.extend(struct.pack("<9I", 36, image_type, size, 1, size, size, size // 2, size // 2, 0))
        for red, green, blue, alpha in struct.iter_unpack("4B", pixels):
            chunks.extend(bytes(((blue * alpha + 127) // 255, (green * alpha + 127) // 255,
                                 (red * alpha + 127) // 255, alpha)))
    Path(destination).write_bytes(header + table + chunks)


if __name__ == "__main__":
    main(*sys.argv[1:])

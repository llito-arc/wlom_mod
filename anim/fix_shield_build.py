import struct
import zipfile
import shutil
from pathlib import Path

ZIP_PATH = Path("anim/swap_wlom_shield.zip")

def patch_build_bin(data: bytes) -> bytes:
    buf = bytearray(data)
    pos = 0

    magic = buf[pos:pos + 4]
    assert magic == b"BILD", f"Formato no reconocido: {magic}"
    pos += 4

    version, num_symbols, total_frames = struct.unpack_from("<III", buf, pos)
    pos += 12

    name_len = struct.unpack_from("<I", buf, pos)[0]
    pos += 4 + name_len

    num_atlases = struct.unpack_from("<I", buf, pos)[0]
    pos += 4
    for _ in range(num_atlases):
        atlas_len = struct.unpack_from("<I", buf, pos)[0]
        pos += 4 + atlas_len

    for _ in range(num_symbols):
        sym_hash, sym_frames = struct.unpack_from("<II", buf, pos)
        pos += 8
        for _ in range(sym_frames):
            framenum, duration = struct.unpack_from("<II", buf, pos)
            struct.pack_into("<I", buf, pos + 4, 1)
            print(f"Frame {framenum}: duration {duration} -> 1")
            pos += 32

    return bytes(buf)

backup = ZIP_PATH.with_suffix(".zip.bak")
shutil.copy2(ZIP_PATH, backup)

with zipfile.ZipFile(backup, "r") as zin, zipfile.ZipFile(ZIP_PATH, "w", zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        content = zin.read(item.filename)
        if item.filename == "build.bin":
            content = patch_build_bin(content)
        zout.writestr(item, content)

print("Parcheado correctamente:", ZIP_PATH)
import os
import sys
from PIL import Image  # pyright: ignore[reportMissingImports]

def alpha_bleed(path, passes=12, alpha_threshold=220):
    img = Image.open(path).convert("RGBA")
    orig_alpha = img.getchannel("A")

    # Solo usamos píxeles realmente opacos como fuente de color (descarta el borde blanquecino de CSP)
    solid_mask = orig_alpha.point(lambda a: 255 if a >= alpha_threshold else 0)
    cur = img.copy()
    cur.putalpha(solid_mask)

    offsets = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1), (-1, 1), (1, 1)]
    for _ in range(passes):
        dilated = Image.new("RGBA", cur.size, (0, 0, 0, 0))
        for dx, dy in offsets:
            dilated.paste(cur, (dx, dy), cur)
        dilated.paste(cur, (0, 0), cur)
        cur = dilated

    # Recupera la transparencia original intacta, pero ahora con el color sólido en todo el contorno
    cur.putalpha(orig_alpha)
    cur.save(path, "PNG")

folder = sys.argv[1] if len(sys.argv) > 1 else "."
print(f"Procesando carpeta: {folder}", flush=True)
count = 0
for root, _, files in os.walk(folder):
    for f in files:
        if f.lower().endswith(".png"):
            full_path = os.path.join(root, f)
            alpha_bleed(full_path)
            count += 1

print(f"Listo: {count} PNGs procesados.", flush=True)
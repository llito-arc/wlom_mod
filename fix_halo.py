import os
import sys
from pathlib import Path
from PIL import Image  # pyright: ignore[reportMissingImports]

IGNORE_DIRS = {
    ".git", ".svn", ".hg", ".vscode", "__pycache__",
    "node_modules", "venv", ".venv", "dist", "build",
}


def alpha_bleed(path: Path, passes: int = 12, alpha_threshold: int = 220) -> str:
    with Image.open(path) as raw:
        img = raw.convert("RGBA")

    orig_alpha = img.getchannel("A")
    min_a, max_a = orig_alpha.getextrema()

    # Si es totalmente opaco o totalmente transparente, no hace falta tocarlo
    if min_a == 255 or max_a == 0:
        return "skip_opaque"

    # Solo usamos píxeles realmente opacos como fuente de color (descarta el borde blanquecino de CSP)
    solid_mask = orig_alpha.point(lambda a: 255 if a >= alpha_threshold else 0)

    # Protección para sprites de brillo/humo sin píxeles sólidos (evita dejarlos negros)
    if solid_mask.getbbox() is None:
        return "skip_translucent"

    cur = img.copy()
    cur.putalpha(solid_mask)

    offsets = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1), (-1, 1), (1, 1)]
    for _ in range(passes):
        dilated = Image.new("RGBA", cur.size, (0, 0, 0, 0))
        for dx, dy in offsets:
            dilated.paste(cur, (dx, dy), cur)
        dilated.paste(cur, (0, 0), cur)
        cur = dilated

    cur.putalpha(orig_alpha)
    cur.save(path, "PNG")
    return "ok"


def clean_path(raw: str) -> Path:
    # Limpia comillas y barras sueltas al arrastrar carpetas en Windows/PowerShell
    cleaned = raw.strip().strip('"').strip("'")
    return Path(cleaned).expanduser().resolve()


def collect_pngs(target: Path) -> list[Path]:
    if target.is_file():
        return [target] if target.suffix.lower() == ".png" else []

    pngs = []
    for root, dirs, files in os.walk(target):
        dirs[:] = [d for d in dirs if d not in IGNORE_DIRS and not d.startswith(".")]
        for f in files:
            if f.lower().endswith(".png"):
                pngs.append(Path(root) / f)
    return pngs


def find_png_folders(base_dir: Path) -> list[tuple[Path, int]]:
    """Devuelve subcarpetas (y la raíz) que contengan PNGs, con el total recursivo."""
    folder_counts: dict[Path, int] = {}

    for root, dirs, files in os.walk(base_dir):
        dirs[:] = [d for d in dirs if d not in IGNORE_DIRS and not d.startswith(".")]
        png_count = sum(1 for f in files if f.lower().endswith(".png"))
        if png_count > 0:
            cur = Path(root)
            folder_counts[cur] = folder_counts.get(cur, 0) + png_count

    # Ordena de forma legible por ruta relativa
    result = sorted(folder_counts.items(), key=lambda x: str(x[0]).lower())
    return result


def interactive_select(base_dir: Path) -> list[Path]:
    print(f"\nBuscando PNGs desde: {base_dir}\n")
    folders = find_png_folders(base_dir)

    if not folders:
        print("No se encontró ningún PNG en esta carpeta ni en sus subcarpetas.")
        custom = input("Arrastra o pega una carpeta/PNG aquí (o Enter para salir): ").strip()
        if not custom:
            return []
        p = clean_path(custom)
        if not p.exists():
            print(f"[ERROR] La ruta no existe: {p}")
            return []
        return [p]

    total_all = sum(c for _, c in folders)
    print(f"  [0] TODAS las carpetas ({total_all} PNGs en total)")
    for idx, (folder, count) in enumerate(folders, start=1):
        rel = folder.relative_to(base_dir)
        label = "." if str(rel) == "." else str(rel)
        print(f"  [{idx}] {label}  ({count} PNGs)")

    print("\nElige un número, varios separados por coma (ej: 1,3), o pega una ruta:")
    choice = input("> ").strip()
    if not choice:
        return []

    if choice == "0":
        return [base_dir]

    # ¿Ha pegado una ruta directamente?
    maybe_path = clean_path(choice)
    if maybe_path.exists():
        return [maybe_path]

    selected = []
    for part in choice.split(","):
        part = part.strip()
        if part.isdigit():
            i = int(part)
            if 1 <= i <= len(folders):
                selected.append(folders[i - 1][0])
            else:
                print(f"[AVISO] Número fuera de rango: {i}")
        else:
            print(f"[AVISO] Opción no reconocida: {part}")

    return selected


def process_targets(targets: list[Path]) -> None:
    pngs: list[Path] = []
    seen = set()

    for t in targets:
        if not t.exists():
            print(f"[ERROR] No existe: {t}")
            continue
        for p in collect_pngs(t):
            if p not in seen:
                seen.add(p)
                pngs.append(p)

    if not pngs:
        print("\nNo se encontraron PNGs para procesar.")
        return

    ok = skip_opaque = skip_translucent = errors = 0
    print(f"\nProcesando {len(pngs)} PNG(s)...", flush=True)

    for p in pngs:
        try:
            status = alpha_bleed(p)
            if status == "ok":
                ok += 1
            elif status == "skip_opaque":
                skip_opaque += 1
            elif status == "skip_translucent":
                skip_translucent += 1
        except Exception as e:
            errors += 1
            print(f"  [ERROR] {p.name}: {e}", flush=True)

    print(
        f"\nListo: {ok} arreglados | {skip_opaque} opacos omitidos | "
        f"{skip_translucent} traslúcidos protegidos | {errors} errores.",
        flush=True,
    )


def main() -> None:
    script_dir = Path(__file__).resolve().parent
    args = sys.argv[1:]

    if args:
        # Soporta rutas con espacios pasadas sin comillas o múltiples archivos/carpetas
        joined = clean_path(" ".join(args))
        if len(args) > 1 and joined.exists():
            targets = [joined]
        else:
            targets = [clean_path(a) for a in args]
        process_targets(targets)
    else:
        targets = interactive_select(script_dir)
        if targets:
            process_targets(targets)
        input("\nPulsa Enter para salir...")


if __name__ == "__main__":
    main()
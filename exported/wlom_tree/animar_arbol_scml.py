#!/usr/bin/env python3
"""
animar_arbol_scml.py
Genera animaciones de viento en bucle perfecto con estética Don't Starve Together
para archivos .scml de Spriter.

- Usa el mismo algoritmo de campo de viento que dejó bien al árbol grande.
- Escala automáticamente la amplitud si el árbol es más bajo (ej. sway2_loop)
  para que las ramas y flores pequeñas no se muevan de más.
- Permite elegir qué animación procesar (--anim sway2_loop, --anim all, etc.)
  sin tocar el resto de animaciones del mismo .scml.

Uso:
    python animar_arbol_scml.py wlom_tree.scml --anim sway2_loop
    python animar_arbol_scml.py wlom_tree.scml --anim all
"""

import argparse
import math
import random
import xml.etree.ElementTree as ET
from pathlib import Path

# =============================================================================
# AJUSTES EXACTOS ESTILO DST (los que dejaron bien al árbol grande)
# =============================================================================
CONFIG = {
    "target_anim": "sway2_loop",  # Nombre de la animación, o "all" para todas las sway*
    "length_ms": None,            # None = respeta el length original de cada animación
    "num_keyframes": 8,           # 6-8 = estilo recorte de papel de DST
    "seed": 123,                  # Cambia este número para otra variación aleatoria

    # --- Viento base de la copa ---
    "wind_sway_x": 11.0,
    "wind_sway_y": 1.2,
    "wind_branch_angle": 1.6,
    "gust_wave_x": 0.0002,
    "gust_wave_y": 0.0,
    "height_power": 1.2,
    "ref_tree_height": 800.0,     # Altura de referencia del árbol grande (px) para autoescalar árboles pequeños

    # --- Flores más "clavadas con chincheta" ---
    "flower_lag_min": 0.08,
    "flower_lag_max": 0.35,
    "flower_jitter_x": 1.2,
    "flower_jitter_y": 0.8,
    "flower_angle_min": 1.5,
    "flower_angle_max": 4.0,
    "flower_scale_pulse": 0.0,
}


def norm_angle(deg: float) -> float:
    return deg % 360.0


def shortest_delta(a1: float, a2: float) -> float:
    return (a2 - a1 + 180.0) % 360.0 - 180.0


def calc_spin(a1: float, a2: float) -> int:
    diff = shortest_delta(a1, a2)
    if abs(diff) < 1e-4:
        return 0
    return 1 if diff > 0 else -1


def circular_mean_deg(angles):
    s = sum(math.sin(math.radians(a)) for a in angles)
    c = sum(math.cos(math.radians(a)) for a in angles)
    if abs(s) < 1e-9 and abs(c) < 1e-9:
        return norm_angle(angles[0])
    return norm_angle(math.degrees(math.atan2(s, c)))


def classify_part(folder_name: str, timeline_name: str) -> str:
    fn = (folder_name or "").lower()
    tn = (timeline_name or "").lower()
    if "trunk" in fn or "trunk" in tn:
        return "trunk"
    if "flower" in fn or "leaf" in fn or "petal" in fn or "flower" in tn:
        return "flower"
    return "branch"


def extract_base_pose(timeline_elem):
    """
    Extrae la pose neutra (x, y, angle, scale_x, scale_y).
    Si existe time=0 usa esa; si solo hay extremos (como 800 y 2520), toma su punto medio.
    """
    keys = timeline_elem.findall("key")
    if not keys:
        return None

    key0 = None
    for k in keys:
        if int(k.attrib.get("time", "0")) == 0:
            key0 = k
            break

    objs = [k.find("object") for k in keys if k.find("object") is not None]
    if not objs:
        return None

    ref_obj = objs[0]
    folder_id = ref_obj.attrib.get("folder", "0")
    file_id = ref_obj.attrib.get("file", "0")

    if key0 is not None and key0.find("object") is not None:
        o = key0.find("object")
        return {
            "folder": folder_id,
            "file": file_id,
            "x": float(o.attrib.get("x", "0")),
            "y": float(o.attrib.get("y", "0")),
            "angle": norm_angle(float(o.attrib.get("angle", "0"))),
            "scale_x": float(o.attrib.get("scale_x", "1")),
            "scale_y": float(o.attrib.get("scale_y", "1")),
        }

    xs = [float(o.attrib.get("x", "0")) for o in objs]
    ys = [float(o.attrib.get("y", "0")) for o in objs]
    angs = [float(o.attrib.get("angle", "0")) for o in objs]
    sxs = [float(o.attrib.get("scale_x", "1")) for o in objs]
    sys_ = [float(o.attrib.get("scale_y", "1")) for o in objs]

    return {
        "folder": folder_id,
        "file": file_id,
        "x": sum(xs) / len(xs),
        "y": sum(ys) / len(ys),
        "angle": circular_mean_deg(angs),
        "scale_x": sum(sxs) / len(sxs),
        "scale_y": sum(sys_) / len(sys_),
    }


def canopy_wind_field(u: float, x: float, y: float, y_min: float, y_span: float, size_scale: float, cfg: dict):
    h = max(0.0, (y - y_min) / y_span) if y_span > 1e-3 else 0.0
    flex = h ** cfg["height_power"]

    phase = 2.0 * math.pi * u - (x * cfg["gust_wave_x"] + (y - y_min) * cfg["gust_wave_y"])
    wave = 0.82 * math.sin(phase) + 0.18 * math.sin(2.0 * phase + 0.7)

    dx = cfg["wind_sway_x"] * size_scale * flex * wave
    dy = cfg["wind_sway_y"] * size_scale * flex * math.sin(phase - 0.5) - 0.08 * abs(dx)
    dangle = -cfg["wind_branch_angle"] * (h ** 0.9) * wave
    return dx, dy, dangle


def indent_xml(elem, level=0):
    i = "\n" + level * "    "
    if len(elem):
        if not elem.text or not elem.text.strip():
            elem.text = i + "    "
        for child in elem:
            indent_xml(child, level + 1)
        if not child.tail or not child.tail.strip():
            child.tail = i
    if level and (not elem.tail or not elem.tail.strip()):
        elem.tail = i


def fmt(val: float) -> str:
    s = f"{val:.4f}".rstrip("0").rstrip(".")
    return "0" if s == "-0" else s


def animate_single(anim, folder_names, sprite_sizes, cfg, rng):
    anim_name = anim.attrib.get("name", "unnamed")
    length_ms = cfg["length_ms"] or int(anim.attrib.get("length", "3500"))
    n_keys = cfg["num_keyframes"]
    times = [round(i * length_ms / n_keys) for i in range(n_keys)]

    mainline = anim.find("mainline")
    z_order = []
    if mainline is not None:
        first_mk = mainline.find("key")
        if first_mk is not None:
            for ref in first_mk.findall("object_ref"):
                z_order.append((ref.attrib["timeline"], ref.attrib.get("z_index", "0")))

    parts = {}
    ys_all = []
    for tl in anim.findall("timeline"):
        tid = tl.attrib["id"]
        tname = tl.attrib.get("name", f"part_{tid}")
        base = extract_base_pose(tl)
        if base is None:
            continue
        kind = classify_part(folder_names.get(base["folder"], ""), tname)
        size_px = sprite_sizes.get((base["folder"], base["file"]), 128.0) * abs(base["scale_x"])
        parts[tid] = {
            "elem": tl,
            "name": tname,
            "kind": kind,
            "base": base,
            "size_px": size_px,
        }
        ys_all.append(base["y"])

    y_min = min(ys_all) if ys_all else 0.0
    y_max = max(ys_all) if ys_all else 1.0
    y_span = max(1.0, y_max - y_min)

    # Autoescala la amplitud en píxeles según la altura del árbol (1.0 en árbol grande, ~0.45 en pequeño)
    size_scale = max(0.4, min(1.0, y_span / cfg["ref_tree_height"]))
    # Escala suave para el aleteo angular de flores en árboles pequeños
    flower_scale = 0.65 + 0.35 * size_scale

    anim.attrib["length"] = str(length_ms)

    for tid, p in parts.items():
        tl = p["elem"]
        base = p["base"]
        kind = p["kind"]

        for old_k in list(tl):
            tl.remove(old_k)

        if kind == "trunk":
            k = ET.SubElement(tl, "key", {"id": "0", "spin": "0"})
            obj_attrs = {
                "folder": base["folder"],
                "file": base["file"],
                "x": fmt(base["x"]),
                "y": fmt(base["y"]),
                "angle": fmt(base["angle"]),
            }
            if abs(base["scale_x"] - 1.0) > 1e-4:
                obj_attrs["scale_x"] = fmt(base["scale_x"])
            if abs(base["scale_y"] - 1.0) > 1e-4:
                obj_attrs["scale_y"] = fmt(base["scale_y"])
            ET.SubElement(k, "object", obj_attrs)
            p["static"] = True
            continue

        p["static"] = False

        if kind == "flower":
            lightness = max(0.65, min(1.15, 130.0 / max(60.0, p["size_px"])))
            lag = rng.uniform(cfg["flower_lag_min"], cfg["flower_lag_max"])
            h2_phase = rng.uniform(0.0, 2.0 * math.pi)
            h3_phase = rng.uniform(0.0, 2.0 * math.pi)
            h2_amp = rng.uniform(0.30, 0.65) * lightness
            h3_amp = rng.uniform(0.08, 0.25) * lightness
            ang_amp = rng.uniform(cfg["flower_angle_min"], cfg["flower_angle_max"]) * lightness * flower_scale
            jx_amp = rng.uniform(0.4, 1.0) * cfg["flower_jitter_x"] * size_scale
            jy_amp = rng.uniform(0.4, 1.0) * cfg["flower_jitter_y"] * size_scale
            scale_amp = rng.uniform(0.5, 1.0) * cfg["flower_scale_pulse"]
            flutter_dir = rng.choice([-1.0, 1.0])
        else:
            branch_ang_scale = rng.uniform(0.85, 1.15)

        frames = []
        for t in times:
            u = t / length_ms
            dx, dy, dangle = canopy_wind_field(u, base["x"], base["y"], y_min, y_span, size_scale, cfg)

            if kind == "branch":
                x = base["x"] + dx
                y = base["y"] + dy
                angle = norm_angle(base["angle"] + dangle * branch_ang_scale)
                sx = base["scale_x"]
                sy = base["scale_y"]
            else:
                u_lag = (u - lag / (2.0 * math.pi)) % 1.0
                cdx, cdy, cdangle = canopy_wind_field(u_lag, base["x"], base["y"], y_min, y_span, size_scale, cfg)

                p1 = 2.0 * math.pi * u - lag
                p2 = 4.0 * math.pi * u + h2_phase
                p3 = 6.0 * math.pi * u + h3_phase

                flutter = (
                    0.55 * math.sin(p1)
                    + h2_amp * 0.35 * math.sin(p2)
                    + h3_amp * 0.20 * math.sin(p3)
                ) * flutter_dir

                x = base["x"] + cdx + jx_amp * math.sin(p2 + 0.4) * 0.65 + jx_amp * 0.35 * math.sin(p3)
                y = base["y"] + cdy + jy_amp * math.cos(p2 - 0.3) * 0.65 + jy_amp * 0.35 * math.sin(p1)
                angle = norm_angle(base["angle"] + cdangle + ang_amp * flutter)

                if scale_amp > 0:
                    pulse = scale_amp * math.sin(p2)
                    sx = base["scale_x"] * (1.0 + pulse)
                    sy = base["scale_y"] * (1.0 - pulse * 0.85)
                else:
                    sx = base["scale_x"]
                    sy = base["scale_y"]

            frames.append((t, x, y, angle, sx, sy))

        for idx, (t, x, y, angle, sx, sy) in enumerate(frames):
            next_angle = frames[(idx + 1) % len(frames)][3]
            spin = calc_spin(angle, next_angle)

            k_attrs = {"id": str(idx), "spin": str(spin)}
            if t > 0:
                k_attrs["time"] = str(t)
            k = ET.SubElement(tl, "key", k_attrs)

            obj_attrs = {
                "folder": base["folder"],
                "file": base["file"],
                "x": fmt(x),
                "y": fmt(y),
                "angle": fmt(angle),
            }
            if abs(sx - 1.0) > 1e-4:
                obj_attrs["scale_x"] = fmt(sx)
            if abs(sy - 1.0) > 1e-4:
                obj_attrs["scale_y"] = fmt(sy)
            ET.SubElement(k, "object", obj_attrs)

    if mainline is None:
        mainline = ET.Element("mainline")
        anim.insert(0, mainline)
    for old_mk in list(mainline):
        mainline.remove(old_mk)

    if not z_order:
        z_order = [(tid, str(i)) for i, tid in enumerate(parts.keys())]

    for idx, t in enumerate(times):
        mk_attrs = {"id": str(idx)}
        if t > 0:
            mk_attrs["time"] = str(t)
        mk = ET.SubElement(mainline, "key", mk_attrs)

        ref_id = 0
        for tid, z_idx in z_order:
            if tid not in parts:
                continue
            key_ref = "0" if parts[tid]["static"] else str(idx)
            ET.SubElement(
                mk,
                "object_ref",
                {
                    "id": str(ref_id),
                    "timeline": tid,
                    "key": key_ref,
                    "z_index": z_idx,
                },
            )
            ref_id += 1

    print(f"  - Animada '{anim_name}': {len(parts)} capas, {n_keys} keyframes, escala={size_scale:.2f}")


def process_scml(input_path: Path, output_path: Path, cfg: dict):
    rng = random.Random(cfg["seed"])
    tree = ET.parse(input_path)
    root = tree.getroot()

    folder_names = {}
    sprite_sizes = {}
    for folder in root.findall("folder"):
        fid = folder.attrib["id"]
        folder_names[fid] = folder.attrib.get("name", "")
        for f in folder.findall("file"):
            w = float(f.attrib.get("width", "128"))
            h = float(f.attrib.get("height", "128"))
            sprite_sizes[(fid, f.attrib["id"])] = math.sqrt(w * h)

    entity = root.find("entity")
    if entity is None:
        raise RuntimeError("No se encontró ningún <entity> en el archivo .scml")

    if entity.attrib.get("name", "").startswith("entity_"):
        entity.attrib["name"] = input_path.stem

    target = cfg["target_anim"]
    animations = entity.findall("animation")
    matched = 0

    for anim in animations:
        name = anim.attrib.get("name", "")
        if target == "all":
            if name.startswith("sway"):
                animate_single(anim, folder_names, sprite_sizes, cfg, rng)
                matched += 1
        elif name == target:
            animate_single(anim, folder_names, sprite_sizes, cfg, rng)
            matched += 1

    if matched == 0:
        avail = [a.attrib.get("name", "") for a in animations]
        raise RuntimeError(f"No se encontró la animación '{target}'. Disponibles: {avail}")

    indent_xml(root)
    tree.write(output_path, encoding="UTF-8", xml_declaration=True)
    print(f"Guardado en: {output_path}")


def main():
    parser = argparse.ArgumentParser(description="Animador de viento estilo DST para .scml de árboles")
    parser.add_argument("input", type=Path, help="Archivo .scml de entrada")
    parser.add_argument("-o", "--output", type=Path, default=None, help="Archivo .scml de salida")
    parser.add_argument("--anim", type=str, default=CONFIG["target_anim"], help="Nombre de animación o 'all' para todas las sway*")
    parser.add_argument("--seed", type=int, default=CONFIG["seed"], help="Semilla aleatoria")
    parser.add_argument("--length", type=int, default=None, help="Sobrescribir duración del bucle (ms)")
    parser.add_argument("--keys", type=int, default=CONFIG["num_keyframes"], help="Número de keyframes")
    parser.add_argument("--wind", type=float, default=CONFIG["wind_sway_x"], help="Fuerza base del viento en X (px)")
    args = parser.parse_args()

    cfg = dict(CONFIG)
    cfg["target_anim"] = args.anim
    cfg["seed"] = args.seed
    cfg["length_ms"] = args.length
    cfg["num_keyframes"] = args.keys
    cfg["wind_sway_x"] = args.wind

    out = args.output or args.input.with_name(args.input.stem + "_natural.scml")
    process_scml(args.input, out, cfg)


if __name__ == "__main__":
    main()
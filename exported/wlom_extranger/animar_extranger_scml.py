#!/usr/bin/env python3
"""
animar_extranger_scml.py
Suaviza y da movimiento orgánico en bucle perfecto a las animaciones de
wlom_extranger.scml respetando las poses clave creadas en Spriter.

Uso:
    # Suavizar idle y talk (genera wlom_extranger_natural.scml):
    python animar_extranger_scml.py wlom_extranger.scml

    # Solo el idle con más keyframes o menos desfase:
    python animar_extranger_scml.py wlom_extranger.scml --anim wlom_extranger_idle --keys 16 --lag 0.04
"""

import argparse
import math
import random
import xml.etree.ElementTree as ET
from pathlib import Path

# =============================================================================
# AJUSTES DEL EXTRAÑO
# =============================================================================
CONFIG = {
    "target_anim": "all",         # "all" (todas las animadas), o nombre exacto (ej. "wlom_extranger_idle")
    "ignore_anims": {"wlom_extranger"},  # Animaciones estáticas de referencia que no se tocan
    "length_ms": None,            # None = respeta la duración original (10000 ms idle / 6000 ms talk)
    "num_keyframes": 16,          # 16-20 da una curva lenta muy sedosa sin disparar el tamaño
    "seed": 42,

    # --- Suavizado de curvas ---
    # 1.0 = coseno puro (frenado y arranque muy suaves); 0.0 = lineal (como Spriter)
    "ease_strength": 1.0,
    # Curvatura extra (>1.0 hace que se quede un poquito más en las poses extremas, muy natural al respirar)
    "ease_power": 1.15,

    # --- Desfase orgánico entre piezas (en fracción del ciclo, ej. 0.05 = 5% del loop) ---
    # En un idle de 10s, 0.05 son 500ms de retraso suave entre el torso y las extremidades.
    "idle_lag_scale": 1.0,        # Pon 0.0 si quieres que todo vuelva a moverse sincronizado
    "talk_lag_scale": 0.35,       # Más sutil en talk para no descuadrar los gestos al hablar

    # Desfase base por pieza (positivo = llega un poco más tarde que la cabeza/núcleo)
    "part_lag": {
        "ext_pc-0":  0.00,   # Cabeza (marca el ritmo base)
        "ext_pc-1":  0.01,   # Cuello / parte alta
        "ext_pc-7":  0.02,
        "ext_pc-5": -0.02,   # Ala / cuerpo grande (lidera suavemente la respiración)
        "ext_pc-6":  0.02,
        "ext_pc-8":  0.05,   # Pieza secundaria / colgante
        "ext_pc-2":  0.03,   # Zona media
        "ext_pc-3":  0.04,
        "ext_pc-4":  0.05,
        "ext_pc-10": 0.06,   # Zona inferior (llega un poco después)
        "ext_pc-11": 0.07,
        "ext_pc-12": 0.08,
        "ext_pc-13": 0.09,
    },

    # --- Micro-deriva orgánica (solo en idle, sobre piezas que ya se mueven) ---
    # Añade un segundo armónico casi imperceptible para romper la sensación de metrónomo.
    "idle_micro_px": 1.5,         # Desplazamiento extra máximo en píxeles (0.0 para desactivar)
    "idle_micro_deg": 0.45,       # Rotación extra máxima en grados (0.0 para desactivar)

    # --- Piezas ancladas rígidamente a un padre (siguen arco circular exacto) ---
    # Clave = nombre de timeline hijo, Valor = nombre de timeline padre
    "rigid_children": {
        "ext_eye-0": "ext_pc-0",
        "ext_pc-16": "ext_pc-0",
    },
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


def fmt(val: float) -> str:
    s = f"{val:.4f}".rstrip("0").rstrip(".")
    return "0" if s == "-0" else s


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


def parse_timeline_keys(timeline_elem):
    """Devuelve lista ordenada de (time_ms, pose_dict) de un timeline."""
    result = []
    for k in timeline_elem.findall("key"):
        o = k.find("object")
        if o is None:
            continue
        t = int(k.attrib.get("time", "0"))
        result.append((t, {
            "folder": o.attrib.get("folder", "0"),
            "file": o.attrib.get("file", "0"),
            "x": float(o.attrib.get("x", "0")),
            "y": float(o.attrib.get("y", "0")),
            "angle": norm_angle(float(o.attrib.get("angle", "0"))),
            "scale_x": float(o.attrib.get("scale_x", "1")),
            "scale_y": float(o.attrib.get("scale_y", "1")),
        }))
    result.sort(key=lambda item: item[0])
    return result


def ease_alpha(alpha: float, strength: float, power: float) -> float:
    """Curva coseno suave con control de permanencia en extremos."""
    a = max(0.0, min(1.0, alpha))
    # Coseno simétrico [0..1]
    cos_e = 0.5 * (1.0 - math.cos(math.pi * a))
    if abs(power - 1.0) > 1e-4:
        # Enfatiza ligeramente la pausa suave en los extremos manteniendo simetría
        if cos_e < 0.5:
            cos_e = 0.5 * ((2.0 * cos_e) ** power)
        else:
            cos_e = 1.0 - 0.5 * ((2.0 * (1.0 - cos_e)) ** power)
    return (1.0 - strength) * a + strength * cos_e


def sample_pose_smooth_cyclic(keys, t_ms: float, length_ms: int, ease_strength: float, ease_power: float):
    """Interpola cíclicamente con ease-in/ease-out entre los keyframes reales de la pieza."""
    if not keys:
        return None
    if len(keys) == 1:
        return dict(keys[0][1])

    t = t_ms % length_ms
    n = len(keys)

    # Buscar segmento [idx_a, idx_b] envolviendo el bucle
    idx_b = 0
    for i, (kt, _) in enumerate(keys):
        if kt > t:
            idx_b = i
            break
    else:
        idx_b = 0

    idx_a = (idx_b - 1) % n
    t_a, p_a = keys[idx_a]
    t_b, p_b = keys[idx_b]

    if idx_b == 0:
        dt = (length_ms - t_a) + t_b
        elapsed = (t - t_a) if t >= t_a else (length_ms - t_a + t)
    else:
        dt = t_b - t_a
        elapsed = t - t_a

    alpha = (elapsed / dt) if dt > 1e-6 else 0.0
    s = ease_alpha(alpha, ease_strength, ease_power)
    ang_delta = shortest_delta(p_a["angle"], p_b["angle"])

    return {
        "folder": p_a["folder"],
        "file": p_a["file"],
        "x": p_a["x"] + (p_b["x"] - p_a["x"]) * s,
        "y": p_a["y"] + (p_b["y"] - p_a["y"]) * s,
        "angle": norm_angle(p_a["angle"] + ang_delta * s),
        "scale_x": p_a["scale_x"] + (p_b["scale_x"] - p_a["scale_x"]) * s,
        "scale_y": p_a["scale_y"] + (p_b["scale_y"] - p_a["scale_y"]) * s,
    }


def world_to_local(wx: float, wy: float, parent_pose: dict):
    dx = wx - parent_pose["x"]
    dy = wy - parent_pose["y"]
    rad = math.radians(parent_pose["angle"])
    c, s = math.cos(rad), math.sin(rad)
    rx = dx * c + dy * s
    ry = -dx * s + dy * c
    sx = parent_pose["scale_x"] if abs(parent_pose["scale_x"]) > 1e-6 else 1.0
    sy = parent_pose["scale_y"] if abs(parent_pose["scale_y"]) > 1e-6 else 1.0
    return rx / sx, ry / sy


def local_to_world(lx: float, ly: float, parent_pose: dict):
    sx = lx * parent_pose["scale_x"]
    sy = ly * parent_pose["scale_y"]
    rad = math.radians(parent_pose["angle"])
    c, s = math.cos(rad), math.sin(rad)
    wx = parent_pose["x"] + (sx * c - sy * s)
    wy = parent_pose["y"] + (sx * s + sy * c)
    return wx, wy


def parse_mainline_z_orders(mainline):
    """Devuelve lista ordenada de (time_ms, [(timeline_id, z_index), ...])."""
    entries = []
    if mainline is None:
        return entries
    for mk in mainline.findall("key"):
        t = int(mk.attrib.get("time", "0"))
        refs = []
        for ref in mk.findall("object_ref"):
            refs.append((ref.attrib["timeline"], ref.attrib.get("z_index", "0")))
        refs.sort(key=lambda item: int(item[1]))
        entries.append((t, refs))
    entries.sort(key=lambda item: item[0])
    return entries


def get_z_order_at(z_entries, t_ms: int):
    if not z_entries:
        return []
    chosen = z_entries[0][1]
    for zt, refs in z_entries:
        if zt <= t_ms:
            chosen = refs
        else:
            break
    return chosen


def write_timeline_frames(tl, folder_id: str, file_id: str, frames):
    for old_k in list(tl):
        tl.remove(old_k)

    for idx, (t, x, y, angle, sx, sy) in enumerate(frames):
        next_angle = frames[(idx + 1) % len(frames)][3]
        spin = calc_spin(angle, next_angle)

        k_attrs = {"id": str(idx), "spin": str(spin)}
        if t > 0:
            k_attrs["time"] = str(t)
        k = ET.SubElement(tl, "key", k_attrs)

        obj_attrs = {
            "folder": folder_id,
            "file": file_id,
            "x": fmt(x),
            "y": fmt(y),
            "angle": fmt(angle),
        }
        if abs(sx - 1.0) > 1e-4:
            obj_attrs["scale_x"] = fmt(sx)
        if abs(sy - 1.0) > 1e-4:
            obj_attrs["scale_y"] = fmt(sy)
        ET.SubElement(k, "object", obj_attrs)


def animate_single(anim, cfg: dict, rng: random.Random):
    anim_name = anim.attrib.get("name", "unnamed")
    orig_length = int(anim.attrib.get("length", "6000"))
    length_ms = cfg["length_ms"] or orig_length
    time_scale = length_ms / max(1, orig_length)

    mainline = anim.find("mainline")
    z_entries = parse_mainline_z_orders(mainline)

    is_idle = "idle" in anim_name.lower()
    lag_scale = cfg["idle_lag_scale"] if is_idle else cfg["talk_lag_scale"]

    n_keys = cfg["num_keyframes"]
    times = [round(i * length_ms / n_keys) for i in range(n_keys)]
    anim.attrib["length"] = str(length_ms)

    # Leer timelines originales
    parts = {}
    name_to_tid = {}
    for tl in anim.findall("timeline"):
        tid = tl.attrib["id"]
        tname = tl.attrib.get("name", f"part_{tid}")
        keys = parse_timeline_keys(tl)
        if not keys:
            continue
        # Escalar tiempos originales si el usuario cambió --length
        scaled_keys = [(round(kt * time_scale), pose) for kt, pose in keys]
        parts[tid] = {
            "elem": tl,
            "name": tname,
            "keys": scaled_keys,
            "pose0": scaled_keys[0][1],
            "static": len(scaled_keys) <= 1,
            "generated_poses": None,
        }
        name_to_tid[tname] = tid

    rigid_map = cfg["rigid_children"]

    # 1) Procesar piezas independientes (no hijas rígidas)
    for tid, p in parts.items():
        tname = p["name"]
        if tname in rigid_map and rigid_map[tname] in name_to_tid:
            continue  # Se procesa en la segunda pasada

        if p["static"]:
            # Conservar estática tal cual (1 solo keyframe)
            p0 = p["pose0"]
            p["generated_poses"] = [p0] * n_keys
            write_timeline_frames(p["elem"], p0["folder"], p0["file"], [
                (0, p0["x"], p0["y"], p0["angle"], p0["scale_x"], p0["scale_y"])
            ])
            continue

        base_lag = cfg["part_lag"].get(tname, 0.03)
        lag_ms = base_lag * lag_scale * length_ms

        # Fase aleatoria fija por pieza para la micro-deriva en idle
        micro_phase_x = rng.uniform(0.0, 2.0 * math.pi)
        micro_phase_y = rng.uniform(0.0, 2.0 * math.pi)
        micro_phase_a = rng.uniform(0.0, 2.0 * math.pi)

        frames = []
        poses = []
        for t in times:
            u = t / length_ms
            pose = sample_pose_smooth_cyclic(
                p["keys"],
                t - lag_ms,
                length_ms,
                cfg["ease_strength"],
                cfg["ease_power"],
            )

            # Micro-deriva muy sutil solo en idle (2º armónico -> bucle perfecto)
            if is_idle:
                if cfg["idle_micro_px"] > 0:
                    pose["x"] += cfg["idle_micro_px"] * math.sin(4.0 * math.pi * u + micro_phase_x)
                    pose["y"] += (cfg["idle_micro_px"] * 0.7) * math.sin(4.0 * math.pi * u + micro_phase_y)
                if cfg["idle_micro_deg"] > 0:
                    pose["angle"] = norm_angle(
                        pose["angle"] + cfg["idle_micro_deg"] * math.sin(4.0 * math.pi * u + micro_phase_a)
                    )

            poses.append(pose)
            frames.append((t, pose["x"], pose["y"], pose["angle"], pose["scale_x"], pose["scale_y"]))

        p["generated_poses"] = poses
        write_timeline_frames(p["elem"], p["pose0"]["folder"], p["pose0"]["file"], frames)

    # 2) Procesar piezas hijas rígidas (ext_eye-0 y ext_pc-16 ancladas a ext_pc-0)
    anchored_count = 0
    for child_name, parent_name in rigid_map.items():
        if child_name not in name_to_tid or parent_name not in name_to_tid:
            continue

        c_part = parts[name_to_tid[child_name]]
        p_part = parts[name_to_tid[parent_name]]
        if p_part["generated_poses"] is None:
            continue

        c0 = c_part["pose0"]
        p0 = p_part["pose0"]

        # Relación rígida exacta en t=0
        lx, ly = world_to_local(c0["x"], c0["y"], p0)
        rel_angle = shortest_delta(p0["angle"], c0["angle"])
        rel_sx = c0["scale_x"] / (p0["scale_x"] if abs(p0["scale_x"]) > 1e-6 else 1.0)
        rel_sy = c0["scale_y"] / (p0["scale_y"] if abs(p0["scale_y"]) > 1e-6 else 1.0)

        if p_part["static"]:
            c_part["static"] = True
            write_timeline_frames(c_part["elem"], c0["folder"], c0["file"], [
                (0, c0["x"], c0["y"], c0["angle"], c0["scale_x"], c0["scale_y"])
            ])
            continue

        c_part["static"] = False
        frames = []
        for idx, t in enumerate(times):
            pp = p_part["generated_poses"][idx]
            wx, wy = local_to_world(lx, ly, pp)
            ang = norm_angle(pp["angle"] + rel_angle)
            sx = pp["scale_x"] * rel_sx
            sy = pp["scale_y"] * rel_sy
            frames.append((t, wx, wy, ang, sx, sy))

        write_timeline_frames(c_part["elem"], c0["folder"], c0["file"], frames)
        anchored_count += 1

    # 3) Reconstruir mainline preservando los z_index de cada tramo
    if mainline is None:
        mainline = ET.Element("mainline")
        anim.insert(0, mainline)
    for old_mk in list(mainline):
        mainline.remove(old_mk)

    fallback_z = [(tid, str(i)) for i, tid in enumerate(parts.keys())]

    for idx, t in enumerate(times):
        mk_attrs = {"id": str(idx)}
        if t > 0:
            mk_attrs["time"] = str(t)
        mk = ET.SubElement(mainline, "key", mk_attrs)

        orig_t = round(t / time_scale) if time_scale > 0 else t
        z_order = get_z_order_at(z_entries, orig_t) or fallback_z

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

    print(
        f"  - '{anim_name}': {len(parts)} piezas ({anchored_count} ancladas a cabeza), "
        f"{n_keys} keyframes, duración={length_ms}ms"
    )


def process_scml(input_path: Path, output_path: Path, cfg: dict):
    rng = random.Random(cfg["seed"])
    tree = ET.parse(input_path)
    root = tree.getroot()

    entity = root.find("entity")
    if entity is None:
        raise RuntimeError("No se encontró ningún <entity> en el archivo .scml")

    target = cfg["target_anim"]
    animations = entity.findall("animation")
    matched = 0

    for anim in animations:
        name = anim.attrib.get("name", "")
        if target == "all":
            if name in cfg["ignore_anims"]:
                continue
            animate_single(anim, cfg, rng)
            matched += 1
        elif name == target:
            animate_single(anim, cfg, rng)
            matched += 1

    if matched == 0:
        avail = [a.attrib.get("name", "") for a in animations]
        raise RuntimeError(f"No se encontró la animación '{target}'. Disponibles: {avail}")

    indent_xml(root)
    tree.write(output_path, encoding="UTF-8", xml_declaration=True)
    print(f"Guardado en: {output_path}")


def main():
    parser = argparse.ArgumentParser(description="Suavizador orgánico de animaciones .scml para wlom_extranger")
    parser.add_argument("input", type=Path, help="Archivo .scml de entrada")
    parser.add_argument("-o", "--output", type=Path, default=None, help="Archivo .scml de salida")
    parser.add_argument("--anim", type=str, default=CONFIG["target_anim"], help="Nombre de animación o 'all'")
    parser.add_argument("--keys", type=int, default=CONFIG["num_keyframes"], help="Número de keyframes por bucle")
    parser.add_argument("--length", type=int, default=None, help="Sobrescribir duración (ms)")
    parser.add_argument("--lag", type=float, default=CONFIG["idle_lag_scale"], help="Escala del desfase en idle (0 = sin desfase)")
    parser.add_argument("--micro", type=float, default=CONFIG["idle_micro_px"], help="Micro-deriva en px en idle (0 = desactivada)")
    parser.add_argument("--seed", type=int, default=CONFIG["seed"], help="Semilla aleatoria")
    args = parser.parse_args()

    cfg = dict(CONFIG)
    cfg["target_anim"] = args.anim
    cfg["num_keyframes"] = args.keys
    cfg["length_ms"] = args.length
    cfg["idle_lag_scale"] = args.lag
    cfg["idle_micro_px"] = args.micro
    cfg["seed"] = args.seed

    out = args.output or args.input.with_name(args.input.stem + "_natural.scml")
    process_scml(args.input, out, cfg)


if __name__ == "__main__":
    main()
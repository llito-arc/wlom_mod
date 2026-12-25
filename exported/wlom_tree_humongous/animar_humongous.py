#!/usr/bin/env python3
"""
suavizar_idle_dst.py
Suaviza keyframes manuales (2 claves ida/vuelta y 3 claves con retorno tardío
para lianas) en bucle perfecto con estética recortable/robótica de DST.

Uso:
    python suavizar_idle_dst.py wlom_tree_humongous.scml
    python suavizar_idle_dst.py wlom_tree_humongous.scml --keys 6 --robotic 0.4
"""

import argparse
import math
import random
import xml.etree.ElementTree as ET
from pathlib import Path

CONFIG = {
    "target_anim": "idle",
    "length_ms": None,        # None = respeta el length que hayas puesto en Spriter
    "num_keyframes": 7,       # 6-8 da el ritmo clásico de recorte de papel de DST
    "robotic_blend": 0.30,    # 0.0 = muy suave, 0.30-0.45 = toque DST, 1.0 = lineal puro
    "spline_tension": 0.35,   # Tensión en frames intermedios (ej. frame 3 de lianas)
    "seed": 123,

    # --- Movimiento ligero en flores (contenido, estilo chincheta DST) ---
    "flower_angle_min": 1.2,  # Grados mínimos de giro extra
    "flower_angle_max": 2.8,  # Grados máximos de giro extra
    "flower_jitter_x": 2.5,   # Micro-desplazamiento X en px (muy sutil para escala gigante)
    "flower_jitter_y": 1.8,   # Micro-desplazamiento Y en px
    "flower_lag_max": 0.45,   # Pequeño desfase para que no giren todas en bloque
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


def classify_part(folder_name: str, timeline_name: str) -> str:
    fn = (folder_name or "").lower()
    tn = (timeline_name or "").lower()
    if "trunk" in fn or "trunk" in tn:
        return "trunk"
    if "fruit" in fn or "fruit" in tn:
        return "fruit"
    if "flower" in fn or "leaf" in fn or "petal" in fn or "flower" in tn:
        return "flower"
    return "branch"


def parse_timeline_keys(timeline_elem):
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


def compute_cyclic_tangents(times, values, length_ms, tension, is_angle=False):
    """
    Tangentes cíclicas sin sobreimpulso (estilo PCHIP):
    - En extremos locales (frame 1 reposo / frame 2 pico), pendiente = 0.
    - En pasos intermedios (frame 3 de lianas volviendo), flujo suave controlado por tension.
    """
    n = len(values)
    if n <= 2:
        return [0.0] * n

    tangents = []
    for i in range(n):
        prev_i = (i - 1) % n
        next_i = (i + 1) % n

        dt_prev = (times[i] - times[prev_i]) % length_ms
        dt_next = (times[next_i] - times[i]) % length_ms
        if dt_prev <= 0:
            dt_prev = length_ms / n
        if dt_next <= 0:
            dt_next = length_ms / n

        if is_angle:
            dv_prev = shortest_delta(values[prev_i], values[i])
            dv_next = shortest_delta(values[i], values[next_i])
        else:
            dv_prev = values[i] - values[prev_i]
            dv_next = values[next_i] - values[i]

        s_prev = dv_prev / dt_prev
        s_next = dv_next / dt_next

        # Si cambia de dirección (pico o valle), frena limpio sin rebotar
        if s_prev * s_next <= 0.0:
            tangents.append(0.0)
        else:
            # Media armónica ponderada (evita overshoot en intervalos desiguales)
            m = (2.0 * s_prev * s_next) / (s_prev + s_next)
            tangents.append(m * (1.0 - tension))
    return tangents


def eval_hermite_blend(v_a, v_b, m_a, m_b, dt, s, robotic_blend):
    s2 = s * s
    s3 = s2 * s
    h00 = 2.0 * s3 - 3.0 * s2 + 1.0
    h10 = s3 - 2.0 * s2 + s
    h01 = -2.0 * s3 + 3.0 * s2
    h11 = s3 - s2

    smooth_val = h00 * v_a + h10 * (m_a * dt) + h01 * v_b + h11 * (m_b * dt)
    linear_val = v_a + (v_b - v_a) * s
    return smooth_val * (1.0 - robotic_blend) + linear_val * robotic_blend


def sample_pose_smooth_cyclic(keys, t_ms: float, length_ms: int, cfg: dict):
    """Evalúa la pose suavizada en bucle a partir de 2, 3 o más keyframes manuales."""
    if not keys:
        return None
    if len(keys) == 1:
        return dict(keys[0][1])

    times = [k[0] for k in keys]
    poses = [k[1] for k in keys]
    n = len(keys)
    t = t_ms % length_ms

    # Localizar segmento cíclico [idx_a, idx_b]
    idx_b = 0
    for i, kt in enumerate(times):
        if kt > t:
            idx_b = i
            break
    else:
        idx_b = 0
    idx_a = (idx_b - 1) % n

    t_a = times[idx_a]
    t_b = times[idx_b]
    if idx_b == 0:
        dt = (length_ms - t_a) + t_b
        elapsed = (t - t_a) if t >= t_a else (length_ms - t_a + t)
    else:
        dt = t_b - t_a
        elapsed = t - t_a

    s = (elapsed / dt) if dt > 1e-6 else 0.0
    tension = cfg["spline_tension"]
    robotic = cfg["robotic_blend"]

    out = {"folder": poses[0]["folder"], "file": poses[0]["file"]}
    for field in ("x", "y", "scale_x", "scale_y"):
        vals = [p[field] for p in poses]
        tans = compute_cyclic_tangents(times, vals, length_ms, tension, is_angle=False)
        out[field] = eval_hermite_blend(
            vals[idx_a], vals[idx_b], tans[idx_a], tans[idx_b], dt, s, robotic
        )

    angs = [p["angle"] for p in poses]
    ang_tans = compute_cyclic_tangents(times, angs, length_ms, tension, is_angle=True)
    delta_ang = shortest_delta(angs[idx_a], angs[idx_b])
    interp_delta = eval_hermite_blend(
        0.0, delta_ang, ang_tans[idx_a], ang_tans[idx_b], dt, s, robotic
    )
    out["angle"] = norm_angle(angs[idx_a] + interp_delta)
    return out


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
    return (
        parent_pose["x"] + (sx * c - sy * s),
        parent_pose["y"] + (sx * s + sy * c),
    )


def find_parent_branch(pose0: dict, branch_parts: dict, sprite_meta: dict):
    fx, fy = pose0["x"], pose0["y"]
    best = None

    for b_tid, bp in branch_parts.items():
        b_pose0 = bp["pose0"]
        meta = sprite_meta.get((b_pose0["folder"], b_pose0["file"]), {
            "width": 256.0, "height": 256.0, "pivot_x": 0.5, "pivot_y": 0.5
        })
        w, h = meta["width"], meta["height"]
        px, py = meta["pivot_x"], meta["pivot_y"]

        lx, ly = world_to_local(fx, fy, b_pose0)
        min_x, max_x = -px * w, (1.0 - px) * w
        min_y, max_y = -py * h, (1.0 - py) * h

        cx = max(min_x, min(max_x, lx))
        cy = max(min_y, min(max_y, ly))
        out_dist = math.hypot(
            (lx - cx) * abs(b_pose0["scale_x"]),
            (ly - cy) * abs(b_pose0["scale_y"]),
        )
        norm_center = math.hypot(
            (lx - 0.5 * (min_x + max_x)) / max(1.0, w * 0.5),
            (ly - 0.5 * (min_y + max_y)) / max(1.0, h * 0.5),
        )
        score = (1 if out_dist > 1e-3 else 0, out_dist, norm_center)
        if best is None or score < best[0]:
            best = (score, b_tid, lx, ly)

    if best is None:
        return None, 0.0, 0.0
    return best[1], best[2], best[3]


def write_timeline_frames(tl, base, frames):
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


def animate_single(anim, folder_names, sprite_meta, cfg, rng):
    anim_name = anim.attrib.get("name", "unnamed")
    orig_length = int(anim.attrib.get("length", "3500"))
    length_ms = cfg["length_ms"] or orig_length
    time_scale = length_ms / max(1, orig_length)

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
    for tl in anim.findall("timeline"):
        tid = tl.attrib["id"]
        tname = tl.attrib.get("name", f"part_{tid}")
        raw_keys = parse_timeline_keys(tl)
        if not raw_keys:
            continue
        # Reescalar timestamps manuales si el usuario cambió --length
        scaled_keys = [(round(kt * time_scale), kp) for kt, kp in raw_keys]
        base = scaled_keys[0][1]
        kind = classify_part(folder_names.get(base["folder"], ""), tname)
        parts[tid] = {
            "elem": tl,
            "name": tname,
            "kind": kind,
            "keys": scaled_keys,
            "base": base,
            "static": False,
        }

    # Paso 1: Suavizar primero todas las ramas/lianas que tengan 2+ keyframes manuales
    animated_branches = {}
    stats = {"static": 0, "manual_2k": 0, "manual_3k_plus": 0, "flowers_attached": 0}

    for tid, p in parts.items():
        if p["kind"] == "flower":
            continue

        keys = p["keys"]
        base = p["base"]

        if p["kind"] == "trunk" or len(keys) <= 1:
            write_timeline_frames(
                p["elem"], base,
                [(0, base["x"], base["y"], base["angle"], base["scale_x"], base["scale_y"])],
            )
            p["static"] = True
            stats["static"] += 1
            continue

        if len(keys) == 2:
            stats["manual_2k"] += 1
        else:
            stats["manual_3k_plus"] += 1

        frames = []
        sampled_poses = []
        for t in times:
            pose = sample_pose_smooth_cyclic(keys, t, length_ms, cfg)
            frames.append((t, pose["x"], pose["y"], pose["angle"], pose["scale_x"], pose["scale_y"]))
            sampled_poses.append(pose)

        write_timeline_frames(p["elem"], base, frames)
        p["static"] = False

        if p["kind"] == "branch":
            animated_branches[tid] = {
                "name": p["name"],
                "pose0": keys[0][1],
                "frames": sampled_poses,
            }

    # Paso 2: Procesar flores (suavizar las manuales o anclar las estáticas a su rama)
    for tid, p in parts.items():
        if p["kind"] != "flower":
            continue

        keys = p["keys"]
        base = p["base"]
        has_manual = len(keys) >= 2

        if has_manual:
            if len(keys) == 2:
                stats["manual_2k"] += 1
            else:
                stats["manual_3k_plus"] += 1
            parent_info = None
        else:
            b_tid, lx, ly = find_parent_branch(base, animated_branches, sprite_meta)
            parent_info = (b_tid, lx, ly) if b_tid is not None else None
            if parent_info is not None:
                stats["flowers_attached"] += 1

        # Micro-aleteo estilo DST (corto, un poco rígido y desfasado por flor)
        lag = rng.uniform(0.0, cfg["flower_lag_max"]) * 2.0 * math.pi
        ang_amp = rng.uniform(cfg["flower_angle_min"], cfg["flower_angle_max"])
        jx_amp = rng.uniform(0.35, 1.0) * cfg["flower_jitter_x"]
        jy_amp = rng.uniform(0.35, 1.0) * cfg["flower_jitter_y"]
        wiggle_dir = rng.choice([-1.0, 1.0])

        frames = []
        for idx, t in enumerate(times):
            u = t / length_ms
            if has_manual:
                pose = sample_pose_smooth_cyclic(keys, t, length_ms, cfg)
                bx, by, bang = pose["x"], pose["y"], pose["angle"]
                sx, sy = pose["scale_x"], pose["scale_y"]
            elif parent_info is not None:
                b_tid, lx, ly = parent_info
                bp = animated_branches[b_tid]
                b_cur = bp["frames"][idx]
                bx, by = local_to_world(lx, ly, b_cur)
                b_delta_ang = shortest_delta(bp["pose0"]["angle"], b_cur["angle"])
                bang = norm_angle(base["angle"] + b_delta_ang)
                sx, sy = base["scale_x"], base["scale_y"]
            else:
                bx, by, bang = base["x"], base["y"], base["angle"]
                sx, sy = base["scale_x"], base["scale_y"]

            # Onda ligera con toque mecánico/recortable
            phase = 2.0 * math.pi * u - lag
            wiggle = (0.75 * math.sin(phase) + 0.25 * math.sin(2.0 * phase + 0.4)) * wiggle_dir

            x = bx + jx_amp * math.sin(phase)
            y = by + jy_amp * math.cos(phase)
            angle = norm_angle(bang + ang_amp * wiggle)
            frames.append((t, x, y, angle, sx, sy))

        write_timeline_frames(p["elem"], base, frames)
        p["static"] = False

    # Reconstruir mainline
    anim.attrib["length"] = str(length_ms)
    anim.attrib["interval"] = "100"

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

    print(
        f"  - '{anim_name}' lista ({n_keys} keys, {length_ms}ms) | "
        f"2-keys: {stats['manual_2k']}, 3+keys (lianas): {stats['manual_3k_plus']}, "
        f"flores ancladas auto: {stats['flowers_attached']}, estaticas: {stats['static']}"
    )


def process_scml(input_path: Path, output_path: Path, cfg: dict):
    rng = random.Random(cfg["seed"])
    tree = ET.parse(input_path)
    root = tree.getroot()

    folder_names = {}
    sprite_meta = {}
    for folder in root.findall("folder"):
        fid = folder.attrib["id"]
        folder_names[fid] = folder.attrib.get("name", "")
        for f in folder.findall("file"):
            sprite_meta[(fid, f.attrib["id"])] = {
                "width": float(f.attrib.get("width", "256")),
                "height": float(f.attrib.get("height", "256")),
                "pivot_x": float(f.attrib.get("pivot_x", "0.5")),
                "pivot_y": float(f.attrib.get("pivot_y", "0.5")),
            }

    entity = root.find("entity")
    if entity is None:
        raise RuntimeError("No se encontró ningún <entity> en el archivo .scml")

    target = cfg["target_anim"]
    matched = 0
    for anim in entity.findall("animation"):
        if anim.attrib.get("name", "") == target:
            animate_single(anim, folder_names, sprite_meta, cfg, rng)
            matched += 1

    if matched == 0:
        avail = [a.attrib.get("name", "") for a in entity.findall("animation")]
        raise RuntimeError(f"No se encontró la animación '{target}'. Disponibles: {avail}")

    indent_xml(root)
    tree.write(output_path, encoding="UTF-8", xml_declaration=True)
    print(f"Guardado en: {output_path}")


def main():
    parser = argparse.ArgumentParser(description="Suavizador DST para keyframes manuales en .scml")
    parser.add_argument("input", type=Path, help="Archivo .scml con tus 2-3 keyframes manuales")
    parser.add_argument("-o", "--output", type=Path, default=None, help="Archivo .scml de salida")
    parser.add_argument("--anim", type=str, default=CONFIG["target_anim"], help="Animación objetivo (por defecto: idle)")
    parser.add_argument("--keys", type=int, default=CONFIG["num_keyframes"], help="Keyframes finales del bucle (6-8 estilo DST)")
    parser.add_argument("--length", type=int, default=None, help="Sobrescribir duración total (ms)")
    parser.add_argument("--robotic", type=float, default=CONFIG["robotic_blend"], help="0.0 suave .. 1.0 lineal/robótico (defecto 0.30)")
    parser.add_argument("--flower-angle", type=float, default=CONFIG["flower_angle_max"], help="Giro máximo extra en flores (grados)")
    parser.add_argument("--seed", type=int, default=CONFIG["seed"], help="Semilla aleatoria")
    args = parser.parse_args()

    cfg = dict(CONFIG)
    cfg["target_anim"] = args.anim
    cfg["num_keyframes"] = args.keys
    cfg["length_ms"] = args.length
    cfg["robotic_blend"] = max(0.0, min(1.0, args.robotic))
    cfg["flower_angle_max"] = args.flower_angle
    cfg["flower_angle_min"] = args.flower_angle * 0.45
    cfg["seed"] = args.seed

    out = args.output or args.input.with_name(args.input.stem + "_dst.scml")
    process_scml(args.input, out, cfg)


if __name__ == "__main__":
    main()
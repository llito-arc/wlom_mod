#!/usr/bin/env python3
"""
animar_arbol_scml_2.py
Genera animaciones de viento en bucle perfecto con estética Don't Starve Together
para archivos .scml de Spriter, incluyendo anclaje matemático de frutas a ramas
con física de péndulo alrededor del pivote del tallo.

Uso:
    # Animar SOLO las frutas sin tocar ramas/flores ya aprobadas (recomendado ahora):
    python animar_arbol_scml_2.py wlom_tree.scml --anim all --only-fruits

    # Reanimar todo el árbol (ramas + flores + frutas) en todos los *_loop:
    python animar_arbol_scml_2.py wlom_tree.scml --anim all
"""

import argparse
import math
import random
import xml.etree.ElementTree as ET
from pathlib import Path

# =============================================================================
# AJUSTES EXACTOS ESTILO DST
# =============================================================================
CONFIG = {
    "target_anim": "all",         # Nombre de la animación, o "all" para todos los *_loop / sway*
    "only_fruits": False,         # True = solo anima frutas leyendo el movimiento actual de las ramas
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
    "ref_tree_height": 800.0,     # Altura de referencia del árbol grande (px) para autoescalar

    # --- Flores más "clavadas con chincheta" ---
    "flower_lag_min": 0.08,
    "flower_lag_max": 0.35,
    "flower_jitter_x": 1.2,
    "flower_jitter_y": 0.8,
    "flower_angle_min": 1.5,
    "flower_angle_max": 4.0,
    "flower_scale_pulse": 0.0,

    # --- Frutas colgantes (ancladas a rama + péndulo alrededor del tallo) ---
    "fruit_inertia_gain": 0.14,   # Grados de balanceo por cada px/s^2 de aceleración horizontal del tallo
    "fruit_wind_sway_min": 1.8,   # Balanceo mínimo por arrastre del viento (grados)
    "fruit_wind_sway_max": 3.4,   # Balanceo máximo por arrastre del viento (grados)
    "fruit_lag_min": 0.25,        # Desfase mínimo del péndulo respecto al viento (rad)
    "fruit_lag_max": 0.60,        # Desfase máximo del péndulo respecto al viento (rad)
    "fruit_branch_stiffness": 0.22,  # Fracción de rotación de la rama transmitida por rigidez del tallo
    "fruit_max_angle": 14.0,      # Límite de seguridad de oscilación (grados)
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
    if "fruit" in fn or "fruit" in tn:
        return "fruit"
    if "flower" in fn or "leaf" in fn or "petal" in fn or "flower" in tn:
        return "flower"
    return "branch"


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


def sample_pose_cyclic(keys, t_ms: float, length_ms: int):
    """Interpola cíclicamente la pose (x, y, angle, scale_x, scale_y) en t_ms."""
    if not keys:
        return None
    if len(keys) == 1:
        return dict(keys[0][1])

    t = t_ms % length_ms
    n = len(keys)

    # Coincidencia exacta con un keyframe
    for kt, kp in keys:
        if abs(kt - t) < 1e-6:
            return dict(kp)

    # Buscar segmento [k_a, k_b] envolviendo el bucle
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
    ang_delta = shortest_delta(p_a["angle"], p_b["angle"])

    return {
        "folder": p_a["folder"],
        "file": p_a["file"],
        "x": p_a["x"] + (p_b["x"] - p_a["x"]) * alpha,
        "y": p_a["y"] + (p_b["y"] - p_a["y"]) * alpha,
        "angle": norm_angle(p_a["angle"] + ang_delta * alpha),
        "scale_x": p_a["scale_x"] + (p_b["scale_x"] - p_a["scale_x"]) * alpha,
        "scale_y": p_a["scale_y"] + (p_b["scale_y"] - p_a["scale_y"]) * alpha,
    }


def extract_base_pose(timeline_elem):
    """
    Extrae la pose neutra (x, y, angle, scale_x, scale_y).
    Si existe time=0 usa esa; si solo hay extremos, toma su punto medio.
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


def world_to_local(wx: float, wy: float, parent_pose: dict):
    """Transforma un punto del mundo (tallo) al espacio local sin escalar de una rama."""
    dx = wx - parent_pose["x"]
    dy = wy - parent_pose["y"]
    rad = math.radians(parent_pose["angle"])
    c, s = math.cos(rad), math.sin(rad)

    # Rotación inversa (-angle)
    rx = dx * c + dy * s
    ry = -dx * s + dy * c

    sx = parent_pose["scale_x"] if abs(parent_pose["scale_x"]) > 1e-6 else 1.0
    sy = parent_pose["scale_y"] if abs(parent_pose["scale_y"]) > 1e-6 else 1.0
    return rx / sx, ry / sy


def local_to_world(lx: float, ly: float, parent_pose: dict):
    """Transforma un punto local de una rama a coordenadas del mundo en un instante t."""
    sx = lx * parent_pose["scale_x"]
    sy = ly * parent_pose["scale_y"]
    rad = math.radians(parent_pose["angle"])
    c, s = math.cos(rad), math.sin(rad)
    wx = parent_pose["x"] + (sx * c - sy * s)
    wy = parent_pose["y"] + (sx * s + sy * c)
    return wx, wy


def find_parent_branch(fruit_pose: dict, branch_parts: dict, sprite_meta: dict):
    """
    Encuentra la rama padre óptima para una fruta evaluando su tallo (pivote)
    contra las cajas rotadas/escaladas reales de cada rama en t = 0.
    Devuelve (branch_tid, lx, ly).
    """
    fx, fy = fruit_pose["x"], fruit_pose["y"]
    best = None

    for b_tid, bp in branch_parts.items():
        b_pose0 = bp["pose0"]
        meta = sprite_meta.get((b_pose0["folder"], b_pose0["file"]), {
            "width": 128.0, "height": 128.0, "pivot_x": 0.5, "pivot_y": 0.5
        })
        w, h = meta["width"], meta["height"]
        px, py = meta["pivot_x"], meta["pivot_y"]

        lx, ly = world_to_local(fx, fy, b_pose0)

        # Caja local de la rama respecto a su pivote
        min_x = -px * w
        max_x = (1.0 - px) * w
        min_y = -py * h
        max_y = (1.0 - py) * h

        cx = max(min_x, min(max_x, lx))
        cy = max(min_y, min(max_y, ly))

        # Distancia real en píxeles fuera de la caja de la rama (0 si el tallo cae dentro)
        out_dist = math.hypot((lx - cx) * abs(b_pose0["scale_x"]), (ly - cy) * abs(b_pose0["scale_y"]))

        # Desempate si dos ramas se solapan: menor distancia normalizada al centro de la rama
        center_x = 0.5 * (min_x + max_x)
        center_y = 0.5 * (min_y + max_y)
        norm_center = math.hypot(
            (lx - center_x) / max(1.0, w * 0.5),
            (ly - center_y) / max(1.0, h * 0.5),
        )

        score = (1 if out_dist > 1e-3 else 0, out_dist, norm_center)
        if best is None or score < best[0]:
            best = (score, b_tid, lx, ly)

    if best is None:
        return None, 0.0, 0.0
    return best[1], best[2], best[3]


def canopy_wind_field(u: float, x: float, y: float, y_min: float, y_span: float, size_scale: float, cfg: dict):
    h = max(0.0, (y - y_min) / y_span) if y_span > 1e-3 else 0.0
    flex = h ** cfg["height_power"]

    phase = 2.0 * math.pi * u - (x * cfg["gust_wave_x"] + (y - y_min) * cfg["gust_wave_y"])
    wave = 0.82 * math.sin(phase) + 0.18 * math.sin(2.0 * phase + 0.7)

    dx = cfg["wind_sway_x"] * size_scale * flex * wave
    dy = cfg["wind_sway_y"] * size_scale * flex * math.sin(phase - 0.5) - 0.08 * abs(dx)
    dangle = -cfg["wind_branch_angle"] * (h ** 0.9) * wave
    return dx, dy, dangle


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


def animate_fruits_attached(anim, parts, times, length_ms, y_min, y_span, size_scale, sprite_meta, cfg, rng):
    """
    Ancla matemáticamente cada fruta a su rama padre y calcula su oscilación de péndulo
    alrededor de su pivote (tallo) en todos los tiempos `times`.
    """
    branch_parts = {}
    for tid, p in parts.items():
        if p["kind"] == "branch":
            keys = parse_timeline_keys(p["elem"])
            if keys:
                branch_parts[tid] = {
                    "name": p["name"],
                    "keys": keys,
                    "pose0": sample_pose_cyclic(keys, 0, length_ms),
                }

    fruit_tids = [tid for tid, p in parts.items() if p["kind"] == "fruit"]
    if not fruit_tids:
        return 0

    eps_ms = length_ms / 16.0
    eps_s = eps_ms / 1000.0
    pendulum_scale = 0.70 + 0.30 * size_scale

    for tid in fruit_tids:
        p = parts[tid]
        base = p["base"]
        b_tid, lx, ly = find_parent_branch(base, branch_parts, sprite_meta)

        lag = rng.uniform(cfg["fruit_lag_min"], cfg["fruit_lag_max"])
        wind_sway_amp = rng.uniform(cfg["fruit_wind_sway_min"], cfg["fruit_wind_sway_max"]) * pendulum_scale
        h2_phase = rng.uniform(0.0, 2.0 * math.pi)
        h2_amp = rng.uniform(0.12, 0.28) * wind_sway_amp

        frames = []
        if b_tid is not None:
            bp = branch_parts[b_tid]
            b_keys = bp["keys"]
            b_ang0 = bp["pose0"]["angle"]

            for t in times:
                u = t / length_ms
                p_cur = sample_pose_cyclic(b_keys, t, length_ms)
                p_prev = sample_pose_cyclic(b_keys, t - eps_ms, length_ms)
                p_next = sample_pose_cyclic(b_keys, t + eps_ms, length_ms)

                # Posición exacta del tallo pegado a la rama
                wx, wy = local_to_world(lx, ly, p_cur)
                wx_prev, _ = local_to_world(lx, ly, p_prev)
                wx_next, _ = local_to_world(lx, ly, p_next)

                # Aceleración horizontal del tallo (px/s^2) -> inercia en sentido opuesto
                ax = (wx_next - 2.0 * wx + wx_prev) / (eps_s * eps_s)
                inertia_deg = -ax * cfg["fruit_inertia_gain"]

                # Arrastre del viento con desfase de péndulo (en Spriter +ángulo = péndulo hacia +X)
                phase = 2.0 * math.pi * u - (wx * cfg["gust_wave_x"]) - lag
                wind_deg = wind_sway_amp * math.sin(phase) + h2_amp * math.sin(2.0 * phase + h2_phase)

                # Pequeña torsión heredada del giro de la rama
                b_delta_ang = shortest_delta(b_ang0, p_cur["angle"])
                stiff_deg = b_delta_ang * cfg["fruit_branch_stiffness"]

                total_swing = max(-cfg["fruit_max_angle"], min(cfg["fruit_max_angle"], inertia_deg + wind_deg + stiff_deg))
                angle = norm_angle(base["angle"] + total_swing)
                frames.append((t, wx, wy, angle, base["scale_x"], base["scale_y"]))

            print(f"    * Fruta '{p['name']}' anclada a rama '{bp['name']}' (local={lx:.1f}, {ly:.1f})")
        else:
            # Fallback si no hubiera ramas en la animación
            for t in times:
                u = t / length_ms
                dx, dy, dangle = canopy_wind_field(u, base["x"], base["y"], y_min, y_span, size_scale, cfg)
                phase = 2.0 * math.pi * u - lag
                swing = wind_sway_amp * math.sin(phase) + dangle * cfg["fruit_branch_stiffness"]
                frames.append((t, base["x"] + dx, base["y"] + dy, norm_angle(base["angle"] + swing), base["scale_x"], base["scale_y"]))

        write_timeline_frames(p["elem"], base, frames)
        p["static"] = False

    return len(fruit_tids)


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


def animate_single(anim, folder_names, sprite_meta, cfg, rng):
    anim_name = anim.attrib.get("name", "unnamed")
    length_ms = cfg["length_ms"] or int(anim.attrib.get("length", "3500"))
    mainline = anim.find("mainline")

    # Leer orden Z del primer keyframe de la mainline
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
        meta = sprite_meta.get((base["folder"], base["file"]), {"width": 128.0, "height": 128.0})
        size_px = math.sqrt(meta["width"] * meta["height"]) * abs(base["scale_x"])
        parts[tid] = {
            "elem": tl,
            "name": tname,
            "kind": kind,
            "base": base,
            "size_px": size_px,
            "static": False,
        }
        ys_all.append(base["y"])

    y_min = min(ys_all) if ys_all else 0.0
    y_max = max(ys_all) if ys_all else 1.0
    y_span = max(1.0, y_max - y_min)
    size_scale = max(0.4, min(1.0, y_span / cfg["ref_tree_height"]))
    flower_scale = 0.65 + 0.35 * size_scale

    # =========================================================================
    # MODO --only-fruits: conserva ramas/flores intactas y solo anima frutas
    # =========================================================================
    if cfg.get("only_fruits"):
        if mainline is None:
            return
        mk_list = mainline.findall("key")
        times = [int(mk.attrib.get("time", "0")) for mk in mk_list]

        n_fruits = animate_fruits_attached(
            anim, parts, times, length_ms, y_min, y_span, size_scale, sprite_meta, cfg, rng
        )
        if n_fruits == 0:
            print(f"  - '{anim_name}': sin frutas que animar (omitida)")
            return

        # Reconstruir object_ref de cada mainline key preservando las keys existentes de ramas/flores
        # e insertando cada fruta en su z_index exacto del fotograma 0
        fruit_set = {tid for tid, p in parts.items() if p["kind"] == "fruit"}
        for idx, mk in enumerate(mk_list):
            existing_refs = {ref.attrib["timeline"]: ref.attrib["key"] for ref in mk.findall("object_ref")}
            for old_ref in list(mk):
                mk.remove(old_ref)

            ref_id = 0
            for tid, z_idx in z_order:
                if tid not in parts:
                    continue
                if tid in fruit_set:
                    key_ref = str(idx)
                elif tid in existing_refs:
                    key_ref = existing_refs[tid]
                else:
                    continue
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

        print(f"  - Solo frutas en '{anim_name}': {n_fruits} fruta(s), {len(times)} keyframes")
        return

    # =========================================================================
    # MODO COMPLETO: anima ramas y flores por viento, luego acopla las frutas
    # =========================================================================
    n_keys = cfg["num_keyframes"]
    times = [round(i * length_ms / n_keys) for i in range(n_keys)]
    anim.attrib["length"] = str(length_ms)

    for tid, p in parts.items():
        tl = p["elem"]
        base = p["base"]
        kind = p["kind"]

        if kind == "fruit":
            # Se procesan después de haber generado las ramas
            continue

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

        write_timeline_frames(tl, base, frames)

    # Ahora que las ramas tienen sus nuevos keyframes, acoplamos las frutas
    n_fruits = animate_fruits_attached(
        anim, parts, times, length_ms, y_min, y_span, size_scale, sprite_meta, cfg, rng
    )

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

    print(f"  - Animada '{anim_name}': {len(parts)} capas ({n_fruits} frutas), {n_keys} keyframes, escala={size_scale:.2f}")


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
                "width": float(f.attrib.get("width", "128")),
                "height": float(f.attrib.get("height", "128")),
                "pivot_x": float(f.attrib.get("pivot_x", "0.0")),
                "pivot_y": float(f.attrib.get("pivot_y", "1.0")),
            }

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
            if name.endswith("_loop") or name.startswith("sway"):
                animate_single(anim, folder_names, sprite_meta, cfg, rng)
                matched += 1
        elif name == target:
            animate_single(anim, folder_names, sprite_meta, cfg, rng)
            matched += 1

    if matched == 0:
        avail = [a.attrib.get("name", "") for a in animations]
        raise RuntimeError(f"No se encontró la animación '{target}'. Disponibles: {avail}")

    indent_xml(root)
    tree.write(output_path, encoding="UTF-8", xml_declaration=True)
    print(f"Guardado en: {output_path}")


def main():
    parser = argparse.ArgumentParser(description="Animador de viento y frutas estilo DST para .scml de árboles")
    parser.add_argument("input", type=Path, help="Archivo .scml de entrada")
    parser.add_argument("-o", "--output", type=Path, default=None, help="Archivo .scml de salida")
    parser.add_argument("--anim", type=str, default=CONFIG["target_anim"], help="Nombre de animación o 'all' para todas las *_loop / sway*")
    parser.add_argument("--only-fruits", action="store_true", help="Anima solo las frutas sin tocar ramas ni flores existentes")
    parser.add_argument("--seed", type=int, default=CONFIG["seed"], help="Semilla aleatoria")
    parser.add_argument("--length", type=int, default=None, help="Sobrescribir duración del bucle (ms)")
    parser.add_argument("--keys", type=int, default=CONFIG["num_keyframes"], help="Número de keyframes")
    parser.add_argument("--wind", type=float, default=CONFIG["wind_sway_x"], help="Fuerza base del viento en X (px)")
    args = parser.parse_args()

    cfg = dict(CONFIG)
    cfg["target_anim"] = args.anim
    cfg["only_fruits"] = args.only_fruits or cfg["only_fruits"]
    cfg["seed"] = args.seed
    cfg["length_ms"] = args.length
    cfg["num_keyframes"] = args.keys
    cfg["wind_sway_x"] = args.wind

    out = args.output or args.input.with_name(args.input.stem + "_natural.scml")
    process_scml(args.input, out, cfg)


if __name__ == "__main__":
    main()
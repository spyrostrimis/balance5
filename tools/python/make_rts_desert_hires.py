"""3x Sharp Detailed art for RTS Mission 1 - Desert and the shared desert kit (planet skin "Desert 3x Sharp").

Same reason and method as tools/python/make_rts_forest_3_hires.py (Forest 3 Argon, chosen 2026-12-03):
the 2x Detailed paintings are enlarged about 1.08x on a 1080p screen at Command zoom, which softens them.
Here the desert's own pipelines are rerun at 3 texture pixels per world pixel:
  - make_rts_reusable_2_carbon.py  Carbon's rocks, cliff oasis, Orichalcum outcrop, outpost, plaza, scrub,
                                   sand tile and the road's stonework
  - make_rts_reusable_4.py         the oasis kit, tree, crystals and pebbles
  - make_desert_kit_hq.py          the steep Blue Field HQ
Their "save pair" functions are patched to keep the Detailed image at 2x and at 3x in memory (nothing
is written into the existing art folders). Each 3x painting is laid onto today's piece by detail
transfer, so later edits survive, then lightly sharpened. Pieces the pipelines no longer reproduce,
and the small road joins, are enlarged offline with Lanczos and sharpened. Dune and hill relief maps
are left alone: the dune shader lights them, and their colour comes from the sand tile.

Writes assets/textures/rts/desert_3x_sharp/<piece>_hd.png. Run:
    C:/Python312/python.exe tools/python/make_rts_desert_hires.py
"""

from __future__ import annotations

import math
import re
import shutil
import sys
import tempfile
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_rts_reusable_2_carbon as carbon  # noqa: E402
import make_rts_reusable_4 as r4  # noqa: E402
import make_desert_kit_hq as hq  # noqa: E402
import make_rts_forest_3_hires as fh  # noqa: E402  (transfer, sharpen, likeness checks)

ROOT = Path(__file__).resolve().parents[2]
PIECES = ROOT / "scenes/rts/desert_kit/pieces"
OUT = ROOT / "assets/textures/rts/desert_3x_sharp"
SCALE = 3
MATCH = 0.9  # fine-detail likeness needed before the source's detail is laid on (as in the forest)

_captured: dict[str, np.ndarray] = {}
_orig_resize = carbon.resize_premult


def _patch(s: int) -> None:
    """Make the pipelines keep their Detailed images at s texture px per world px, in memory."""
    _captured.clear()
    k = s / 2.0

    def carbon_pair(name, src_rgba, world_wh, skirt_hd=4, sharp_pix=0.35, alpha_cut=84):
        ww, wh = world_wh
        img = _orig_resize(src_rgba, (ww * s, wh * s), sharpen=0.18)
        if skirt_hd > 0:
            img = carbon.add_sand_skirt(img, skirt_px=max(1, round(skirt_hd * k)), strength=0.26)
        _captured[name] = img

    def r4_pair(name, src_rgba, world_wh, skirt_hd=0, sharp_hd=0.16, sharp_pix=0.32, alpha_cut=86, outline_pix=False):
        ww, wh = world_wh
        img = _orig_resize(src_rgba, (ww * s, wh * s), sharpen=sharp_hd)
        if skirt_hd > 0:
            img = carbon.add_sand_skirt(img, skirt_px=max(1, round(skirt_hd * k)), strength=0.28)
        _captured[name] = img

    carbon.save_piece_pair = carbon_pair
    r4.save_r4_pair = r4_pair
    for m in (carbon, r4):
        m.save_png = lambda arr, path: None  # never touch the committed art


def sand_tile(n: int) -> np.ndarray:
    """make_rts_reusable_2_carbon.build_ground_and_road's sand tile at n x n (512 there)."""
    src = np.array(Image.open(carbon.SRC_RTS / "sand.png").convert("RGB"), dtype=np.float32)
    s = cv2.resize(src, (n, n), interpolation=cv2.INTER_AREA)
    shift = np.roll(np.roll(s, n // 2, axis=0), n // 2, axis=1)
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    w = np.clip((0.5 - 0.5 * np.cos(2 * math.pi * xx / n)) * (0.5 - 0.5 * np.cos(2 * math.pi * yy / n)) * 1.35, 0, 1)[..., None]
    seamless = s * w + shift * (1 - w)
    mean = seamless.mean(axis=(0, 1), keepdims=True)
    rgb = np.clip((seamless - mean) * 1.12 + carbon.SAND_REF_RGB[None, None, :], 0, 255).astype(np.uint8)
    return np.dstack([rgb, np.full((n, n), 255, np.uint8)])


def road_stone(rw: int, rh: int) -> np.ndarray:
    """The road strip's stonework (before its rim stones and edge alpha) at rw x rh (256 x 96 there)."""
    plaza = np.array(Image.open(carbon.SRC_CARBON / "05_road_and_outpost.png").convert("RGB"), dtype=np.float32)
    r = cv2.resize(plaza[290:600, 960:1540], (rw, rh), interpolation=cv2.INTER_AREA)
    ux = (0.5 - 0.5 * np.cos(2 * math.pi * np.arange(rw, dtype=np.float32) / rw))[None, :, None]
    r = r * ux + np.roll(r, rw // 2, axis=1) * (1 - ux)
    r = np.clip(r + 0.42 * (r - cv2.GaussianBlur(r, (0, 0), rw / 256.0)), 0, 255)
    return np.dstack([r.astype(np.uint8), np.full((rh, rw), 255, np.uint8)])


def pipeline_art(s: int) -> dict[str, np.ndarray]:
    _patch(s)
    carbon.build_terrain_pieces()
    r4.build_oasis_and_hq()
    r4.build_crystal_and_road_kit()
    with tempfile.TemporaryDirectory() as tmp:  # make_desert_kit_hq rewrites its piece scene: give it a copy
        hq.PIECE = Path(tmp) / "blue_field_hq.tscn"
        shutil.copy2(PIECES / "blue_field_hq.tscn", hq.PIECE)
        hq.main()
    art = dict(_captured)
    art["sand_tile"] = sand_tile(256 * s)
    art["road_strip"] = road_stone(128 * s, 48 * s)
    return art


def kit_textures() -> dict[str, Path]:
    """piece id -> the Detailed painting the kit draws today (its override, else desert_kit/, else carbon/)."""
    out: dict[str, Path] = {}
    for scene in sorted(PIECES.glob("*.tscn")):
        text = scene.read_text(encoding="utf-8")
        if 'layer_role = "dune"' in text:
            continue
        m = re.search(r'piece_id = "([^"]+)"', text)
        pid = m.group(1) if m else "rock_mesa"  # the piece script's default id
        hd = re.search(r'path="res://(assets/[^"]*_hd\.png)"', text)
        path = ROOT / hd.group(1) if hd else ROOT / f"assets/textures/rts/desert_kit/{pid}_hd.png"
        if path.exists():
            out[pid] = path
    for key in ("sand_tile", "road_strip"):
        out[key] = ROOT / f"assets/textures/rts/carbon/{key}_hd.png"
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    a2, a3 = pipeline_art(2), pipeline_art(SCALE)
    rows = []
    for pid, path in sorted(kit_textures().items()):
        im = Image.open(path)
        opaque = im.mode == "RGB"
        p2 = np.asarray(im.convert("RGBA"))
        h, w = p2.shape[:2]
        size3 = (round(w * SCALE / 2), round(h * SCALE / 2))
        how = "enlarged"
        if pid in a2 and a2[pid].shape[:2] == p2.shape[:2]:
            score = fh._detail_ncc(p2, a2[pid])
            how = f"enlarged (source {score:.2f})"
            s3 = a3[pid]
            if s3.shape[1::-1] != size3:
                s3 = np.asarray(Image.fromarray(s3).resize(size3, Image.LANCZOS))
            if score > MATCH:
                out = fh.transfer(p2, a2[pid], s3)
                how = f"pipeline {score:.2f}"
        elif pid in a2:
            how = f"enlarged (size {a2[pid].shape[1]}x{a2[pid].shape[0]} != {w}x{h})"
        if how.startswith("enlarged"):
            out = np.clip(fh.enlarge(p2, size3), 0, 255).round().astype(np.uint8)
        out = fh.sharpen(out)
        Image.fromarray(out[..., :3] if opaque else out).save(OUT / f"{pid}_hd.png")
        rows.append((pid, path.parent.name, f"{w}x{h}", f"{size3[0]}x{size3[1]}", how))
    print(f"{'piece':20s} {'from':11s} {'2x':>9s} {'3x':>9s}  source")
    for r in rows:
        print(f"{r[0]:20s} {r[1]:11s} {r[2]:>9s} {r[3]:>9s}  {r[4]}")


if __name__ == "__main__":
    main()

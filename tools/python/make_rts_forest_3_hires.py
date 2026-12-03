"""Hi-res A/B art for RTS Mission 1 - Forest 3 Argon (the "Detailed looks blurry" test).

The Detailed (HD) paintings are 2 texture pixels per world pixel, but at 1920x1080 Command zoom one
world pixel covers about 2.1 screen pixels, so Godot enlarges every painting slightly with linear
filtering, which smears its finest detail. This script rebuilds every Argon painting it can trace
back to a ChatGPT source at 3 texture pixels per world pixel, so Godot shrinks it instead.

Two planet skins (P in game), each falling back to assets/textures/rts/forest_3_argon/ for anything
it does not hold (units, buildings, Pixel art):
  assets/textures/rts/forest_3_argon_3x/        3x from the sources (no sharpening)
  assets/textures/rts/forest_3_argon_3x_sharp/  the same plus a light unsharp mask

Detail transfer keeps every colour edit, marker stone and shadow of the current 2x painting:
    out = enlarge(current_2x) + (source_at_3x - enlarge(source_at_2x))
When the current painting is exactly the pipeline's 2x output, out is exactly the source at 3x.
Paintings with no traceable source (procedural relief, stand-ins) are enlarged offline with Lanczos.

Run:
    C:/Python312/python.exe tools/python/make_rts_forest_3_hires.py
"""

from __future__ import annotations

import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_forest_kit as fk  # noqa: E402
import make_rts_forest_3 as f3  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ARGON = ROOT / "assets/textures/rts/forest_3_argon"
OUT_3X = ROOT / "assets/textures/rts/forest_3_argon_3x"
OUT_SHARP = ROOT / "assets/textures/rts/forest_3_argon_3x_sharp"
SCALE = 3  # texture pixels per world pixel (the current Detailed art is 2)
# Unsharp mask for the _sharp skin (at 3x): small radius so only the paint's fine detail is lifted.
SHARP_RADIUS = 1.1
SHARP_PERCENT = 70
SHARP_THRESHOLD = 2
# Not terrain paintings: units, portraits, buildings (Desert's 2x art) and the knoll relief map.
# A source counts as the painting's own when their brightness patterns correlate this well; below
# it, adding the source's detail would print a misaligned ghost, so the painting is only enlarged.
MATCH = 0.9
SKIP_PREFIXES = ("blue_", "red_", "portrait_", "outpost_pad", "orichalcum_outcrop", "meadow_knoll")

_orig_fit = fk.fit
_orig_resize_to = fk.resize_to
_orig_strip = fk.strip_from_painting


def _at(s: int):
    """Patch the forest pipelines to write paintings at s texture pixels per world pixel."""
    k = s / 2.0
    fk.fit = lambda crop, size: _orig_fit(crop, (round(size[0] * k), round(size[1] * k)))
    fk.resize_to = lambda crop, world: np.asarray(Image.fromarray(crop).resize(
        (max(2, round(world[0] * s)), max(2, round(world[1] * s))), Image.LANCZOS))
    fk.strip_from_painting = lambda path, height: _orig_strip(path, round(height * k))


def destripe(src: Path, n: int) -> np.ndarray:
    """make_rts_forest_3.destripe_and_enrich_grass at an n x n tile (its numbers are for 1024)."""
    k = n / 1024.0
    raw = np.asarray(Image.open(src).convert("RGBA"))
    g = fk.seamless(raw, (0, 1), frac=0.12)
    g = np.asarray(Image.fromarray(g).resize((n, n), Image.LANCZOS)).astype(np.float32)
    rgb = g[..., :3]
    low = cv2.GaussianBlur(rgb, (0, 0), 42.0 * k)
    fine = rgb - low
    low_rot = np.roll(np.rot90(low, 1, (0, 1)), (round(384 * k), round(512 * k)), axis=(0, 1))
    low_even = 0.52 * low + 0.48 * low_rot
    mean_col = low_even.mean(axis=(0, 1), keepdims=True)
    low_tuned = (low_even - mean_col) * 0.65 + np.array([[[106.0, 134.0, 34.0]]], np.float32)
    out = np.zeros((n, n, 4), np.uint8)
    out[..., :3] = np.clip(low_tuned + fine * 1.08, 0, 255).astype(np.uint8)
    out[..., 3] = 255
    return out


def _sheet(name: str) -> np.ndarray:
    a = np.asarray(Image.open(f3.SRC_FOREST_3 / name).convert("RGBA")).copy()
    if a[..., 3].min() > 128:  # opaque sheet: key out the corner colour (as build_rts_forest_3.gd)
        bg = np.mean([a[2, 2, :3], a[2, -3, :3], a[-3, 2, :3], a[-3, -3, :3]], axis=0).astype(np.float32)
        d = np.linalg.norm(a[..., :3].astype(np.float32) - bg, axis=2) / 255.0
        a[..., 3] = (np.clip((d - 0.05) / 0.12, 0, 1) * 255).astype(np.uint8)
    return a


def _tight(a: np.ndarray) -> np.ndarray:
    ys, xs = np.nonzero(a[..., 3] > 10)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def crop_and_fit(a: np.ndarray, x0: int, y0: int, x1: int, y1: int, size: tuple[int, int]) -> np.ndarray:
    """build_rts_forest_3.gd's _crop_and_fit: tight crop of a region, fitted and centred."""
    t = _tight(a[y0:y1, x0:x1])
    k = min(size[0] / t.shape[1], size[1] / t.shape[0])
    rw, rh = max(1, round(t.shape[1] * k)), max(1, round(t.shape[0] * k))
    im = Image.fromarray(t).resize((rw, rh), Image.LANCZOS)
    canvas = Image.new("RGBA", size, (0, 0, 0, 0))
    canvas.paste(im, ((size[0] - rw) // 2, (size[1] - rh) // 2))
    return np.asarray(canvas)


def periodic(a: np.ndarray, band: int) -> np.ndarray:
    """build_rts_forest_3.gd's _make_periodic_tile."""
    out = a.astype(np.float32)
    d = np.arange(band, dtype=np.float32)
    t = np.clip(d / band, 0, 1)
    wgt = 0.5 * (1.0 - t * t * (3 - 2 * t))
    for axis in (1, 0):
        src = out.copy()
        n = src.shape[axis]
        near = np.take(src, np.arange(band), axis=axis)
        far = np.take(src, n - 1 - np.arange(band), axis=axis)
        shape = [1, 1, 1]
        shape[axis] = band
        w = wgt.reshape(shape)
        idx = [slice(None)] * 3
        idx[axis] = slice(0, band)
        out[tuple(idx)] = near + (far - near) * w
        idx[axis] = n - 1 - np.arange(band)
        out[tuple(idx)] = far + (near - far) * w
    return np.clip(out, 0, 255).astype(np.uint8)


def godot_built(s: int) -> dict[str, np.ndarray]:
    """The paintings build_rts_forest_3.gd cut by fixed regions, at s texture px per world px
    (their pixel edits are left out: only the source's fine detail is used from these)."""
    k = s / 2.0
    sz = lambda w, h: (round(w * k), round(h * k))  # noqa: E731
    art: dict[str, np.ndarray] = {}
    grass = f3.SRC_FOREST_3 / "grass_meadow_tile.png"
    if grass.exists():
        n = round(1024 * k)
        g = np.asarray(Image.open(grass).convert("RGBA").resize((n, n), Image.LANCZOS))
        art["sand_tile"] = periodic(g, round(120 * k))
    if (f3.SRC_FOREST_3 / "clearing_and_road_joins.png").exists():
        a = _sheet("clearing_and_road_joins.png")
        H, W = a.shape[:2]
        plaza = a.copy()
        for y in range(H):
            plaza[y, int(W * (0.632 if y < H * 0.685 else 0.602)):, 3] = 0
        art["dirt_clearing_plaza"] = np.asarray(Image.fromarray(_tight(plaza)).resize(sz(800, 576), Image.LANCZOS))
        art["dirt_road_join"] = crop_and_fit(a, int(W * 0.633), 0, W, int(H * 0.61), sz(224, 168))
        art["dirt_road_end"] = crop_and_fit(a, int(W * 0.602), int(H * 0.66), W, H, sz(224, 112))
    if (f3.SRC_FOREST_3 / "gravel_base_and_quarry.png").exists():
        a = _sheet("gravel_base_and_quarry.png")
        H, W = a.shape[:2]
        art["gravel_pad_base"] = crop_and_fit(a, 0, 0, int(W * 0.49), H, sz(576, 448))
        art["gravel_field"] = crop_and_fit(a, int(W * 0.49), 0, W, H, sz(576, 416))
    return art


def pipeline_art(s: int) -> dict[str, np.ndarray]:
    """The pipeline's paintings (from the ChatGPT sources only) at s texture px per world px."""
    _at(s)
    art: dict[str, np.ndarray] = {}
    for name, (rule, ids) in fk.SHEETS.items():
        if (fk.SRC / name).exists():
            art.update(fk.cut_sheet(name, rule, ids))
    if (fk.SRC / "river_crossings.png").exists():
        art.update(fk.crossings(fk.SRC / "river_crossings.png"))
    if (fk.SRC / "dirt_road_strip.png").exists():
        art["road_strip"] = fk.strip_from_painting(fk.SRC / "dirt_road_strip.png", 96)
    if (fk.SRC / "river_strip.png").exists():
        art["river"] = fk.strip_from_painting(fk.SRC / "river_strip.png", fk.RIVER_WIDTH * 2)
    for cid in fk.CLUSTERS:
        if cid in art:
            art[cid] = f3.enhance_tree_cluster(art[cid])
    grass = f3.SRC_FOREST_3 / "grass_meadow_tile.png"
    if not grass.exists():
        grass = f3.SRC_FOREST_KIT / "grass_tile.png"
    art["sand_tile"] = destripe(grass, 512 * s)
    clear = f3.SRC_FOREST_3 / "clearing_and_road_joins.png"
    if clear.exists():
        comps = sorted(fk.components(clear), key=lambda c: -c[1][2] * c[1][3])
        art["dirt_clearing_plaza"] = fk.fit(comps[0][0], (800, 576))
        if len(comps) >= 2:
            art["dirt_road_join"] = fk.fit(comps[1][0], (224, 168))
    bushes = f3.SRC_FOREST_3 / "meadow_bushes_and_shrubs.png"
    if bushes.exists():
        comps = sorted(fk.components(bushes), key=lambda c: c[1][0] + c[1][1] * 2)
        art["meadow_bush_large"] = fk.fit(comps[0][0], (112, 96))
        art["flowering_shrub"] = fk.fit(comps[1][0], (104, 88))
    gravel = f3.SRC_FOREST_3 / "gravel_base_and_quarry.png"
    if gravel.exists():
        comps = sorted(fk.components(gravel), key=lambda c: c[1][0])
        for pid, comp in zip(("gravel_pad_base", "gravel_field"), comps[:2]):
            w, h = fk.SIZES[pid]
            art[pid] = fk.fit(comp[0], (w * 2, h * 2))
    _at(2)
    return art


def all_components() -> list[np.ndarray]:
    out = []
    for d in (fk.SRC, f3.SRC_FOREST_3):
        for sheet in sorted(d.glob("*.png")):
            if "tile" in sheet.stem or "strip" in sheet.stem:
                continue
            out += [c[0] for c in fk.components(sheet)]
    return out


def _gray(a: np.ndarray) -> np.ndarray:
    return a[..., :3].astype(np.float32) @ np.array([0.299, 0.587, 0.114], np.float32)


def _ncc(p: np.ndarray, q: np.ndarray) -> float:
    """Likeness of two same-size paintings: correlation of brightness where either is opaque."""
    m = (p[..., 3] > 64) | (q[..., 3] > 64)
    if m.sum() < 16:
        return -1.0
    a, b = _gray(p)[m], _gray(q)[m]
    a = a * (p[..., 3][m] / 255.0)
    b = b * (q[..., 3][m] / 255.0)
    a, b = a - a.mean(), b - b.mean()
    return float((a * b).sum() / max(1e-6, np.sqrt((a * a).sum() * (b * b).sum())))


def _detail_ncc(p: np.ndarray, q: np.ndarray) -> float:
    """Likeness of the fine detail only (brightness minus its blur), where both are opaque: this is
    what the transfer adds, so it must line up even if colours or lighting were edited."""
    m = (p[..., 3] > 200) & (q[..., 3] > 200)
    if m.sum() < 16:
        return -1.0
    a = (_gray(p) - cv2.GaussianBlur(_gray(p), (0, 0), 3.0))[m]
    b = (_gray(q) - cv2.GaussianBlur(_gray(q), (0, 0), 3.0))[m]
    return float((a * b).sum() / max(1e-6, np.sqrt((a * a).sum() * (b * b).sum())))


def match_component(p2: np.ndarray, comps: list[np.ndarray]) -> tuple[float, np.ndarray, np.ndarray] | None:
    """Find the source cut-out a painting was made from (fitted or stretched, maybe mirrored)."""
    h, w = p2.shape[:2]
    best = None
    for c in comps:
        ar_c, ar_p = c.shape[1] / c.shape[0], w / h
        if abs(np.log(ar_c / ar_p)) > 0.6:
            continue
        for flip in (False, True):
            cc = c[:, ::-1].copy() if flip else c
            for mode in ("fit", "stretch"):
                if mode == "fit":
                    s2 = _orig_fit(cc, (w, h))
                    s3 = _orig_fit(cc, (w * SCALE // 2, h * SCALE // 2))
                else:
                    s2 = np.asarray(Image.fromarray(cc).resize((w, h), Image.LANCZOS))
                    s3 = np.asarray(Image.fromarray(cc).resize((w * SCALE // 2, h * SCALE // 2), Image.LANCZOS))
                score = _ncc(p2, s2)
                if score > 0.8:
                    score = _detail_ncc(p2, s2)
                if best is None or score > best[0]:
                    best = (score, s2, s3)
    return best


def enlarge(a: np.ndarray, size: tuple[int, int]) -> np.ndarray:
    return np.asarray(Image.fromarray(a).resize(size, Image.LANCZOS)).astype(np.float32)


def transfer(p2: np.ndarray, s2: np.ndarray, s3: np.ndarray) -> np.ndarray:
    size = (s3.shape[1], s3.shape[0])
    base = enlarge(p2, size)
    detail = s3.astype(np.float32) - enlarge(s2, size)
    if base.shape[2] == 4:
        # Only where the current painting is visible: where an edit faded the source out, its old
        # edge must not come back as a faint line.
        detail *= np.clip(base[..., 3:4] / 255.0, 0.0, 1.0)
    out = base + detail
    return np.clip(out, 0, 255).round().astype(np.uint8)


def sharpen(a: np.ndarray) -> np.ndarray:
    """Unsharp mask on colour only. Transparent pixels first take their neighbours' colour, so the
    painting's edge does not pick up a dark halo from the black behind it."""
    rgb = a[..., :3].astype(np.float32)
    alpha = a[..., 3].astype(np.float32) / 255.0 if a.shape[2] == 4 else np.ones(a.shape[:2], np.float32)
    wsum = cv2.GaussianBlur(alpha, (0, 0), 3.0)[..., None]
    bled = cv2.GaussianBlur(rgb * alpha[..., None], (0, 0), 3.0) / np.maximum(wsum, 1e-4)
    rgb = rgb * alpha[..., None] + bled * (1.0 - alpha[..., None])
    im = Image.fromarray(np.clip(rgb, 0, 255).round().astype(np.uint8))
    im = im.filter(ImageFilter.UnsharpMask(SHARP_RADIUS, SHARP_PERCENT, SHARP_THRESHOLD))
    out = a.copy()
    out[..., :3] = np.asarray(im)
    return out


def main() -> None:
    OUT_3X.mkdir(parents=True, exist_ok=True)
    OUT_SHARP.mkdir(parents=True, exist_ok=True)
    s2_art, s3_art = pipeline_art(2), pipeline_art(SCALE)
    g2_art, g3_art = godot_built(2), godot_built(SCALE)
    comps = all_components()
    rows = []
    for path in sorted(ARGON.glob("*_hd.png")):
        pid = path.stem[:-3]
        if pid.startswith(SKIP_PREFIXES):
            continue
        im = Image.open(path)
        opaque = im.mode == "RGB"
        p2 = np.asarray(im.convert("RGBA"))
        h, w = p2.shape[:2]
        size3 = (w * SCALE // 2, h * SCALE // 2)
        how, diff = "enlarged only", None
        s2 = s3 = None
        score = -1.0
        for label, a2, a3 in (("pipeline", s2_art, s3_art), ("godot regions", g2_art, g3_art)):
            if pid in a2 and a2[pid].shape[:2] == p2.shape[:2]:
                sc = _detail_ncc(p2, a2[pid])
                if sc > max(score, MATCH):
                    s2, s3 = a2[pid], a3[pid]
                    how = f"{label} {sc:.2f}"
                score = max(score, sc)
        if s2 is None and not opaque:
            m = match_component(p2, comps)
            if m is not None and m[0] > MATCH:
                _, s2, s3 = m
                how = f"matched {m[0]:.2f}"
            elif m is not None:
                score = max(score, m[0])
        if s2 is None:
            how = f"enlarged (best {score:.2f})"
        if s3 is not None and s3.shape[1::-1] != size3 and max(abs(s3.shape[1] - size3[0]), abs(s3.shape[0] - size3[1])) <= 2:
            s3 = np.asarray(Image.fromarray(s3).resize(size3, Image.LANCZOS))  # strip rounding
        if s2 is not None and s3.shape[1::-1] == size3:
            diff = float(np.abs(p2[..., :3].astype(int) - s2[..., :3].astype(int))[p2[..., 3] > 128].mean())
            out = transfer(p2, s2, s3)
        else:
            out = np.clip(enlarge(p2, size3), 0, 255).round().astype(np.uint8)
        for dst, img in ((OUT_3X, out), (OUT_SHARP, sharpen(out))):
            Image.fromarray(img[..., :3] if opaque else img).save(dst / f"{pid}_hd.png")
        rows.append((pid, f"{w}x{h}", f"{size3[0]}x{size3[1]}", how, "-" if diff is None else f"{diff:.1f}"))
    print(f"{'piece':22s} {'2x':>9s} {'3x':>9s}  source            mean |current-source| (0-255)")
    for r in rows:
        print(f"{r[0]:22s} {r[1]:>9s} {r[2]:>9s}  {r[3]:22s} {r[4]}")


if __name__ == "__main__":
    main()

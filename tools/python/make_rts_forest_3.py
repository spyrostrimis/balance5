"""Build the art and kit extensions for RTS Mission 1 - Forest 3 Argon.

1. Keeps and enhances the best paintings from assets/source_inputs/forest_kit/ (tree clusters,
   single trees, red maple, verge, river strip, ford & bridge, mossy rocks, logs, dirt road,
   clearings, gravel pads, and grass tile).
2. Automatically ingests any new ChatGPT paintings placed in assets/source_inputs/rts_forest_3/
   (see assets/source_inputs/rts_forest_3/PROMPTS.md).
3. Generates high-contrast, popped-colour unit sprite sheets and portraits in
   assets/textures/rts/forest_3_argon/ from RTS Mission 1 - Desert's units, matching the vivid
   royal sapphire blue of Blue's Field Headquarters banner/flag and vivid scarlet-crimson for Red
   so units pop out unmistakably against green meadow grass and ochre dirt at Command zoom.
4. Adds the reference goal's dotted ring of pale marker stones around the central Orichalcum dirt
   clearing, de-stripes the meadow grass tile, bakes dark understory depth under tree clusters,
   and creates reusable forest kit pieces (dirt_road_join, meadow_bush_large, flowering_shrub,
   meadow_knoll) in scenes/rts/forest_kit/pieces/.

Run:
    python3 tools/python/make_rts_forest_3.py
"""

from __future__ import annotations

import colorsys
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

import make_forest_kit as fk

ROOT = Path(__file__).resolve().parents[2]
SRC_FOREST_KIT = ROOT / "assets/source_inputs/forest_kit"
SRC_FOREST_3 = ROOT / "assets/source_inputs/rts_forest_3"
OUT_FOREST_KIT = ROOT / "assets/textures/rts/forest_kit"
OUT_FOREST_3 = ROOT / "assets/textures/rts/forest_3_argon"
DESERT_KIT_TEX = ROOT / "assets/textures/rts/desert_kit"
CARBON_TEX = ROOT / "assets/textures/rts/carbon"
REUSABLE_4_TEX = ROOT / "assets/textures/rts/reusable_4"
FOREST_PIECES_DIR = ROOT / "scenes/rts/forest_kit/pieces"


def stage_refs() -> None:
    """Copy reference crops into assets/source_inputs/rts_forest_3/refs/ for self-contained prompts."""
    src_refs = SRC_FOREST_KIT / "refs"
    dst_refs = SRC_FOREST_3 / "refs"
    dst_refs.mkdir(parents=True, exist_ok=True)
    if src_refs.exists():
        for f in src_refs.iterdir():
            if f.is_file():
                dst = dst_refs / f.name
                if not dst.exists():
                    shutil.copy2(f, dst)


def _smoothstep(edge0: float, edge1: float, x: np.ndarray | float) -> np.ndarray | float:
    t = np.clip((x - edge0) / max(1e-6, edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _rgb_to_hsv_array(rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Vectorized RGB (0..255 float) -> HSV (0..1 float)."""
    r, g, b = rgb[..., 0] / 255.0, rgb[..., 1] / 255.0, rgb[..., 2] / 255.0
    maxc = np.maximum(np.maximum(r, g), b)
    minc = np.minimum(np.minimum(r, g), b)
    v = maxc
    deltac = maxc - minc
    s = np.where(maxc > 1e-6, deltac / np.maximum(maxc, 1e-6), 0.0)
    h = np.zeros_like(v)
    mask = deltac > 1e-6
    r_eq = mask & (r == maxc)
    g_eq = mask & (g == maxc) & ~r_eq
    b_eq = mask & ~r_eq & ~g_eq
    h[r_eq] = ((g[r_eq] - b[r_eq]) / deltac[r_eq]) % 6.0
    h[g_eq] = ((b[g_eq] - r[g_eq]) / deltac[g_eq]) + 2.0
    h[b_eq] = ((r[b_eq] - g[b_eq]) / deltac[b_eq]) + 4.0
    h = (h / 6.0) % 1.0
    return h, s, v


def _hsv_to_rgb_array(h: np.ndarray, s: np.ndarray, v: np.ndarray) -> np.ndarray:
    """Vectorized HSV (0..1 float) -> RGB (0..255 uint8)."""
    h = (h % 1.0) * 6.0
    i = np.floor(h).astype(np.int32)
    f = h - i
    p = v * (1.0 - s)
    q = v * (1.0 - s * f)
    t = v * (1.0 - s * (1.0 - f))
    i_mod = i % 6
    r = np.select([i_mod == 0, i_mod == 1, i_mod == 2, i_mod == 3, i_mod == 4, i_mod == 5], [v, q, p, p, t, v])
    g = np.select([i_mod == 0, i_mod == 1, i_mod == 2, i_mod == 3, i_mod == 4, i_mod == 5], [t, v, v, q, p, p])
    b = np.select([i_mod == 0, i_mod == 1, i_mod == 2, i_mod == 3, i_mod == 4, i_mod == 5], [p, p, t, v, v, q])
    return np.clip(np.dstack([r, g, b]) * 255.0 + 0.5, 0, 255).astype(np.uint8)


def pop_blue_unit_image(im: Image.Image, is_commander: bool = False, is_tank: bool = False) -> Image.Image:
    """Make Blue units pop with the vivid royal sapphire blue of Blue's Field HQ banner (#1258F2 / #3690FF)."""
    rgba = np.asarray(im.convert("RGBA")).copy()
    h, s, v = _rgb_to_hsv_array(rgba[..., :3].astype(np.float32))
    alpha = rgba[..., 3] > 0

    # Distance to cobalt/blue hue range (centre ~0.605 = 218 deg, matching Blue Field HQ banner)
    hue_dist = np.minimum(np.abs(h - 0.605), 1.0 - np.abs(h - 0.605))
    hue_w = 1.0 - _smoothstep(0.055, 0.115, hue_dist)
    sat_w = _smoothstep(0.16, 0.36, s)
    # Keep dark 1px outlines dark so figures stay crisp on bright grass
    val_w = _smoothstep(0.14, 0.28, v)
    w = hue_w * sat_w * val_w * alpha.astype(np.float32)

    # Pull hue tightly into the HQ banner's electric royal sapphire (0.603)
    nh = np.where(w > 0, h + (0.603 - h) * 0.72 * w, h)
    # Strong saturation & value pop so blue armour gleams like the HQ banner
    sat_gain = 1.52 if is_tank else 1.42
    sat_lift = 0.22 if is_tank else 0.18
    val_gain = 1.32 if is_tank else 1.36
    val_lift = 0.10 if is_tank else 0.15
    ns = np.clip(s * (1.0 + (sat_gain - 1.0) * w) + sat_lift * w, 0.0, 0.98)
    nv = np.clip(v * (1.0 + (val_gain - 1.0) * w) + val_lift * w, 0.0, 1.0)

    if is_commander:
        # Brighten the Blue Commander's warm ivory scarf so she stands out from her squads
        scarf_w = (1.0 - _smoothstep(0.12, 0.32, s)) * _smoothstep(0.52, 0.72, v) * alpha.astype(np.float32)
        nv = np.clip(nv + 0.12 * scarf_w, 0.0, 1.0)
        ns = np.clip(ns * (1.0 - 0.25 * scarf_w), 0.0, 1.0)

    rgba[..., :3] = _hsv_to_rgb_array(nh, ns, nv)
    return Image.fromarray(rgba)


def pop_red_unit_image(im: Image.Image, is_tank: bool = False) -> Image.Image:
    """Make Red units pop with vivid scarlet-crimson (#EA2020 / #FF4A36) instead of dark maroon."""
    rgba = np.asarray(im.convert("RGBA")).copy()
    h, s, v = _rgb_to_hsv_array(rgba[..., :3].astype(np.float32))
    alpha = rgba[..., 3] > 0

    # Distance to red hue (wrapping around 0.0 / 1.0)
    hue_dist = np.minimum(np.abs(h - 0.012), 1.0 - np.abs(h - 0.012))
    hue_w = 1.0 - _smoothstep(0.055, 0.115, hue_dist)
    sat_w = _smoothstep(0.20, 0.42, s)
    # Protect the dark 1px outline (v < 0.13) while lifting the dark maroon armour (v ~ 0.22..0.60)
    val_w = _smoothstep(0.12, 0.24, v)
    w = hue_w * sat_w * val_w * alpha.astype(np.float32)

    # Shift hue slightly toward vivid vermilion-scarlet (0.010)
    signed_h = np.where(h > 0.5, h - 1.0, h)
    nh = (signed_h + (0.010 - signed_h) * 0.70 * w) % 1.0
    sat_gain = 1.38 if is_tank else 1.44
    sat_lift = 0.16 if is_tank else 0.20
    val_gain = 1.28 if is_tank else 1.56
    val_lift = 0.08 if is_tank else 0.18
    ns = np.clip(s * (1.0 + (sat_gain - 1.0) * w) + sat_lift * w, 0.0, 0.97)
    nv = np.clip(v * (1.0 + (val_gain - 1.0) * w) + val_lift * w, 0.0, 1.0)

    rgba[..., :3] = _hsv_to_rgb_array(nh, ns, nv)
    return Image.fromarray(rgba)


def build_popped_units() -> None:
    """Write popped-colour unit sheets and portraits into assets/textures/rts/forest_3_argon/."""
    OUT_FOREST_3.mkdir(parents=True, exist_ok=True)
    for variant in ("hd", "pixel"):
        # Blue infantry & commander (from reusable_4 so it is idempotent and cleaner than double-applying)
        for key, is_cmd in (("blue_soldier", False), ("blue_commander", True)):
            src = REUSABLE_4_TEX / f"{key}_{variant}.png"
            if not src.exists():
                src = DESERT_KIT_TEX / f"{key}_{variant}.png"
            out_im = pop_blue_unit_image(Image.open(src), is_commander=is_cmd, is_tank=False)
            out_im.save(OUT_FOREST_3 / f"{key}_{variant}.png")

        # Blue tank hull & turret
        for key in ("blue_tank_hull", "blue_tank_turret"):
            src = CARBON_TEX / f"{key}_{variant}.png"
            out_im = pop_blue_unit_image(Image.open(src), is_commander=False, is_tank=True)
            out_im.save(OUT_FOREST_3 / f"{key}_{variant}.png")

        # Red infantry & commander
        for key in ("red_soldier", "red_commander"):
            src = DESERT_KIT_TEX / f"{key}_{variant}.png"
            if not src.exists():
                src = CARBON_TEX / f"{key}_{variant}.png"
            out_im = pop_red_unit_image(Image.open(src), is_tank=False)
            out_im.save(OUT_FOREST_3 / f"{key}_{variant}.png")

        # Red tank hull & turret
        for key in ("red_tank_hull", "red_tank_turret"):
            src = CARBON_TEX / f"{key}_{variant}.png"
            out_im = pop_red_unit_image(Image.open(src), is_tank=True)
            out_im.save(OUT_FOREST_3 / f"{key}_{variant}.png")

        # Portraits
        for pkey, team, is_cmd, is_tank in (
            ("portrait_blue_squad", "blue", False, False),
            ("portrait_blue_commander", "blue", True, False),
            ("portrait_blue_tank", "blue", False, True),
            ("portrait_red_squad", "red", False, False),
            ("portrait_red_commander", "red", True, False),
            ("portrait_red_tank", "red", False, True),
        ):
            src = DESERT_KIT_TEX / f"{pkey}_{variant}.png"
            if not src.exists():
                src = CARBON_TEX / f"{pkey}_{variant}.png"
            if src.exists():
                im = Image.open(src)
                out_im = (
                    pop_blue_unit_image(im, is_commander=is_cmd, is_tank=is_tank)
                    if team == "blue"
                    else pop_red_unit_image(im, is_tank=is_tank)
                )
                out_im.save(OUT_FOREST_3 / f"{pkey}_{variant}.png")

        # Copy HQ and Orichalcum portraits/buildings so detailed_art_directory has the complete set
        for shared_key in ("portrait_blue_hq", "portrait_orichalcum", "blue_field_hq", "outpost_pad", "orichalcum_outcrop"):
            src = DESERT_KIT_TEX / f"{shared_key}_{variant}.png"
            if not src.exists():
                src = CARBON_TEX / f"{shared_key}_{variant}.png"
            if src.exists():
                shutil.copy2(src, OUT_FOREST_3 / f"{shared_key}_{variant}.png")


def destripe_and_enrich_grass(src_path: Path) -> np.ndarray:
    """Remove diagonal yellow striping from grass_tile.png while keeping fine painted blades."""
    raw = np.asarray(Image.open(src_path).convert("RGBA"))
    g = fk.seamless(raw, (0, 1), frac=0.12)
    g = np.asarray(Image.fromarray(g).resize((1024, 1024), Image.LANCZOS)).astype(np.float32)
    rgb = g[..., :3]

    # Separate macro low-frequency lighting from fine painted grass blades
    low = cv2.GaussianBlur(rgb, (0, 0), 42.0)
    fine = rgb - low

    # Cancel diagonal stripe periodicity by averaging low-frequency colour with a 90-deg rotated
    # and half-tile shifted copy, then add gentle isotropic meadow variation
    low_rot = np.roll(np.rot90(low, 1, (0, 1)), (384, 512), axis=(0, 1))
    low_even = 0.52 * low + 0.48 * low_rot
    mean_col = low_even.mean(axis=(0, 1), keepdims=True)
    # Slightly deeper lush emerald-green base so vivid Blue and Red units pop even harder
    target_mean = np.array([[[106.0, 134.0, 34.0]]], dtype=np.float32)
    low_tuned = (low_even - mean_col) * 0.65 + target_mean

    out = np.zeros((1024, 1024, 4), dtype=np.uint8)
    out[..., :3] = np.clip(low_tuned + fine * 1.08, 0, 255).astype(np.uint8)
    out[..., 3] = 255
    return out


def add_marker_stones_to_plaza(plaza_hd: np.ndarray) -> np.ndarray:
    """Add the reference goal's dotted ring of small pale marker stones around the dirt clearing."""
    out = plaza_hd.copy().astype(np.float32) / 255.0
    h, w = out.shape[:2]
    rng = np.random.default_rng(20261130)

    # Warm the central earth slightly and add subtle circular wheel/foot wear around the rock zone
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    nx = (xx - w * 0.5) / (w * 0.5)
    ny = (yy - h * 0.5) / (h * 0.5)
    r = np.sqrt(nx * nx + ny * ny)
    track_ring = np.exp(-((r - 0.54) / 0.11) ** 2)
    wear = 1.0 - 0.06 * track_ring + 0.04 * np.exp(-((r - 0.36) / 0.14) ** 2)
    out[..., 0] = np.clip(out[..., 0] * wear * 1.03, 0.0, 1.0)
    out[..., 1] = np.clip(out[..., 1] * wear * 0.99, 0.0, 1.0)
    out[..., 2] = np.clip(out[..., 2] * wear * 0.94, 0.0, 1.0)

    # Measure the clearing's actual alpha rim along 28 rays and place pale marker stones just inside it
    alpha = out[..., 3]
    num_stones = 28
    for i in range(num_stones):
        ang = (i / num_stones) * 2.0 * np.pi + rng.uniform(-0.025, 0.025)
        cos_a, sin_a = np.cos(ang), np.sin(ang)
        # Skip the exact SW and E road entry angles so stones don't block the road mouth
        deg = (np.degrees(ang) + 360.0) % 360.0
        if (112.0 <= deg <= 142.0) or (338.0 <= deg or deg <= 12.0):
            continue
        # March outward from center to find the dirt rim (alpha ~ 0.45)
        rim_d = min(w, h) * 0.43
        for d in np.linspace(min(w, h) * 0.30, min(w, h) * 0.48, 36):
            px = int(round(w * 0.5 + cos_a * d * (w / max(w, h))))
            py = int(round(h * 0.5 + sin_a * d * (h / max(w, h))))
            if 0 <= px < w and 0 <= py < h and alpha[py, px] < 0.48:
                rim_d = d - 9.0
                break
        sx = int(round(w * 0.5 + cos_a * rim_d * (w / max(w, h))))
        sy = int(round(h * 0.5 + sin_a * rim_d * (h / max(w, h))))
        sw = int(rng.integers(12, 16))
        sh = int(rng.integers(10, 14))

        # Contact shadow down-right
        s_yy, s_xx = np.mgrid[0:sh + 6, 0:sw + 6].astype(np.float32)
        sd = np.sqrt(((s_xx - (sw * 0.5 + 3.5)) / (sw * 0.52)) ** 2 + ((s_yy - (sh * 0.5 + 3.0)) / (sh * 0.52)) ** 2)
        smask = np.clip(1.0 - sd, 0.0, 1.0) * 0.45
        fk.darken_under(out, smask, sx - sw // 2, sy - sh // 2, 1.0)

        # Pale limestone marker stone lit from upper-left
        stone = fk.rock(sw, sh, rng, moss=0.08, light=1.22) / 255.0
        stone[..., :3] = np.clip(stone[..., :3] * np.array([1.14, 1.12, 1.08]) + 0.08, 0.0, 1.0)
        fk.over(out, stone, sx - sw // 2, sy - sh // 2)

    return fk.to_u8(out * 255.0)


def enhance_tree_cluster(hd: np.ndarray) -> np.ndarray:
    """Boost sunlit crown contrast and bake a soft dark forest-floor understory shadow at the base."""
    im = Image.fromarray(hd)
    rgb = ImageEnhance.Contrast(im.convert("RGB")).enhance(1.10)
    rgb = ImageEnhance.Color(rgb).enhance(1.12)
    arr = np.asarray(im).copy().astype(np.float32)
    arr[..., :3] = np.asarray(rgb).astype(np.float32)

    # Create a soft dark forest-floor understory shadow under the trunk core (lower half of canopy)
    h, w = arr.shape[:2]
    alpha = arr[..., 3] / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    lower_bias = np.clip((yy - h * 0.25) / (h * 0.65), 0.0, 1.0)
    under = cv2.GaussianBlur(alpha * lower_bias, (0, 0), min(w, h) * 0.065)
    under = np.clip(under * 0.68, 0.0, 0.55)

    # Composite original crisp canopy over the soft dark forest floor shadow (RGB: 10, 26, 14)
    bg_rgb = np.array([10.0, 26.0, 14.0], dtype=np.float32)
    out_a = alpha + under * (1.0 - alpha)
    out_rgb = (arr[..., :3] * alpha[..., None] + bg_rgb * (under * (1.0 - alpha))[..., None]) / np.maximum(out_a[..., None], 1e-5)

    res = np.zeros_like(hd)
    res[..., :3] = np.clip(out_rgb, 0, 255).astype(np.uint8)
    res[..., 3] = np.clip(out_a * 255.0, 0, 255).astype(np.uint8)
    return res


def make_dirt_road_join(road_strip_hd: np.ndarray, plaza_hd: np.ndarray) -> np.ndarray:
    """Build a flared bell-mouth dirt road junction piece (224x168 HD = 112x84 world)."""
    W, H = 224, 168
    # Sample earth texture from the clearing center so it blends seamlessly with both road and plaza
    ph, pw = plaza_hd.shape[:2]
    crop = plaza_hd[ph // 2 - H // 2 : ph // 2 + H // 2, pw // 2 - W // 2 : pw // 2 + W // 2, :3].astype(np.float32)
    # Blend in wheel-rut horizontal grain from road_strip_hd
    r_resized = np.asarray(Image.fromarray(road_strip_hd).resize((W, H), Image.LANCZOS)).astype(np.float32)
    rgb = 0.62 * crop + 0.38 * r_resized[..., :3]

    # Bell-mouth fan mask: narrow on the left (road width), flaring wide on the right (plaza side)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    u = xx / float(W - 1)  # 0 left .. 1 right
    v = (yy - H * 0.5) / (H * 0.5)  # -1 .. 1
    half_width = 0.42 + 0.46 * (u ** 1.35)
    rng = np.random.default_rng(20261131)
    noise = fk.pnoise(H, W, 1.6, rng) * 0.08
    radial = np.abs(v) / np.maximum(half_width + noise, 0.1)
    end_fade_l = _smoothstep(0.0, 0.18, u)
    end_fade_r = 1.0 - _smoothstep(0.76, 0.98, u)
    alpha = np.clip((1.0 - _smoothstep(0.72, 1.0, radial)) * end_fade_l * end_fade_r, 0.0, 1.0)

    # Ragged grass-tuft fringe along the top/bottom edges
    fringe = np.clip(1.0 - np.abs(radial - 0.78) / 0.14, 0.0, 1.0) * np.clip(fk.pnoise(H, W, 0.7, rng), 0.0, 1.0)
    grass_col = np.array([112.0, 138.0, 36.0], dtype=np.float32)
    rgb = rgb * (1.0 - 0.55 * fringe[..., None]) + grass_col * (0.55 * fringe[..., None])

    out = np.zeros((H, W, 4), dtype=np.uint8)
    out[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def make_meadow_bush(verge_hd: np.ndarray, broadleaf_hd: np.ndarray, flowering: bool = False) -> np.ndarray:
    """Create a standalone rounded meadow bush or white-and-gold flowering shrub from painted foliage."""
    W, H = (104, 88) if flowering else (112, 96)
    base = np.asarray(Image.fromarray(broadleaf_hd).resize((W, H), Image.LANCZOS)).astype(np.float32)
    # Mix in fine leafy detail from the painted forest verge
    vh, vw = verge_hd.shape[:2]
    vcrop = verge_hd[:, vw // 4 : vw // 4 + min(vw // 2, vh * 2)]
    v_res = np.asarray(Image.fromarray(vcrop).resize((W, H), Image.LANCZOS)).astype(np.float32)

    out = base.copy()
    v_alpha = (v_res[..., 3:4] / 255.0) * (base[..., 3:4] / 255.0) * 0.45
    out[..., :3] = out[..., :3] * (1.0 - v_alpha) + v_res[..., :3] * v_alpha

    if flowering:
        # Add clusters of creamy-white and golden-yellow blossoms on the sunlit upper-left crown lobes
        rng = np.random.default_rng(20261132)
        canvas = out / 255.0
        for _ in range(34):
            bx = int(rng.uniform(0.18, 0.78) * W)
            by = int(rng.uniform(0.16, 0.76) * H)
            if canvas[by, bx, 3] < 0.65:
                continue
            is_white = rng.uniform() < 0.72
            col = np.array([0.98, 0.97, 0.90]) if is_white else np.array([0.98, 0.84, 0.25])
            r = rng.uniform(1.8, 3.2)
            yy, xx = np.mgrid[0:9, 0:9].astype(np.float32)
            d = np.sqrt((xx - 4.0) ** 2 + (yy - 4.0) ** 2)
            dot = np.zeros((9, 9, 4), dtype=np.float32)
            dot[..., :3] = col
            dot[..., 3] = np.clip((r - d) * 1.4, 0.0, 1.0)
            fk.over(canvas, dot, bx - 4, by - 4)
        out = canvas * 255.0

    return np.clip(out, 0, 255).astype(np.uint8)


def make_meadow_knoll_relief() -> tuple[np.ndarray, np.ndarray]:
    """Build a signed-delta relief texture (128 = flat, >128 sunlit upper-left slope, <128 lee slope)
    for RtsCarbonPiece(layer_role='dune'), giving the forest map gentle sunlit meadow hills."""
    W, H = 512, 352  # 2x of world_size (256, 176)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - W * 0.5) / (W * 0.46)
    ny = (yy - H * 0.5) / (H * 0.46)
    r2 = nx * nx + ny * ny
    height = np.clip(1.0 - r2, 0.0, 1.0) ** 2
    gy, gx = np.gradient(height * 48.0)
    # Upper-left sunlight direction (-0.6, -0.7)
    slope = -(gx * 0.60 + gy * 0.72)
    delta = np.clip(128.0 + slope * 135.0, 92.0, 172.0)
    alpha = np.clip((1.0 - r2) * 1.8, 0.0, 1.0) ** 1.4

    hd = np.zeros((H, W, 4), dtype=np.uint8)
    for c, gain in enumerate((1.05, 1.02, 0.92)):
        hd[..., c] = np.clip(128.0 + (delta - 128.0) * gain, 0, 255).astype(np.uint8)
    hd[..., 3] = np.clip(alpha * 210.0, 0, 255).astype(np.uint8)
    px = np.asarray(Image.fromarray(hd).resize((W // 2, H // 2), Image.LANCZOS))
    return hd, px


def write_new_forest_piece_scenes() -> None:
    """Ensure the new reusable forest kit piece .tscn files exist in scenes/rts/forest_kit/pieces/."""
    pieces = [
        (
            "dirt_road_join",
            "Vector2(112, 84)",
            "ground_decal",
            "Vector2(0, 0)",
            "PackedVector2Array()",
            0.0,
            "Vector2(0, 0)",
            0.0,
            "Color(0.68, 0.48, 0.26, 0.55)",
            False,
            0.0,
            "Vector2(110, 80)",
            'PackedStringArray("forest", "ground", "road")',
        ),
        (
            "meadow_bush_large",
            "Vector2(56, 48)",
            "prop",
            "Vector2(0, -6)",
            "PackedVector2Array()",
            0.28,
            "Vector2(60, 44)",
            0.16,
            "Color(0.16, 0.38, 0.16, 0.5)",
            False,
            0.0,
            "Vector2(110, 80)",
            'PackedStringArray("forest", "plants")',
        ),
        (
            "flowering_shrub",
            "Vector2(52, 44)",
            "prop",
            "Vector2(0, -5)",
            "PackedVector2Array()",
            0.26,
            "Vector2(56, 40)",
            0.14,
            "Color(0.22, 0.44, 0.18, 0.45)",
            False,
            0.0,
            "Vector2(110, 80)",
            'PackedStringArray("forest", "plants")',
        ),
        (
            "meadow_knoll",
            "Vector2(256, 176)",
            "dune",
            "Vector2(0, 0)",
            "PackedVector2Array()",
            0.0,
            "Vector2(0, 0)",
            0.0,
            "Color(0, 0, 0, 0)",
            False,
            0.62,
            "Vector2(118, 82)",
            'PackedStringArray("forest", "ground", "hill")',
        ),
    ]
    for (
        pid,
        wsize,
        role,
        doff,
        bpoly,
        sh_alpha,
        sh_size,
        shade_str,
        mm_col,
        cfade,
        r_height,
        r_radii,
        tags,
    ) in pieces:
        camel = "".join(w.capitalize() for w in pid.split("_"))
        tscn = f"""[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/rts_carbon/rts_carbon_piece.gd" id="1_piece"]
[ext_resource type="Texture2D" path="res://assets/textures/rts/forest_kit/{pid}_hd.png" id="2_hd"]
[ext_resource type="Texture2D" path="res://assets/textures/rts/forest_kit/{pid}_pixel.png" id="3_px"]

[node name="{camel}" type="Node2D"]
script = ExtResource("1_piece")
piece_id = "{pid}"
world_size = {wsize}
layer_role = "{role}"
draw_offset = {doff}
detailed_texture_override = ExtResource("2_hd")
pixel_texture_override = ExtResource("3_px")
blocked_poly = {bpoly}
shadow_offset = Vector2(7, 5)
shadow_size = {sh_size}
shadow_alpha = {sh_alpha}
shade_offset = Vector2(10, 8)
shade_radii = {sh_size}
shade_strength = {shade_str}
relief_height = {r_height}
relief_radii = {r_radii}
minimap_color = {mm_col}
canopy_fade = {"true" if cfade else "false"}
metadata/tags = {tags}
"""
        (FOREST_PIECES_DIR / f"{pid}.tscn").write_text(tscn, encoding="utf-8")


def build_forest_3_textures() -> None:
    """Populate assets/textures/rts/forest_3_argon/ from forest_kit + rts_forest_3 overrides."""
    OUT_FOREST_3.mkdir(parents=True, exist_ok=True)
    OUT_FOREST_KIT.mkdir(parents=True, exist_ok=True)

    # First copy all existing forest_kit textures into forest_3_argon as the baseline
    for f in OUT_FOREST_KIT.glob("*.png"):
        shutil.copy2(f, OUT_FOREST_3 / f.name)

    # 1. De-striped lush meadow grass (or custom grass_meadow_tile.png if user added it to rts_forest_3)
    grass_src = SRC_FOREST_3 / "grass_meadow_tile.png"
    if not grass_src.exists():
        grass_src = SRC_FOREST_KIT / "grass_tile.png"
    if grass_src.exists():
        grass_hd = destripe_and_enrich_grass(grass_src)
        Image.fromarray(grass_hd[..., :3]).save(OUT_FOREST_3 / "sand_tile_hd.png")
        Image.fromarray(fk.pixel_version(grass_hd, True)[..., :3]).save(OUT_FOREST_3 / "sand_tile_pixel.png")

    # 2. Central dirt plaza with ring of pale marker stones + road joins
    plaza_hd = np.asarray(Image.open(OUT_FOREST_KIT / "dirt_clearing_plaza_hd.png").convert("RGBA"))
    road_hd = np.asarray(Image.open(OUT_FOREST_KIT / "road_strip_hd.png").convert("RGBA"))
    if (SRC_FOREST_3 / "clearing_and_road_joins.png").exists():
        comps = fk.components(SRC_FOREST_3 / "clearing_and_road_joins.png")
        comps.sort(key=lambda c: -c[1][2] * c[1][3])
        if len(comps) >= 1:
            plaza_hd = fk.fit(comps[0][0], (800, 576))
        if len(comps) >= 2:
            join_hd = fk.fit(comps[1][0], (224, 168))
        else:
            join_hd = make_dirt_road_join(road_hd, plaza_hd)
    else:
        plaza_hd = add_marker_stones_to_plaza(plaza_hd)
        join_hd = make_dirt_road_join(road_hd, plaza_hd)

    Image.fromarray(plaza_hd).save(OUT_FOREST_3 / "dirt_clearing_plaza_hd.png")
    Image.fromarray(fk.pixel_version(plaza_hd)).save(OUT_FOREST_3 / "dirt_clearing_plaza_pixel.png")

    for dst_dir in (OUT_FOREST_KIT, OUT_FOREST_3):
        Image.fromarray(join_hd).save(dst_dir / "dirt_road_join_hd.png")
        Image.fromarray(fk.pixel_version(join_hd)).save(dst_dir / "dirt_road_join_pixel.png")

    # 3. Tree clusters with enhanced sunlit crown contrast and dark forest understory shadow
    for cid in ("tree_cluster_large", "tree_cluster_medium", "tree_cluster_small"):
        src_p = OUT_FOREST_KIT / f"{cid}_hd.png"
        if src_p.exists():
            c_hd = enhance_tree_cluster(np.asarray(Image.open(src_p).convert("RGBA")))
            Image.fromarray(c_hd).save(OUT_FOREST_3 / f"{cid}_hd.png")
            Image.fromarray(fk.pixel_version(c_hd)).save(OUT_FOREST_3 / f"{cid}_pixel.png")

    # 4. Meadow bushes & flowering shrubs (from rts_forest_3/meadow_bushes_and_shrubs.png or derived)
    verge_hd = np.asarray(Image.open(OUT_FOREST_KIT / "forest_verge_hd.png").convert("RGBA"))
    broad_hd = np.asarray(Image.open(OUT_FOREST_KIT / "broadleaf_tree_hd.png").convert("RGBA"))
    if (SRC_FOREST_3 / "meadow_bushes_and_shrubs.png").exists():
        comps = fk.components(SRC_FOREST_3 / "meadow_bushes_and_shrubs.png")
        comps.sort(key=lambda c: c[1][0] + c[1][1] * 2)
        bush_hd = fk.fit(comps[0][0], (112, 96)) if len(comps) >= 1 else make_meadow_bush(verge_hd, broad_hd, False)
        flower_bush_hd = fk.fit(comps[1][0], (104, 88)) if len(comps) >= 2 else make_meadow_bush(verge_hd, broad_hd, True)
    else:
        bush_hd = make_meadow_bush(verge_hd, broad_hd, False)
        flower_bush_hd = make_meadow_bush(verge_hd, broad_hd, True)

    for dst_dir in (OUT_FOREST_KIT, OUT_FOREST_3):
        Image.fromarray(bush_hd).save(dst_dir / "meadow_bush_large_hd.png")
        Image.fromarray(fk.pixel_version(bush_hd)).save(dst_dir / "meadow_bush_large_pixel.png")
        Image.fromarray(flower_bush_hd).save(dst_dir / "flowering_shrub_hd.png")
        Image.fromarray(fk.pixel_version(flower_bush_hd)).save(dst_dir / "flowering_shrub_pixel.png")

    # 5. Optional custom gravel pads from rts_forest_3/gravel_base_and_quarry.png
    if (SRC_FOREST_3 / "gravel_base_and_quarry.png").exists():
        comps = sorted(fk.components(SRC_FOREST_3 / "gravel_base_and_quarry.png"), key=lambda c: c[1][0])
        if len(comps) >= 2:
            for pid, comp in zip(("gravel_pad_base", "gravel_field"), comps[:2]):
                w, h = fk.SIZES[pid]
                ghd = fk.fit(comp[0], (w * 2, h * 2))
                Image.fromarray(ghd).save(OUT_FOREST_3 / f"{pid}_hd.png")
                Image.fromarray(fk.pixel_version(ghd)).save(OUT_FOREST_3 / f"{pid}_pixel.png")

    # 6. Meadow knoll signed-delta relief texture
    knoll_hd, knoll_px = make_meadow_knoll_relief()
    for dst_dir in (OUT_FOREST_KIT, OUT_FOREST_3):
        Image.fromarray(knoll_hd).save(dst_dir / "meadow_knoll_hd.png")
        Image.fromarray(knoll_px).save(dst_dir / "meadow_knoll_pixel.png")

    write_new_forest_piece_scenes()


def main() -> None:
    stage_refs()
    build_popped_units()
    build_forest_3_textures()
    print("Built RTS Mission 1 - Forest 3 Argon textures and popped units in", OUT_FOREST_3)


if __name__ == "__main__":
    main()

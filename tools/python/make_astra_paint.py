"""Prepare Astra's generated paintings for Godot. Run from any directory with Python, Pillow and NumPy."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_inputs/forest_astra"
ART = ROOT / "assets/textures/rts"
OUT = ART / "forest_astra"


def save_pair(key, image):
    original = ART / "forest_kit"
    template = key
    if key.endswith("_radar"):
        original, template = ART / "carbon", "outpost_pad"
    for mode in ("hd", "pixel"):
        size = Image.open(original / f"{template}_{mode}.png").size
        result = image.resize(size, Image.Resampling.LANCZOS)
        if mode == "pixel":
            result = result.quantize(128, method=Image.Quantize.FASTOCTREE)
        result.save(OUT / f"{key}_{mode}.png")


def cut_row(sheet, keys, boundaries, top, bottom, cutoff):
    for key, left, right in zip(keys, boundaries, boundaries[1:]):
        box = (round(left * sheet.width), round(top * sheet.height),
               round(right * sheet.width), round(bottom * sheet.height))
        piece = sheet.crop(box)
        alpha = piece.getchannel("A").point(lambda a: min(255, max(0, (a-cutoff)*255/(230-cutoff))))
        piece.putalpha(alpha)
        save_pair(key, piece.crop(alpha.getbbox()))


def ground_tile(sample):
    # Overlap the opposite margins; keep the asymmetric brushwork across the tile interior.
    pixels = np.asarray(sample, dtype=float)
    for axis in (0, 1):
        pixels = np.swapaxes(pixels, 0, axis)
        overlap = pixels.shape[0] // 8
        weight = np.linspace(0, 1, overlap)[:, None, None]
        join = pixels[-overlap:] * (1 - weight) + pixels[:overlap] * weight
        pixels = np.concatenate((join, pixels[overlap:-overlap]), axis=0)
        pixels = np.swapaxes(pixels, 0, axis)
    return Image.fromarray(np.uint8(pixels))


def clearing(sample, key):
    tile = ground_tile(sample).resize((800, 576))
    y, x = np.mgrid[-1:1:576j, -1:1:800j]
    theta = np.arctan2(y, x)
    rim = .89 + .039*np.sin(3*theta) + .024*np.cos(7*theta) + .013*np.sin(13*theta)
    grain = np.asarray(tile.convert("L"), dtype=float) / 255
    alpha = np.clip((rim - np.hypot(x, y) + (grain-.5)*.31)*16, 0, 1)
    tile.putalpha(Image.fromarray(np.uint8(alpha*255)))
    save_pair(key, tile)


def main():
    OUT.mkdir(exist_ok=True)
    trees = Image.open(SOURCE / "trees.png").convert("RGBA")
    cut_row(trees, ["tree_cluster_large", "tree_cluster_medium", "tree_cluster_small"],
            [0, .405, .73, 1], 0, .51, 25)
    cut_row(trees, ["conifer_tree", "broadleaf_tree", "broadleaf_tree_tall"],
            [0, .288, .612, 1], .51, 1, 25)
    details = Image.open(SOURCE / "details.png").convert("RGBA")
    for row, keys in enumerate([["grass_flowers", "grass_stones", "fern_patch"],
                                ["mossy_boulder_pair", "mossy_boulder", "fallen_log"],
                                ["tree_stump", "blue_radar", "red_radar"]]):
        cut_row(details, keys, [0, .332, .665, 1], row/3, (row+1)/3, 133)
    ground = Image.open(SOURCE / "ground.png").convert("RGBA")
    mid = ground.width//2
    grass = ground.crop((4, 4, mid-4, mid-4))
    earth = ground.crop((mid+4, 4, ground.width-4, mid-4))
    gravel = ground.crop((4, mid+4, mid-4, ground.height-4))
    litter = ground.crop((mid+4, mid+4, ground.width-4, ground.height-4))
    save_pair("sand_tile", ground_tile(Image.blend(grass, litter, .15)))
    save_pair("road_strip", ground_tile(earth))
    clearing(earth, "dirt_clearing_plaza")
    clearing(gravel, "gravel_field")
    river = Image.open(SOURCE / "river.png").convert("RGBA")
    river.putalpha(river.getchannel("A").point(lambda a: min(255, max(0,(a-15)*1.12))))
    river = river.crop(river.getbbox())
    strip = Image.new("RGBA",(river.width*2, river.height))
    strip.paste(river)
    strip.paste(ImageOps.mirror(river),(river.width,0))
    save_pair("river", strip)


if __name__ == "__main__":
    main()

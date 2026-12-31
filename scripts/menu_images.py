#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

"""Builds assets/images/ from Noto Emoji drawings. Needs Pillow and internet.

Each picture is named after the drawings in it, e.g. popcorn_drink.webp. To add
one, add its drawings to PICTURES, run this script from the repository root and
use the new name in server/pb_hooks/menu.json.
"""

import io
import pathlib
import urllib.request
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

NOTO_VERSION = "v2026-09-24-unicode18_0"
SOURCE = (
    "https://raw.githubusercontent.com/googlefonts/noto-emoji/"
    f"{NOTO_VERSION}/2D/png/512/emoji_u%s.png"
)
OUTPUT = pathlib.Path("assets/images")
BLUE = (1, 142, 219)  # primaryColor in lib/src/shared/colors.dart
ICON = pathlib.Path("assets/icon/appicon.png")

DRAWINGS = {
    "bacon": "1f953", "bear": "1f9f8", "beer": "1f37a", "box": "1f9c3",
    "burger": "1f354", "cake": "1f370", "candy": "1f36c", "cheese": "1f9c0",
    "chocolate": "1f36b", "clapper": "1f3ac", "cocktail": "1f378",
    "coffee": "2615", "cookie": "1f36a", "corn": "1f33d", "cupcake": "1f9c1",
    "dish": "1f372", "doughnut": "1f369", "drink": "1f964",
    "fish": "1f41f", "fishcake": "1f365", "fries": "1f35f", "glass": "1f943",
    "grapes": "1f347", "helmet": "1fa96", "hotdog": "1f32d", "lemon": "1f34b",
    "milkshake": "1f95b", "nuggets": "1f357",
    "patty": "1f95f", "peanuts": "1f95c", "pizza": "1f355",
    "popcorn": "1f37f", "potato": "1f954", "salad": "1f957", "taco": "1f32e",
    "tea": "1f375", "toy": "1f916", "water": "1f4a7", "wine": "1f377",
    "wheat": "1f33e", "ice": "1f9ca", "rainbow": "1f308", "orange": "1f34a",
}

PICTURES = """
popcorn
popcorn drink
popcorn drink drink
popcorn popcorn drink drink
popcorn drink nuggets
popcorn drink candy
popcorn drink nuggets fries
popcorn drink toy
popcorn drink helmet
hotdog fries
hotdog drink patty
hotdog fries drink
hotdog corn drink
hotdog potato drink
hotdog hotdog pizza
hotdog hotdog fries drink
hotdog hotdog
hotdog hotdog hotdog
bacon cheese burger
burger drink
burger drink fries
hotdog corn fries
dish cheese drink
fishcake
pizza
pizza salad
pizza pizza drink
taco fish cheese drink
taco hotdog drink potato
chocolate
chocolate peanuts
chocolate cookie
chocolate grapes
cake
cheese corn
cookie
candy
candy rainbow
candy orange
candy grapes
doughnut
corn
bear
cupcake
tea lemon
tea ice
coffee
coffee chocolate
drink
drink ice
drink lemon
beer
box
box lemon
cocktail
glass
milkshake rainbow
milkshake wheat
water
wine
""".split("\n")[1:-1]

# Drawing size and top-left corners on a 512 px square, by number of drawings
LAYOUTS = {
    1: (440, [(36, 36)]),
    2: (290, [(0, 60), (222, 170)]),
    3: (256, [(128, 8), (0, 248), (256, 248)]),
    4: (250, [(3, 3), (259, 3), (3, 259), (259, 259)]),
}


def download(name):
    with urllib.request.urlopen(SOURCE % DRAWINGS[name], timeout=60) as reply:
        return name, Image.open(io.BytesIO(reply.read())).convert("RGBA")


def paste(canvas, drawing, size, corner):
    small = drawing.resize((size, size), Image.Resampling.LANCZOS)
    canvas.alpha_composite(small, corner)


def save(picture, name):
    picture.save(OUTPUT / f"{name}.webp", quality=90, method=6)


def main():
    with ThreadPoolExecutor(8) as pool:
        drawings = dict(pool.map(download, DRAWINGS))
    OUTPUT.mkdir(parents=True, exist_ok=True)

    for picture in PICTURES:
        names = picture.split()
        size, corners = LAYOUTS[len(names)]
        canvas = Image.new("RGBA", (512, 512))
        for name, corner in zip(names, corners):
            paste(canvas, drawings[name], size, corner)
        save(canvas, "_".join(names))

    icon = Image.new("RGBA", (1024, 1024), BLUE)
    paste(icon, drawings["popcorn"], 640, (192, 192))
    ICON.parent.mkdir(parents=True, exist_ok=True)
    icon.convert("RGB").save(ICON, optimize=True)

    # Faint, staggered drawings on a clear background, for light and dark themes
    background = Image.new("RGBA", (1080, 1920))
    pattern = ["popcorn", "drink", "clapper", "hotdog", "doughnut", "pizza"]
    for row in range(8):
        for column in range(-1, 5):
            name = pattern[(row * 2 + column) % len(pattern)]
            corner = (column * 270 + (row % 2) * 135 + 55, row * 240 + 40)
            if corner[0] < 0:
                continue
            paste(background, drawings[name], 160, corner)
    background.putalpha(background.getchannel("A").point(lambda a: a * 22 // 100))
    save(background, "background")


if __name__ == "__main__":
    main()

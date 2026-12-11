#!/usr/bin/env python3
"""Generate compact flat cartoon WebP assets for 小芽 L0 (no text on art).

Style: soft macaron colors, rounded shapes, cream/sky backgrounds.
Writes into xiaoya_l0/assets/images/ (and mirrors content/v1 if present).
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "xiaoya_l0" / "assets" / "images"
SIZE = 320

# Palette aligned with AppColors / UI tokens
SKY = (58, 168, 189)
SKY_SOFT = (215, 240, 247)
TEAL = (61, 206, 184)
CORAL = (255, 111, 77)
SUN = (255, 201, 74)
MINT = (111, 212, 168)
INK = (44, 58, 74)
CREAM = (255, 248, 236)
WHITE = (255, 255, 255)
PINK = (255, 170, 190)
PURPLE = (180, 140, 220)
ORANGE = (255, 160, 80)
GREEN = (110, 190, 110)
BLUE = (100, 170, 230)
RED = (240, 90, 90)
YELLOW = (255, 220, 90)
BLACK = (50, 55, 65)
BROWN = (180, 130, 90)
PEACH = (255, 210, 170)


def new_canvas(bg: tuple[int, int, int] = CREAM) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    im = Image.new("RGB", (SIZE, SIZE), bg)
    return im, ImageDraw.Draw(im)


def save(im: Image.Image, rel: str) -> None:
    path = OUT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path, "WEBP", quality=82, method=4)
    print(f"  {path.relative_to(ROOT)} ({path.stat().st_size} B)")


def oval(d: ImageDraw.ImageDraw, box, fill, outline=None, width=0):
    d.ellipse(box, fill=fill, outline=outline, width=width)


def chick(d: ImageDraw.ImageDraw, cx=160, cy=175, scale=1.0, wave=False):
    s = scale
    # body
    oval(d, [cx - 55 * s, cy - 40 * s, cx + 55 * s, cy + 55 * s], SUN)
    # belly
    oval(d, [cx - 28 * s, cy - 5 * s, cx + 28 * s, cy + 45 * s], (255, 235, 160))
    # head
    oval(d, [cx - 42 * s, cy - 95 * s, cx + 42 * s, cy - 15 * s], SUN)
    # eye
    oval(d, [cx - 18 * s, cy - 70 * s, cx - 6 * s, cy - 55 * s], INK)
    oval(d, [cx + 6 * s, cy - 70 * s, cx + 18 * s, cy - 55 * s], INK)
    # blush
    oval(d, [cx - 34 * s, cy - 52 * s, cx - 20 * s, cy - 42 * s], PINK)
    oval(d, [cx + 20 * s, cy - 52 * s, cx + 34 * s, cy - 42 * s], PINK)
    # beak
    d.polygon(
        [
            (cx - 8 * s, cy - 48 * s),
            (cx + 8 * s, cy - 48 * s),
            (cx, cy - 32 * s),
        ],
        fill=CORAL,
    )
    # feet
    d.polygon(
        [
            (cx - 22 * s, cy + 50 * s),
            (cx - 6 * s, cy + 50 * s),
            (cx - 14 * s, cy + 68 * s),
        ],
        fill=CORAL,
    )
    d.polygon(
        [
            (cx + 6 * s, cy + 50 * s),
            (cx + 22 * s, cy + 50 * s),
            (cx + 14 * s, cy + 68 * s),
        ],
        fill=CORAL,
    )
    if wave:
        # wing up
        oval(d, [cx + 40 * s, cy - 50 * s, cx + 78 * s, cy - 10 * s], (255, 190, 60))
    else:
        oval(d, [cx + 35 * s, cy - 5 * s, cx + 70 * s, cy + 35 * s], (255, 190, 60))


def draw_eye():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [50, 60, 270, 280], WHITE, INK, 6)
    oval(d, [110, 110, 210, 230], SKY)
    oval(d, [140, 140, 180, 190], INK)
    oval(d, [155, 125, 175, 145], WHITE)
    save(im, "words/eye.webp")


def draw_nose():
    im, d = new_canvas(PEACH)
    d.polygon([(160, 70), (90, 230), (230, 230)], fill=PINK)
    oval(d, [115, 175, 145, 210], (220, 120, 140))
    oval(d, [175, 175, 205, 210], (220, 120, 140))
    save(im, "words/nose.webp")


def draw_mouth():
    im, d = new_canvas((255, 230, 230))
    oval(d, [60, 100, 260, 240], CORAL)
    oval(d, [90, 130, 230, 210], (255, 150, 130))
    oval(d, [120, 160, 200, 200], (200, 70, 70))
    save(im, "words/mouth.webp")


def draw_ear():
    im, d = new_canvas(PEACH)
    oval(d, [70, 40, 250, 280], (255, 200, 170), BROWN, 4)
    oval(d, [110, 90, 210, 230], (255, 180, 150))
    oval(d, [140, 130, 180, 190], (240, 150, 130))
    save(im, "words/ear.webp")


def draw_hand():
    im, d = new_canvas(SKY_SOFT)
    # palm
    oval(d, [90, 110, 230, 270], PEACH)
    # fingers
    for i, x in enumerate([100, 130, 160, 190]):
        oval(d, [x, 50 + (i % 2) * 8, x + 35, 150], PEACH)
    # thumb
    oval(d, [55, 140, 110, 200], PEACH)
    save(im, "words/hand.webp")


def draw_foot():
    im, d = new_canvas(MINT)
    oval(d, [50, 120, 270, 250], PEACH)
    oval(d, [180, 70, 270, 170], PEACH)
    for x in (80, 120, 160):
        oval(d, [x, 90, x + 35, 140], PEACH)
    save(im, "words/foot.webp")


def draw_head():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [55, 40, 265, 270], PEACH)
    # hair tuft
    oval(d, [90, 20, 160, 80], BROWN)
    oval(d, [150, 15, 230, 75], BROWN)
    # eyes
    oval(d, [105, 120, 135, 155], INK)
    oval(d, [185, 120, 215, 155], INK)
    # smile
    d.arc([120, 160, 200, 220], 20, 160, fill=CORAL, width=5)
    save(im, "words/head.webp")


def draw_arm():
    im, d = new_canvas(CREAM)
    oval(d, [120, 40, 200, 260], PEACH)
    oval(d, [100, 220, 220, 290], PEACH)
    save(im, "words/arm.webp")


def draw_leg():
    im, d = new_canvas(CREAM)
    oval(d, [125, 30, 195, 220], PEACH)
    oval(d, [90, 200, 240, 280], PEACH)
    save(im, "words/leg.webp")


def draw_color_swatch(name: str, color: tuple[int, int, int], bg=CREAM):
    im, d = new_canvas(bg)
    oval(d, [50, 50, 270, 270], color)
    oval(d, [100, 90, 180, 150], tuple(min(255, c + 40) for c in color))
    save(im, f"words/{name}.webp")


def draw_cat():
    im, d = new_canvas(SKY_SOFT)
    # body
    oval(d, [70, 140, 250, 280], (255, 190, 120))
    # head
    oval(d, [90, 60, 230, 200], (255, 190, 120))
    # ears
    d.polygon([(100, 100), (115, 40), (150, 90)], fill=(255, 170, 100))
    d.polygon([(170, 90), (205, 40), (220, 100)], fill=(255, 170, 100))
    oval(d, [120, 110, 145, 140], INK)
    oval(d, [175, 110, 200, 140], INK)
    oval(d, [145, 145, 175, 165], PINK)
    save(im, "words/cat.webp")


def draw_dog():
    im, d = new_canvas((255, 236, 210))
    oval(d, [70, 150, 250, 290], BROWN)
    oval(d, [85, 70, 235, 210], BROWN)
    oval(d, [60, 90, 110, 170], (150, 100, 70))
    oval(d, [210, 90, 260, 170], (150, 100, 70))
    oval(d, [120, 120, 150, 155], INK)
    oval(d, [170, 120, 200, 155], INK)
    oval(d, [145, 155, 175, 185], INK)
    save(im, "words/dog.webp")


def draw_cow():
    im, d = new_canvas(MINT)
    oval(d, [55, 120, 265, 280], WHITE)
    oval(d, [90, 50, 230, 180], WHITE)
    oval(d, [100, 140, 150, 200], INK)
    oval(d, [180, 90, 230, 140], INK)
    oval(d, [70, 40, 110, 90], (240, 220, 200))
    oval(d, [210, 40, 250, 90], (240, 220, 200))
    oval(d, [140, 130, 180, 160], PINK)
    save(im, "words/cow.webp")


def draw_duck():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [70, 140, 250, 270], SUN)
    oval(d, [150, 60, 250, 160], SUN)
    oval(d, [230, 100, 290, 140], CORAL)
    oval(d, [185, 95, 205, 115], INK)
    save(im, "words/duck.webp")


def draw_pig():
    im, d = new_canvas(PINK)
    oval(d, [60, 110, 260, 280], (255, 170, 180))
    oval(d, [90, 50, 230, 190], (255, 170, 180))
    d.polygon([(100, 80), (115, 30), (145, 75)], fill=(255, 150, 165))
    d.polygon([(175, 75), (205, 30), (220, 80)], fill=(255, 150, 165))
    oval(d, [125, 120, 195, 170], (255, 130, 150))
    oval(d, [140, 135, 155, 155], (220, 90, 110))
    oval(d, [165, 135, 180, 155], (220, 90, 110))
    oval(d, [120, 100, 140, 120], INK)
    oval(d, [180, 100, 200, 120], INK)
    save(im, "words/pig.webp")


def draw_sheep():
    im, d = new_canvas(SKY_SOFT)
    # fluffy body
    for box in [
        (60, 130, 140, 210),
        (100, 110, 180, 190),
        (140, 130, 220, 210),
        (80, 170, 160, 250),
        (130, 170, 210, 250),
        (160, 150, 250, 230),
    ]:
        oval(d, list(box), WHITE)
    oval(d, [120, 70, 200, 150], (240, 220, 180))
    oval(d, [135, 100, 155, 120], INK)
    oval(d, [165, 100, 185, 120], INK)
    save(im, "words/sheep.webp")


def draw_chicken_word():
    im, d = new_canvas(CREAM)
    chick(d, 160, 180, 1.05, wave=False)
    # comb
    for x in (140, 160, 180):
        oval(d, [x - 12, 55, x + 12, 95], CORAL)
    save(im, "words/chicken.webp")


def draw_horse():
    im, d = new_canvas((230, 245, 220))
    oval(d, [50, 150, 240, 280], BROWN)
    oval(d, [160, 50, 280, 180], BROWN)
    oval(d, [250, 100, 300, 140], (150, 100, 70))
    oval(d, [200, 90, 225, 115], INK)
    # mane
    for y in range(40, 120, 18):
        oval(d, [150, y, 190, y + 30], (120, 80, 50))
    save(im, "words/horse.webp")


def draw_goat():
    im, d = new_canvas(MINT)
    oval(d, [70, 150, 250, 280], (230, 230, 220))
    oval(d, [95, 70, 225, 200], (230, 230, 220))
    d.polygon([(110, 90), (95, 30), (145, 80)], fill=(200, 200, 190))
    d.polygon([(175, 80), (225, 30), (210, 90)], fill=(200, 200, 190))
    oval(d, [130, 120, 150, 145], INK)
    oval(d, [170, 120, 190, 145], INK)
    save(im, "words/goat.webp")


def draw_apple():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [70, 80, 250, 270], RED)
    oval(d, [100, 100, 160, 160], (255, 140, 120))
    d.rectangle([150, 40, 170, 90], fill=BROWN)
    oval(d, [165, 35, 220, 80], GREEN)
    save(im, "words/apple.webp")


def draw_ball():
    im, d = new_canvas(CREAM)
    oval(d, [50, 50, 270, 270], CORAL)
    d.arc([50, 50, 270, 270], 200, 340, fill=WHITE, width=10)
    d.line([(160, 50), (160, 270)], fill=WHITE, width=8)
    d.arc([50, 50, 270, 270], 20, 160, fill=WHITE, width=10)
    save(im, "words/ball.webp")


def draw_egg():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [90, 40, 230, 280], WHITE, (230, 220, 200), 3)
    oval(d, [120, 80, 170, 130], (255, 245, 230))
    save(im, "words/egg.webp")


def draw_fish():
    im, d = new_canvas(SKY_SOFT)
    oval(d, [50, 100, 230, 220], BLUE)
    d.polygon([(220, 120), (290, 90), (290, 230), (220, 200)], fill=SKY)
    oval(d, [100, 135, 130, 170], INK)
    oval(d, [108, 140, 118, 152], WHITE)
    save(im, "words/fish.webp")


def draw_letter(letter: str, accent: tuple[int, int, int]):
    im, d = new_canvas(CREAM)
    oval(d, [40, 40, 280, 280], accent)
    # simple block letter via thick rectangles — no font dependency
    cx, cy = 160, 160
    if letter == "A":
        d.line([(110, 230), (160, 80)], fill=WHITE, width=18)
        d.line([(210, 230), (160, 80)], fill=WHITE, width=18)
        d.line([(125, 170), (195, 170)], fill=WHITE, width=14)
    elif letter == "B":
        d.line([(115, 80), (115, 240)], fill=WHITE, width=18)
        d.arc([115, 80, 210, 160], -90, 90, fill=WHITE, width=16)
        d.arc([115, 160, 220, 240], -90, 90, fill=WHITE, width=16)
    elif letter == "C":
        d.arc([90, 80, 240, 240], 40, 320, fill=WHITE, width=20)
    elif letter == "D":
        d.line([(115, 80), (115, 240)], fill=WHITE, width=18)
        d.arc([90, 80, 230, 240], -90, 90, fill=WHITE, width=20)
    elif letter == "E":
        d.line([(120, 80), (120, 240)], fill=WHITE, width=18)
        d.line([(120, 90), (220, 90)], fill=WHITE, width=16)
        d.line([(120, 155), (200, 155)], fill=WHITE, width=16)
        d.line([(120, 230), (220, 230)], fill=WHITE, width=16)
    elif letter == "F":
        d.line([(120, 80), (120, 240)], fill=WHITE, width=18)
        d.line([(120, 90), (220, 90)], fill=WHITE, width=16)
        d.line([(120, 155), (200, 155)], fill=WHITE, width=16)
    elif letter == "G":
        d.arc([90, 80, 240, 240], 40, 320, fill=WHITE, width=20)
        d.line([(160, 160), (230, 160)], fill=WHITE, width=14)
        d.line([(230, 160), (230, 210)], fill=WHITE, width=14)
    elif letter == "H":
        d.line([(115, 80), (115, 240)], fill=WHITE, width=18)
        d.line([(205, 80), (205, 240)], fill=WHITE, width=18)
        d.line([(115, 155), (205, 155)], fill=WHITE, width=16)
    save(im, f"words/letter_{letter.lower()}.webp")


def draw_unit_body():
    im, d = new_canvas(SKY_SOFT)
    # simple kid silhouette
    oval(d, [110, 40, 210, 140], PEACH)
    oval(d, [90, 130, 230, 280], TEAL)
    oval(d, [70, 150, 110, 230], PEACH)
    oval(d, [210, 150, 250, 230], PEACH)
    save(im, "units/u_body.webp")


def draw_unit_colors():
    im, d = new_canvas(CREAM)
    colors = [RED, BLUE, YELLOW, GREEN, ORANGE, PURPLE]
    for i, c in enumerate(colors):
        x = 55 + (i % 3) * 80
        y = 60 + (i // 3) * 100
        oval(d, [x, y, x + 70, y + 70], c)
    save(im, "units/u_colors.webp")


def draw_unit_farm():
    im, d = new_canvas(MINT)
    # barn
    d.rectangle([80, 140, 240, 260], fill=CORAL)
    d.polygon([(70, 140), (160, 60), (250, 140)], fill=RED)
    d.rectangle([130, 180, 190, 260], fill=(120, 70, 40))
    # sun
    oval(d, [230, 30, 290, 90], SUN)
    save(im, "units/u_farm.webp")


def draw_unit_a1():
    im, d = new_canvas(CREAM)
    oval(d, [40, 40, 280, 280], SKY)
    d.line([(110, 230), (160, 80)], fill=WHITE, width=20)
    d.line([(210, 230), (160, 80)], fill=WHITE, width=20)
    d.line([(125, 170), (195, 170)], fill=WHITE, width=16)
    save(im, "units/u_a1.webp")


def draw_scene_body():
    im, d = new_canvas((220, 245, 250))
    # soft hills
    oval(d, [-40, 200, 220, 360], MINT)
    oval(d, [100, 210, 360, 360], TEAL)
    chick(d, 160, 170, 0.9, wave=True)
    save(im, "scenes/scene_body.webp")


def draw_sticker(name: str, painter):
    im, d = new_canvas(WHITE)
    # badge ring
    oval(d, [20, 20, 300, 300], SUN)
    oval(d, [45, 45, 275, 275], WHITE)
    painter(d)
    save(im, f"stickers/{name}.webp")


def sticker_body(d: ImageDraw.ImageDraw):
    oval(d, [120, 80, 200, 160], PEACH)
    oval(d, [100, 155, 220, 260], TEAL)


def sticker_colors(d: ImageDraw.ImageDraw):
    for i, c in enumerate([RED, BLUE, YELLOW, GREEN]):
        x = 90 + (i % 2) * 70
        y = 90 + (i // 2) * 70
        oval(d, [x, y, x + 60, y + 60], c)


def sticker_farm(d: ImageDraw.ImageDraw):
    oval(d, [90, 130, 230, 250], (255, 190, 120))
    oval(d, [110, 80, 210, 180], (255, 190, 120))
    d.polygon([(120, 110), (130, 60), (160, 100)], fill=(255, 170, 100))
    d.polygon([(160, 100), (190, 60), (200, 110)], fill=(255, 170, 100))


def sticker_a1(d: ImageDraw.ImageDraw):
    d.line([(115, 230), (160, 90)], fill=SKY, width=16)
    d.line([(205, 230), (160, 90)], fill=SKY, width=16)
    d.line([(130, 170), (190, 170)], fill=SKY, width=12)


def draw_mascot():
    im, d = new_canvas(SKY_SOFT)
    chick(d, 160, 175, 1.15, wave=True)
    for x in (140, 160, 180):
        oval(d, [x - 12, 48, x + 12, 88], CORAL)
    save(im, "mascot/chick_wave.webp")


def main() -> None:
    print(f"Generating illustrations → {OUT}")
    draw_eye()
    draw_nose()
    draw_mouth()
    draw_ear()
    draw_hand()
    draw_foot()
    draw_head()
    draw_arm()
    draw_leg()

    draw_color_swatch("red", RED, (255, 235, 230))
    draw_color_swatch("blue", BLUE, SKY_SOFT)
    draw_color_swatch("yellow", YELLOW, CREAM)
    draw_color_swatch("green", GREEN, (230, 250, 230))
    draw_color_swatch("orange", ORANGE, (255, 240, 220))
    draw_color_swatch("purple", PURPLE, (245, 235, 255))
    draw_color_swatch("black", BLACK, (230, 230, 235))
    draw_color_swatch("white", WHITE, SKY_SOFT)
    draw_color_swatch("pink", PINK, (255, 235, 245))

    draw_cat()
    draw_dog()
    draw_cow()
    draw_duck()
    draw_pig()
    draw_sheep()
    draw_chicken_word()
    draw_horse()
    draw_goat()
    draw_apple()
    draw_ball()
    draw_egg()
    draw_fish()

    accents = {
        "A": CORAL,
        "B": SKY,
        "C": TEAL,
        "D": SUN,
        "E": MINT,
        "F": ORANGE,
        "G": GREEN,
        "H": PINK,
    }
    for letter, color in accents.items():
        draw_letter(letter, color)

    draw_unit_body()
    draw_unit_colors()
    draw_unit_farm()
    draw_unit_a1()
    draw_scene_body()
    draw_sticker("stk_body", sticker_body)
    draw_sticker("stk_colors", sticker_colors)
    draw_sticker("stk_farm", sticker_farm)
    draw_sticker("stk_a1", sticker_a1)
    draw_mascot()
    print("done")


if __name__ == "__main__":
    main()

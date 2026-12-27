"""Original artwork for the game, drawn by this script. Run from the project root."""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

S = 600  # drawing pixels per metre (saved at half size)
PAINTS = [(214, 78, 32), (28, 96, 178), (112, 52, 150), (226, 170, 24)]
CARS = [(1.3, .6), (1.2, .38), (1.7, .48)]  # half wheelbase, wheel radius

def shade(c, f):
    return tuple(int(v * f) if f < 1 else int(v + (255 - v) * (f - 1)) for v in c)

def gradient(img, pts, top, bottom):
    mask = Image.new('L', img.size)
    ImageDraw.Draw(mask).polygon(pts, fill=255)
    y0, y1 = int(min(p[1] for p in pts)), int(max(p[1] for p in pts))
    fill = Image.new('RGBA', img.size)
    d = ImageDraw.Draw(fill)
    for y in range(y0, y1 + 1):
        t = (y - y0) / max(1, y1 - y0)
        d.line([(0, y), (img.width, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,))
    img.paste(fill, (0, 0), mask)

def save(img, name):
    img.resize((img.width // 2, img.height // 2), Image.LANCZOS).save(f'assets/{name}.png')

def body(i, paint):
    hb, r = CARS[i]
    half = hb + r + .25
    img = Image.new('RGBA', (int(half * 2 * S), 2 * S))
    d = ImageDraw.Draw(img)
    P = lambda x, y: ((x + half) * S, (1.65 - y) * S)  # y is up from the axle line
    poly = lambda pts: [P(*p) for p in pts]
    a, b = -half + .2, half - .2
    if i == 0:  # off-road
        hull = [(a, .25), (a, .85), (-.95, .9), (-.7, 1.45), (.45, 1.45), (.85, .92), (b - .1, .8), (b, .55), (b, .25)]
        glass = [(-.66, .95), (-.55, 1.34), (.38, 1.34), (.66, .95)]
    elif i == 1:  # racer
        hull = [(a, .15), (a, .55), (-.7, .62), (-.25, .95), (.2, .9), (.55, .55), (b - .3, .38), (b + .15, .18), (b, .08), (a + .1, .08)]
        glass = [(-.2, .64), (-.1, .84), (.18, .82), (.4, .62)]
    else:  # wide buggy
        hull = [(a, .2), (a + .1, .7), (-1.0, .78), (-.6, 1.3), (.5, 1.28), (1.05, .78), (b, .6), (b, .2)]
        glass = [(-.52, .82), (-.4, 1.18), (.36, 1.17), (.72, .82)]
    if i == 1:
        d.polygon(poly([(a + .05, .55), (a + .12, .95), (a + .22, .95), (a + .25, .55)]), fill=(30, 32, 36, 255))
        gradient(img, poly([(a - .1, .95), (a + .45, 1.0), (a + .45, .9), (a - .1, .85)]), shade(paint, 1.2), shade(paint, .6))
    gradient(img, poly(hull), shade(paint, 1.3), shade(paint, .55))
    gradient(img, poly(glass), (190, 225, 245), (40, 65, 90))
    d.line(poly([glass[1], glass[2]]), fill=(255, 255, 255, 190), width=10)
    d.line(poly([(-.02, glass[0][1]), (-.02, glass[1][1])]), fill=shade(paint, .7) + (255,), width=28)
    d.line(poly([(a + .15, .52), (b - .2, .48)]), fill=shade(paint, 1.55) + (255,), width=12)
    d.line(poly([(-.02, glass[0][1]), (-.02, .2)]), fill=shade(paint, .4) + (255,), width=7)
    d.rounded_rectangle([P(.1, .66), P(.3, .6)], 8, fill=(35, 35, 40, 255))
    ly = .34 if i == 1 else .58  # the racer has a low nose
    d.ellipse([P(b - .2, ly), P(b - .02, ly - .14)], fill=(255, 244, 190, 255), outline=(90, 90, 90, 255), width=8)
    d.rounded_rectangle([P(a - .02, .5), P(a + .1, .36)], 10, fill=(190, 20, 20, 255))
    d.line(poly([(a, .2), (b, .2)]), fill=(38, 40, 45, 255), width=55)
    for side in (-hb, hb):  # wheel arches
        k = r + .08
        d.pieslice([P(side - k - .07, k + .07), P(side + k + .07, -k - .07)], 180, 360, fill=(30, 32, 36, 255))
        d.pieslice([P(side - k, k), P(side + k, -k)], 0, 360, fill=(0, 0, 0, 0))
    save(img, f'car{i}_{PAINTS.index(paint)}')

def disc(d, c, r, col):
    d.ellipse([c - r, c - r, c + r, c + r], fill=col)

def wheel():
    img = Image.new('RGBA', (512, 512))
    d = ImageDraw.Draw(img)
    at = lambda a, r: (256 + math.cos(a) * r, 256 + math.sin(a) * r)
    disc(d, 256, 250, (22, 23, 26))
    for n in range(24):  # tread blocks
        a = n * math.pi / 12
        d.line([at(a, 215), at(a + .08, 254)], fill=(55, 57, 62), width=22)
    for r, v in [(205, 38), (168, 205), (150, 95), (128, 60)]:
        disc(d, 256, r, (v, v, v + 8))
    for n in range(6):
        a = n * math.pi / 3
        d.line([at(a, 30), at(a, 148)], fill=(200, 204, 212), width=34)
    disc(d, 256, 48, (215, 218, 224))
    disc(d, 256, 18, (80, 84, 92))
    save(img, 'wheel')

def icon(name, draw):
    img = Image.new('RGBA', (256, 256))
    draw(img, ImageDraw.Draw(img))
    save(img, name)

def engine(img, d):
    gradient(img, [(40, 100), (216, 100), (216, 210), (40, 210)], (170, 176, 186), (70, 74, 84))
    gradient(img, [(60, 50), (196, 50), (210, 105), (46, 105)], (240, 80, 60), (140, 25, 20))
    for x in (75, 118, 161):
        d.rounded_rectangle([x, 30, x + 22, 55], 6, fill=(60, 62, 70))
    disc(d, 70, 30, (0, 0, 0, 0))
    d.ellipse([90, 125, 165, 200], fill=(50, 52, 60), outline=(200, 204, 212), width=10)

def shock(img, d):
    d.line([(60, 215), (196, 40)], fill=(150, 156, 166), width=30)
    for n in range(7):
        x, y = 82 + n * 15.5, 187 - n * 20
        d.line([(x - 34, y - 14), (x + 34, y + 14)], fill=(215, 45, 35), width=15)
    for c in [(60, 215), (196, 40)]:
        d.ellipse([c[0] - 24, c[1] - 24, c[0] + 24, c[1] + 24], outline=(60, 64, 74), width=14)

def nitro(img, d):
    gradient(img, [(70, 80), (100, 55), (156, 55), (186, 80), (186, 230), (70, 230)], (70, 170, 255), (10, 50, 140))
    d.rectangle([108, 25, 148, 55], fill=(60, 64, 74))
    d.line([(88, 90), (88, 215)], fill=(255, 255, 255, 120), width=12)
    d.polygon([(145, 90), (100, 160), (128, 160), (112, 215), (162, 135), (132, 135)], fill=(255, 215, 40))

def pedal(name, h, color):
    img = Image.new('RGBA', (300, h))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([10, 10, 290, h - 6], 60, fill=(35, 38, 44))
    mask = Image.new('L', img.size)
    ImageDraw.Draw(mask).rounded_rectangle([28, 24, 272, h - 34], 45, fill=255)
    metal = Image.new('RGBA', img.size)
    gradient(metal, [(0, 0), (300, 0), (300, h), (0, h)], (235, 238, 244), (110, 118, 132))
    img.paste(metal, (0, 0), mask)
    for y in range(65, h - 130, 58):
        for x in (75, 125, 175, 225):
            d.ellipse([x - 17, y - 17, x + 17, y + 17], fill=(40, 43, 50))
    d.rounded_rectangle([55, h - 115, 245, h - 60], 20, fill=color)
    save(img, name)

for i in range(3):
    for p in PAINTS:
        body(i, p)
wheel()
icon('up0', engine)
icon('up1', lambda img, d: img.paste(Image.open('assets/wheel.png'), (0, 0)))
icon('up2', shock)
icon('nitro', nitro)
pedal('brake', 440, (205, 40, 35))
pedal('gas', 520, (30, 120, 220))

def header():
    img = Image.new('RGBA', (1200, 480))
    gradient(img, [(0, 0), (1200, 0), (1200, 480), (0, 480)], (38, 110, 200), (255, 214, 150))
    d = ImageDraw.Draw(img)
    d.ellipse([930, 60, 1050, 180], fill=(255, 236, 160))
    gradient(img, [(0, 330), (180, 160), (330, 290), (560, 130), (800, 310), (980, 210), (1200, 320), (1200, 480), (0, 480)], (90, 120, 170), (150, 170, 190))
    for base, amp, top, bottom in [(330, 35, (96, 170, 80), (45, 110, 55)), (400, 28, (150, 100, 55), (75, 45, 25))]:
        pts = [(x, base + amp * math.sin(x / 130 + base)) for x in range(0, 1201, 20)]
        gradient(img, pts + [(1200, 480), (0, 480)], top, bottom)
        d.line(pts, fill=(120, 196, 72), width=14)
    save(img, 'header')

header()

def app_icon():
    img = Image.new('RGBA', (512, 512))
    gradient(img, [(0, 0), (512, 0), (512, 512), (0, 512)], (40, 115, 210), (255, 215, 150))
    d = ImageDraw.Draw(img)
    d.ellipse([360, 55, 455, 150], fill=(255, 236, 160))
    pts = [(x, 360 - x * .16 + 14 * math.sin(x / 60)) for x in range(0, 513, 8)]
    gradient(img, pts + [(512, 512), (0, 512)], (150, 100, 55), (70, 42, 22))
    d.line(pts, fill=(105, 185, 65), width=30)
    car = Image.open('assets/car0_0.png')  # 300 px per metre
    wheel_img = Image.open('assets/wheel.png').resize((360, 360))
    full = Image.new('RGBA', (car.width, 720))
    full.alpha_composite(car, (0, 0))
    for side in (-1.3, 1.3):
        full.alpha_composite(wheel_img, (car.width // 2 + int(side * 300) - 180, int(1.65 * 300) - 180))
    full = full.crop(full.getbbox())
    full = full.resize((420, int(full.height * 420 / full.width)), Image.LANCZOS).rotate(9, Image.BICUBIC, expand=True)
    img.alpha_composite(full, ((512 - full.width) // 2, 338 - full.height // 2 - 40))
    for folder, size in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
        path = f'android/app/src/main/res/mipmap-{folder}'
        os.makedirs(path, exist_ok=True)
        img.resize((size, size), Image.LANCZOS).save(f'{path}/ic_launcher.png')
    img.save('/tmp/icon.png')

app_icon()

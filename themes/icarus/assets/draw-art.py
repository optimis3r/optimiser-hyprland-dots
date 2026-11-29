#!/usr/bin/env python3
"""Derive Icarus popup and Fastfetch artwork and redraw the Waybar icons."""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

assets = Path(__file__).resolve().parent
dst = assets.parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("source", nargs="?", type=Path, help="A new widescreen wallpaper master")
args = parser.parse_args()

wallpaper = assets / "wallpaper.jpg"
with Image.open(args.source or wallpaper) as source:
    frame = ImageOps.fit(source.convert("L"), (1920, 1080), Image.Resampling.LANCZOS)
if args.source:
    frame.save(wallpaper, quality=94, optimize=True)

# Leave the etched margin and dark wing in the popup crop.
panel = frame.crop((12, 84, 1130, 1045))
panel = ImageOps.fit(panel, (900, 780), Image.Resampling.LANCZOS)
panel = Image.blend(panel, Image.new("L", panel.size, 11), 0.27)
panel.save(assets / "underlay.jpg", quality=91, optimize=True)

# Keep the face and torso visible at Fastfetch's small terminal dimensions.
portrait = frame.crop((531, 267, 1125, 779))
portrait = ImageOps.fit(portrait, (432, 368), Image.Resampling.LANCZOS)
ImageOps.autocontrast(portrait, cutoff=(0, 0.3)).save(assets / "fetch.png", optimize=True)

for icon in ['launcher','rest','terminal','notifications','power','exit']:
    sprite=Image.new('RGBA',(72,72))
    d=ImageDraw.Draw(sprite)
    def line(points,width=1,fill='#dedcda'):
        d.line([(x*4,y*4) for x,y in points], fill=fill,width=width*4,joint='curve')
    if icon=='launcher':
        line([(2,6),(6,9),(9,3),(12,9),(16,6),(13,13),(9,15),(5,13),(2,6)])
        line([(9,3),(9,15)],fill='#aaa8a7')
        line([(4,10),(2,12)]); line([(14,10),(16,12)])
    elif icon=='rest':
        line([(9,4),(13,6),(15,9),(14,13),(11,15),(7,15),(4,13),(3,9),(5,6),(9,4)])
        line([(7,2),(11,2)]); line([(9,2),(9,4)]); line([(9,7),(9,10),(12,11)])
    elif icon=='terminal':
        line([(3,5),(7,9),(3,13)]); line([(9,13),(15,13)])
    elif icon=='notifications':
        line([(5,11),(5,7),(7,4),(11,4),(13,7),(13,11),(15,13),(3,13),(5,11)])
        line([(8,15),(10,15)])
    elif icon=='power':
        line([(5,6),(3,9),(3,12),(6,15),(12,15),(15,12),(15,9),(13,6)])
        line([(9,2),(9,9)])
    else:
        line([(8,3),(3,3),(3,15),(8,15)])
        line([(7,9),(15,9),(12,6)]); line([(15,9),(12,12)])
    sprite.resize((36,36),Image.Resampling.LANCZOS).save(dst/'icons'/f'{icon}.png')

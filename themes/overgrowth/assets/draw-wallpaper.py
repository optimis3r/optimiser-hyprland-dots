#!/usr/bin/env python3
"""Draw a ruined abbey on a 480×270 pixel grid."""
from pathlib import Path
from random import Random

from PIL import Image, ImageDraw

WIDTH, HEIGHT = 480, 270
rng = Random(97)
image = Image.new("RGB", (WIDTH, HEIGHT), "#10151f")
pen = ImageDraw.Draw(image)


def ground(points, color):
    outline = [points[0]]
    for (_, previous_y), (x, y) in zip(points, points[1:]):
        outline.extend(((x, previous_y), (x, y)))
    pen.polygon(outline + [(WIDTH - 1, HEIGHT - 1), (0, HEIGHT - 1)], fill=color)


def masonry(bounds, stone, joints, light):
    left, top, right, bottom = bounds
    pen.rectangle(bounds, fill=stone)
    for row, y in enumerate(range(top + 6, bottom, 7)):
        pen.line((left, y, right, y), fill=joints)
        for x in range(left + (4 if row % 2 else 9), right, 11):
            pen.line((x, y, x, min(y + 5, bottom)), fill=joints)
            if rng.randrange(3) != 0:
                pen.line((x + 1, y + 1, min(x + 4, right), y + 1), fill=light)


def arch(x, y, width, height, rim, interior):
    middle = x + width // 2
    spring = y + width - 1
    bottom = y + height
    surround = [(x, bottom), (x, spring), (x + 2, spring - 6),
                (middle - 2, y + 3), (middle, y), (middle + 2, y + 3),
                (x + width - 2, spring - 6), (x + width, spring),
                (x + width, bottom)]
    pen.polygon(surround, fill=interior)
    pen.line(surround, fill=rim)
    return middle, spring


for y, tone in [(48, "#151c29"), (81, "#1b2431"), (119, "#242e3a"), (151, "#2b3540")]:
    pen.rectangle((0, y, WIDTH - 1, HEIGHT - 1), fill=tone)
for x, y in [(31, 32), (62, 69), (104, 37), (135, 51), (185, 35),
             (222, 54), (279, 27), (319, 49), (379, 36), (446, 60), (466, 38)]:
    pen.point((x, y), fill=rng.choice(("#565c64", "#646970", "#7f8182")))
pen.polygon([(303, 71), (308, 64), (320, 64), (327, 71), (327, 83),
             (320, 90), (308, 90), (301, 84), (301, 76)], fill="#b9b3a5")
pen.rectangle((306, 80, 322, 82), fill="#a49fa0")
pen.rectangle((316, 70, 322, 74), fill="#aaa6a0")

ground([(0, 145), (37, 136), (79, 126), (117, 142), (149, 140), (181, 128),
        (218, 141), (247, 133), (289, 147), (330, 137), (367, 143),
        (413, 121), (451, 129), (479, 138)], "#222c35")
ground([(0, 169), (49, 176), (90, 163), (122, 153), (172, 174), (212, 167),
        (239, 169), (270, 160), (322, 162), (364, 157), (408, 162), (479, 153)],
       "#1b272d")

# The approach winds past the ruined outer wall along the left bank.
ground([(0, 201), (55, 207), (92, 204), (140, 193), (185, 188), (216, 184),
        (256, 179), (291, 175), (341, 174), (379, 168), (428, 173), (479, 168)],
       "#283331")
ground([(0, 216), (53, 227), (100, 224), (146, 214), (194, 207), (232, 203),
        (278, 200), (315, 199), (355, 195), (420, 190), (479, 184)], "#1b2524")
for x in range(3, WIDTH, 6):
    y = rng.randrange(211, HEIGHT - 2)
    pen.line((x, y, x + rng.randrange(1, 5), y),
             fill=rng.choice(("#222d29", "#2e352d", "#353b32")))

pen.polygon([(64, 269), (146, 269), (194, 235), (214, 233), (214, 222),
             (237, 220), (250, 211), (273, 210), (273, 199), (297, 194),
             (297, 187), (328, 186), (331, 177), (298, 177), (286, 187),
             (262, 187), (259, 195), (239, 195), (230, 202), (206, 207),
             (195, 216), (171, 220), (171, 229), (145, 232), (127, 242)],
            fill="#303834")
for x, y, width in [(99, 258, 29), (136, 246, 27), (169, 232, 24),
                    (203, 218, 17), (239, 206, 18), (280, 190, 16), (308, 182, 13)]:
    pen.rectangle((x, y, x + width, y + 2), fill="#46504a")
    pen.line((x + 3, y + 3, x + width, y + 3), fill="#222a29")

# Stone ruin. Jagged stepped edges, pointed windows, and buttresses are all pixel geometry.
masonry((311, 113, 398, 178), "#323941", "#242d34", "#40464d")
masonry((281, 101, 313, 178), "#354049", "#26303a", "#444e55")
masonry((384, 94, 406, 172), "#2a343c", "#202933", "#36444a")
pen.polygon([(284, 123), (284, 95), (289, 95), (289, 86), (295, 86), (295, 93),
             (303, 93), (303, 83), (308, 83), (308, 92), (313, 92), (313, 123)],
            fill="#354049")
pen.polygon([(313, 116), (313, 107), (319, 107), (319, 102), (325, 102),
             (325, 94), (332, 94), (332, 88), (337, 88), (337, 78), (342, 78),
             (342, 89), (348, 89), (348, 94), (355, 94), (355, 103),
             (363, 103), (363, 111), (371, 111), (371, 116)], fill="#323941")
pen.line([(313, 106), (322, 106), (322, 100), (331, 100), (331, 92),
          (337, 92), (337, 80)], fill="#52615f")
pen.polygon([(386, 99), (386, 89), (389, 89), (389, 84), (394, 84), (394, 90),
             (398, 90), (398, 80), (402, 80), (402, 87), (406, 87), (406, 99)],
            fill="#2a343c")

middle, spring = arch(326, 104, 26, 53, "#59676b", "#1b252e")
pen.polygon([(329, 146), (329, spring), (333, 118), (middle, 108),
             (345, 118), (349, spring), (349, 146)], fill="#4b465d")
pen.rectangle((middle - 1, 115, middle + 1, 146), fill="#292d39")
pen.line((330, 134, 348, 134), fill="#2a303a")
pen.line((331, 132, 338, 117), fill="#686075")
pen.line((340, 117, 347, 132), fill="#686075")
pen.rectangle((330, 138, 334, 145), fill="#62526a")
pen.rectangle((344, 137, 347, 144), fill="#786072")
arch(291, 115, 10, 23, "#4f5a60", "#19232b")
arch(390, 111, 9, 26, "#46565c", "#17212a")
arch(331, 154, 13, 24, "#536065", "#171d25")
for x in (283, 311, 368):
    pen.polygon([(x, 132), (x + 4, 132), (x + 4, 168), (x + 6, 168),
                 (x + 6, 177), (x - 4, 177), (x - 4, 167), (x, 167)],
                fill="#3c4a4e")
    pen.line((x, 134, x, 166), fill="#505e5d")
    pen.line((x - 3, 167, x + 5, 167), fill="#4a5856")
for x, y in [(284,170),(305,153),(353,175),(369,165),(380,171),(396,158),(324,175)]:
    pen.line((x, y, x + 6, y), fill="#4f5b47")
    pen.point((x + 2, y + 1), fill="#59634e")

# Bare trunks frame the path. Repeated colors keep the foliage quiet at the top edge.
for x, baseline, h in [(7, 222, 93), (67, 205, 71), (108, 198, 44), (435, 191, 80), (468, 218, 112)]:
    tint = "#141d21"
    top = baseline - h
    pen.polygon([(x - 3, baseline), (x, top + 11), (x + 2, top), (x + 3, top + 12),
                 (x + 5, baseline)], fill=tint)
    for dx, rise in [(-17, 13), (15, 27), (-25, 38)]:
        y = top + rise
        pen.line([(x + 1, y + 17), (x + dx // 2, y + 7), (x + dx, y)], fill=tint, width=3)
        pen.line([(x + dx // 2, y + 8), (x + dx // 2 - 1, y)], fill=tint, width=2)
for x, y in [(203, 214), (268, 198)]:
    pen.rectangle((x, y - 7, x + 1, y), fill="#554b42")
    pen.rectangle((x - 1, y - 10, x + 2, y - 8), fill="#a68465")
    pen.point((x + 1, y - 9), fill="#c1a680")

image.resize((1920, 1080), Image.Resampling.NEAREST).save(
    Path(__file__).with_name("wallpaper.png")
)

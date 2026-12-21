"""Assemble the orthographic renders and synthesize two short positional sounds."""
import math
from pathlib import Path
import random
import struct
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFilter

raw = Path(sys.argv[1])
assets = Path('transportation-galore/mechanical-bucket-brigade/art')
assets.mkdir(exist_ok=True)


def read(name):
    im = Image.open(raw / (name+'.png')).convert('RGBA')
    x, y, w, h = im.getbbox()
    assert x and y and w < im.width and h < im.height, name
    return im


def shadow(im, x, y):
    alpha = im.getchannel('A').filter(ImageFilter.GaussianBlur(2))
    layer = Image.new('RGBA', im.size)
    layer.putalpha(alpha.point(lambda v: v*.41))
    result = Image.new('RGBA', im.size)
    result.alpha_composite(layer, (x, y))
    result.alpha_composite(im)
    return result


def save(im, name):
    im.save(assets / (name+'.png'), optimize=True)


def sheet(images, columns):
    w, h = images[0].size
    output = Image.new('RGBA', (columns*w, (len(images)//columns)*h))
    for i, image in enumerate(images):
        output.paste(image, ((i % columns)*w, (i//columns)*h))
    return output


for role in ('arm', 'station', 'junction'):
    body = shadow(read(role), 24, 11)
    arrow = Image.new('RGBA', body.size)
    draw = ImageDraw.Draw(arrow)
    draw.polygon([(128, 48), (108, 66), (118, 66), (118, 76), (138, 76),
                  (138, 66), (148, 66)], '#ffc246', '#28201a', width=3)
    save(sheet([Image.alpha_composite(body, arrow.rotate(-90*i)) for i in range(4)], 4), role)
    icon = read(role)
    icon.alpha_composite(read('e5'), (-160, -144))
    save(icon.crop(icon.getbbox()).resize((64, 64), Image.Resampling.LANCZOS), role+'-icon')

reach = Image.new('RGBA', (832, 832))
for i in range(4):
    draw = ImageDraw.Draw(reach)
    draw.rounded_rectangle((386, 2, 446, 62), radius=8, outline='#ffcd4fe0', width=5)
    for y in range(78, 340, 23):
        draw.line((416, y, 416, y+12), fill='#ffcd4fbb', width=4)
    reach = reach.rotate(90)
save(reach, 'reach')

for direction in sys.argv[2]:
    for full in (False, True):
        frames = []
        for f in [*range(19), 18, 18, 18, 17, 16, 15]:
            key = ('back-' if len(frames) >= 20 else '')+direction+str(f)
            image = read(key)
            if full:
                image.alpha_composite(read('load-'+key))
            frames.append(shadow(image, 41, 26))
        save(sheet(frames, 5), direction+('-full' if full else '-empty'))

rng = random.Random(12)
for name in ('latch', 'lift'):
    pcm = bytearray()
    for i in range(10584):
        t = i/44100
        noise = rng.uniform(-1, 1)
        if name == 'latch':
            v = sum(math.sin(2*math.pi*t*hz) for hz in (241, 559, 1094, 2230))*.18
            v = v*math.exp(-21*t)+noise*.25*math.exp(-120*t)
        else:
            v = (.13*noise+.22*math.sin(2*math.pi*t*(92+110*t)))*math.sin(t*math.pi/.24)
        pcm.extend(struct.pack('<h', int(v*27000)))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', '44100', '-ac', '1',
                    '-i', '-', '-c:a', 'libvorbis', assets / (name+'.ogg')], input=pcm, check=True)

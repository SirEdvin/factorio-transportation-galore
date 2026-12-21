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
    save(sheet([shadow(read(role+'-'+d), 24, 11) for d in 'nesw'], 4), role)
    icon = read(role+'-e')
    icon.alpha_composite(read('e4'), (-192, -176))
    save(icon.crop(icon.getbbox()).resize((64, 64), Image.Resampling.LANCZOS), role+'-icon')

reach = Image.new('RGBA', (1600, 1600))
for i in range(4):
    draw = ImageDraw.Draw(reach)
    for y in (32, 416):
        draw.rounded_rectangle((770, y-30, 830, y+30), radius=8, outline='#ffcd4fe0', width=5)
        for dash in range(y+46, min(y+340, 720), 23):
            draw.line((800, dash, 800, dash+12), fill='#ffcd4fbb', width=4)
    reach = reach.rotate(90)
save(reach, 'reach')

for direction in [prefix+d for prefix in ('', 'long-') for d in sys.argv[2]]:
    for full in (False, True):
        frames = []
        for f in [*range(19), 18, 18, 18, 17, 16, 15]:
            key = direction[:-1]+('back-' if len(frames) >= 20 else '')+direction[-1]+str(f)
            image = read(key)
            if full:
                image.alpha_composite(read('load-'+key))
            frame = shadow(image, 44, 18)
            pad = (frame.width-384)//2
            if direction[-1] in 'ew':
                frame = frame.crop((0, pad, frame.width, pad+384))
            else:
                frame = frame.crop((pad, 0, pad+384, frame.height))
            x, y, right, bottom = frame.getbbox()
            assert x and y and right < frame.width and bottom < frame.height, (key, frame.getbbox())
            frames.append(frame)
        save(sheet(frames, 5), direction+('-full' if full else '-empty'))

if '--audio' not in sys.argv:
    sys.exit(0)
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

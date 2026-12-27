"""Assemble the orthographic renders and synthesize two short positional sounds."""
import math
from pathlib import Path
import random
import struct
import subprocess
import sys

from PIL import Image, ImageFilter

raw = Path(sys.argv[1])
assets = Path('transportation-galore/mechanical-bucket-brigade/art')
assets.mkdir(exist_ok=True)


def read(name):
    im = Image.open(raw / (name+'.png')).convert('RGBA')
    x, y, w, h = im.getbbox()
    assert x and y and w < im.width and h < im.height, name
    return im


for name in ('heel', 'jib', 'knuckle', 'bail', 'bundle', 'ladle0', 'ladle1', 'ladle2', 'ladle3', 'liquid', 'glint', 'jet'):
    im = read(name)
    im.save(assets / ('reach-'+name+'.png'))
    if name in ('heel', 'jib', 'ladle0'):
        shade = Image.new('RGBA', im.size)
        shade.putalpha(im.getchannel('A').filter(ImageFilter.GaussianBlur(2)).point(lambda a: a*.37))
        shade.save(assets / ('reach-shade-'+name+'.png'))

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

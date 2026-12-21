"""python3 art/couriers/pack.py OUT"""
from pathlib import Path
import math
import random
import struct
import subprocess
import sys
from PIL import Image, ImageFilter, ImageDraw

source = Path(sys.argv[1])
art = Path('transportation-galore/clockwork-couriers/art')
art.mkdir(exist_ok=True, parents=True)


def sprite(role, i=0):
    image = Image.open(source/f'{role}-{i}.png').convert('RGBA')
    shadow = Image.new('RGBA',image.size)
    shadow.putalpha(image.getchannel('A').filter(ImageFilter.GaussianBlur(2)).point(lambda a:a*.57))
    frame = Image.new('RGBA',image.size)
    frame.alpha_composite(shadow,(5,4))
    frame.alpha_composite(image)
    return frame


def strip(name, frames):
    size = frames[0].width
    sheet = Image.new('RGBA',(size*len(frames),size))
    for i, frame in enumerate(frames):
        sheet.alpha_composite(frame,(i*size,0))
    sheet.save(art/f'{name}.png')


for d in range(4):
    for pose in ('walk','fold'):
        name = f'{pose}{d}'
        strip(name, [sprite(name,i) for i in range(8)])
for role in ('wheel','chuck','loader','unloader'):
    strip(role,[sprite(role,i) for i in range(8)])
for role in ('beetle','loader','unloader','burner','electric','arrow','junction'):
    image = sprite('walk1' if role=='beetle' else role)
    if role in ('burner','electric'):
        strip(role,[image])
        image.alpha_composite(sprite('wheel'))
    if role in ('arrow','junction'):
        strip(role,[image.rotate(-90*i) for i in range(4)])
    image.crop(image.getbbox()).resize((64,64),Image.Resampling.LANCZOS).save(art/f'{role}-icon.png')
# The fixed rails remain visible in ghosts; only the moving tray is scripted.
rails = sprite('unloader')
rails.paste(sprite('loader').crop((64,0,128,128)),(64,0))
rails.save(art/'dock.png')
for mode in ('stop','pass','sort'):
    im = Image.new('RGBA',(64,64))
    pen = ImageDraw.Draw(im)
    if mode=='sort':
        pen.ellipse((9,9,54,54),fill='#242127',outline='#fcc74b',width=4)
        pen.polygon([(15,32),(32,15),(49,32),(32,49)],fill='#4db5aa')
        pen.line((32,32,32,14),fill='#fff4c2',width=5)
        strip(mode,[im.rotate(-45*i,resample=Image.Resampling.BICUBIC) for i in range(8)])
        continue
    else:
        pen.polygon([(15,16),(32,1),(49,16),(38,16),(38,22),(26,22),(26,16)],fill='#ffdc70',outline='black',width=2)
        for x in ([7] if mode=='stop' else [7,26,45]):
            pen.rectangle((x,54,x+(50 if mode=='stop' else 12),61),fill='#fff4c2',outline='black',width=2)
    im.save(art/f'{mode}.png')
rng = random.Random(12)
wave = bytearray()
for i in range(11520):
    t = i/48000
    sound = sum((math.sin(t*f*math.tau)+rng.uniform(-1,1))*math.exp(-t*decay) for f,decay in [(95,24),(317,32),(1540,51)])
    wave.extend(struct.pack('<h', int(sound*5150)))
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar','48000','-ac','1','-i','-',str(art/'fold.ogg')],input=wave,check=True)

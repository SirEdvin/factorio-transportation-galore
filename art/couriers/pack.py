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
    x,y,r,b = image.getbbox()
    width = 288 if role=='unloader' else 192
    assert image.size==(width,width) and min(x,y,width-r,width-b)>0, (role,i,image.getbbox())
    if role.startswith(('walk','fold','jump')):
        canvas = Image.new('RGBA',(216,216))
        canvas.alpha_composite(image,(12,12))
        image = canvas
    image = image.resize((image.width*2//3,)*2,Image.Resampling.LANCZOS)
    image = Image.merge('RGBA',(*image.convert('RGB').filter(ImageFilter.UnsharpMask(1.3,112,3)).split(),image.getchannel('A')))
    if role.startswith('jump'):
        shadow = Image.new('RGBA',image.size)
        shadow.putalpha(image.getchannel('A').filter(ImageFilter.GaussianBlur(2.1)).point(lambda a:a*.66))
        shadow.save(art/f'shade-{role}.png')
        return image
    shadow = Image.new('RGBA',image.size)
    shadow.putalpha(image.getchannel('A').filter(ImageFilter.GaussianBlur(1.3)).point(lambda a:a*.59))
    frame = Image.new('RGBA',image.size)
    frame.alpha_composite(shadow,(4,2) if role in ('arrow','roller','junction') else (10,6))
    frame.alpha_composite(image)
    return frame


def strip(name, frames):
    size = frames[0].width
    sheet = Image.new('RGBA',(size*min(8,len(frames)),size*((len(frames)+7)//8)))
    for i, frame in enumerate(frames):
        assert all(0<v<size for v in frame.getbbox()), (name,i,frame.getbbox())
        sheet.alpha_composite(frame,(i%8*size,i//8*size))
    sheet.save(art/f'{name}.png')


# The native four-way sheet turns the shoe with the entity, including ghosts.
if sys.argv[-1]!='jump':
    rollers = [sprite('roller',d) for d in range(4)]
    strip('roller',rollers)
    for role in ('dock','burner','electric'):
        body = sprite(role)
        strip(role,[Image.alpha_composite(body,roller) for roller in rollers])
    if sys.argv[-1]=='exits': sys.exit(0)

for d in range(4):
    strip(f'jump{d}',[sprite(f'jump{d}')])
if sys.argv[-1]=='jump':
    sys.exit(0)

for d in range(4):
    for pose in ('walk','fold'):
        name = f'{pose}{d}'
        strip(name, [sprite(name,i) for i in range(16 if pose=='walk' else 8)])
for role in ('wheel','chuck','loader','unloader'):
    strip(role,[sprite(role,i) for i in range(48 if role=='chuck' else 24)])
for role in ('beetle','loader','unloader','burner','electric','arrow','junction'):
    image = sprite('walk1' if role=='beetle' else role)
    if role in ('burner','electric'):
        image.alpha_composite(sprite('wheel'))
        image.alpha_composite(sprite('chuck'))
    if role=='arrow':
        strip(role,[sprite(role,i) for i in range(4)])
    if role=='junction':
        strip(role,[image]*4)
    if role in ('loader','unloader'):
        rails = Image.new('RGBA',image.size)
        pad = (image.width-128)//2
        rails.alpha_composite(sprite('dock'),(pad,pad+(16 if role=='unloader' else 0)))
        rails.alpha_composite(image)
        image = rails
    image.crop(image.getbbox()).resize((64,64),Image.Resampling.LANCZOS).save(art/f'{role}-icon.png')
for mode in ('turn','sort'):
    im = Image.new('RGBA',(64,64))
    pen = ImageDraw.Draw(im)
    if mode=='sort':
        pen.ellipse((9,9,54,54),fill='#242127',outline='#fcc74b',width=4)
        pen.polygon([(15,32),(32,15),(49,32),(32,49)],fill='#4db5aa')
        pen.line((32,32,32,14),fill='#fff4c2',width=5)
        strip(mode,[im.rotate(-45*i,resample=Image.Resampling.BICUBIC) for i in range(8)])
        continue
    pen.polygon([(10,30),(32,5),(54,30),(40,30),(40,56),(24,56),(24,30)],fill='#ffdc70',outline='black',width=4)
    im.save(art/f'{mode}.png')
rng = random.Random(12)
wave = bytearray()
for i in range(11520):
    t = i/48000
    sound = sum((math.sin(t*f*math.tau)+rng.uniform(-1,1))*math.exp(-t*decay) for f,decay in [(95,24),(317,32),(1540,51)])
    wave.extend(struct.pack('<h', int(sound*5150)))
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar','48000','-ac','1','-i','-',str(art/'fold.ogg')],input=wave,check=True)

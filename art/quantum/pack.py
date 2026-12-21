"""Pack two bearing races and sliding doors at 64px per tile."""
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

root = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/quantum-exchange/art'
out.mkdir(parents=True, exist_ok=True)


def load(name):
    return Image.open(root / (name+'.png')).convert('RGBA')


def half(im):
    box = im.getbbox()
    if box:
        l, t, r, b = box
        assert min(l,t,im.width-r,im.height-b) >= 5, box
    return im.resize((im.width//2, im.height//2), Image.Resampling.LANCZOS)


base = half(load('bed'))
base.save(out / 'chamber.png')
shadow = load('shadow').getchannel('A').point(lambda a: max(0, a-60)*.67)
black = Image.new('RGBA', shadow.size)
black.putalpha(shadow)
half(black).save(out / 'shadow.png')
strip = Image.new('RGBA', (192*8,192*3))
a,b = load('outer'),load('inner')
for i in range(24):
    angle = 90*i/24
    frame = a.rotate(angle, Image.Resampling.BICUBIC)
    frame.alpha_composite(b.rotate(-angle, Image.Resampling.BICUBIC))
    frame = half(frame)
    strip.paste(frame, (192*(i%8),192*(i//8)))
    if i == 0:
        base.alpha_composite(frame,(96,60))
strip.save(out / 'rings.png')

left,right = load('left'),load('right')
mask = Image.new('L',(192,192))
ImageDraw.Draw(mask).ellipse((7,7,184,184),fill=255)
strip = Image.new('RGBA',(576,576))
for i in range(36):
    gap = round(90*(abs(i-18)/18))
    frame = Image.new('RGBA',mask.size)
    frame.alpha_composite(left,(-32-gap,-32))
    frame.alpha_composite(right,(-32+gap,-32))
    frame.putalpha(ImageChops.multiply(frame.getchannel('A'),mask))
    frame = half(frame)
    strip.paste(frame, (96*(i%6),96*(i//6)))
    if i==0: assert not frame.getbbox()
    if i==18: base.alpha_composite(frame,(144,108))
strip.save(out / 'shutters.png')
base.crop((60,28,324,292)).resize((64,64), Image.Resampling.LANCZOS).save(out / 'chamber-icon.png')
load('weight').resize((64,64), Image.Resampling.LANCZOS).save(out / 'weight.png')

"""Mark outputs with brass chevrons. Reverse the flash into the braking bank."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw

out = Path(__file__).resolve().parents[2] / 'transportation-galore/magnetic-freight-rails/art'
out.mkdir(parents=True, exist_ok=True)


def sheet(name, frames):
    size = frames[0].width
    strip = Image.new('RGBA', (size*len(frames),size))
    for i, frame in enumerate(frames):
        strip.paste(frame,(size*i,0))
    strip.save(out / (name+'.png'))


def mark(im, x, y, angle):
    stamp = Image.new('RGBA',(32,32))
    d = ImageDraw.Draw(stamp)
    for width, color in [(9,'#17130e'),(4,'#ffec93')]:
        d.line([(9,18),(16,11),(23,18)],fill=color,width=width,joint='curve')
    im.alpha_composite(stamp.rotate(angle), (x-16,y-16))


for path in sorted(Path(sys.argv[1]).glob('*.png')):
    p = Image.open(path).convert('RGBA')
    name = path.stem
    assert p.width == p.height == (256 if name=='station' else 128)
    assert min(p.getbbox()[:2])>0 and max(p.getbbox()[2:])<p.width
    if name == 'station':
        mark(p,64,43,0)
        mark(p,192,43,180)
    elif name!='shell':
        if name in ('diagonal','arc-right','arc-left'):
            sign = -1 if name=='arc-left' else 1
            mark(p,64+sign*21,41,-45*sign)
        elif name in ('left','right'):
            sign = -1 if name=='left' else 1
            mark(p,64+sign*22,60,-90*sign)
        else:
            mark(p,64,39,0)
            if name in ('branch','crossing'):
                mark(p,86,60,-90)
    poses = [p.rotate(-90*i) for i in range(4)]
    sheet(name, poses[:1] if name=='shell' else poses)
    p.crop(p.getbbox()).resize((64,64),Image.Resampling.LANCZOS).save(out/(name+'-icon.png'))

for name, color in [('boost','#63ebff'),('regen','#ff9a43')]:
    frames = []
    for i in range(8):
        p = Image.new('RGBA',(128,128))
        d = ImageDraw.Draw(p)
        for x in (41,86):
            y = 89-i*8 if name=='boost' else 33+i*8
            d.ellipse((x-11,y-11,x+11,y+11),fill=color+'88')
            d.rounded_rectangle((x-8,y-5,x+8,y+5),radius=4,fill=color)
            d.line((x-6,y,x+6,y),fill='white',width=4)
        frames.append(p)
    sheet(name,frames)

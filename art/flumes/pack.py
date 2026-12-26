"""Pack Blender sprites with a three-tile current and placement/Alt stencils."""
from math import atan2, hypot, sin, tau
from pathlib import Path
from random import Random
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

frames = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/hydraulic-flumes/art'
out.mkdir(parents=True, exist_ok=True)


def canvas():
    return Image.new('RGBA',(128,128))


def read(name):
    p = Image.open(frames / (name+'.png')).convert('RGBA')
    x, y, w, h = p.getbbox()
    assert p.size == (128,128) and min(x,y)>0 and max(w,h)<128, name
    return p


def shade(p,dx,dy):
    shadow = canvas()
    shadow.putalpha(ImageChops.offset(p.getchannel('A'),dx,dy).filter(ImageFilter.GaussianBlur(2)).point(lambda a:a*.61))
    return Image.alpha_composite(shadow,p)


def sheet(name, images):
    image = Image.new('RGBA', (128*len(images),128))
    for i, frame in enumerate(images):
        image.paste(frame, (128*i,0))
    image.save(out / (name+'.png'))


# Longitudinal eddies and broken foam crests scroll together across tile seams.
water = Image.new('RGB',(64,192))
rng = Random(31)
for y in range(192):
    a = y*tau/192
    for x in range(64):
        v = x + 2*sin(a*5+x*.34) + 1.6*sin(a*3+x*.13)
        tone = 8*sin(v*.43+a*2)+6*sin(v*.9-a*4)+4*sin(v*1.41+a*2)+rng.uniform(-4,4)
        water.putpixel((x,y),(int(40+tone*.66),int(71+tone*.8),int(76+tone*.9)))
d = ImageDraw.Draw(water)
for i in range(74):
    x,y = rng.randrange(8,56),rng.randrange(192)
    width = rng.choice((1,1,2,3))
    for k in (y,y-192):
        d.line([(x,k),(x+1,k+3),(x-1,k+9)],fill=(65,107,114),width=width)
        if i%3==0:
            d.line([(x,k),(x+1,k+2),(x,k+5)],fill=(124,162,165),width=width)
            d.point((x+1,k+8),fill=(155,189,191))
current = []
for i in range(24):
    p = canvas()
    p.paste(ImageChops.offset(water,0,-8*i).crop((0,0,64,64)),(32,32))
    current.append(p)
sheet('water',current)

corner = canvas()
corner.paste(read('elbow-bed').crop((32,32,96,96)).convert('RGB'),(32,32))
corner.save(out/'elbow-bed.png')
trim = canvas()
trim.paste(read('elbow').crop((32,27,96,91)),(32,32))
shade(trim,2,1).save(out/'elbow.png')
# Wrap one tile of the same current around the northeast elbow. Reverse for the other hand.
flow = [canvas() for _ in current]
for y in range(64):
    for x in range(64):
        r = hypot(63.5-x,y+.5)
        if 6 <= r <= 58:
            v = int(atan2(y+.5,63.5-x)*256/tau)
            for i,p in enumerate(flow):
                p.putpixel((x+32,y+32),water.getpixel((63-int(r),(v+8*i)%192))+(255,))
sheet('bend',flow)

for role in ('scoop','rollers'):
    for i in range(4):
        parts = [shade(read(f'{role}-{i}-{j}'),6,4) for j in range(8)]
        sheet(role+(f'-{i}' if i else ''),parts)

bed = canvas()
bed.paste(read('bed').crop((32,32,96,96)).convert('RGB'),(32,32))
bed.save(out/'bed.png')
paint = read('flow-paint')
read('parked-sluice').save(out/'parked-sluice.png')
for name,base,turns,offset in [('dry-bed',bed,[0],12), ('dry-bend',corner,[0],17),
                               ('dry-return',corner,[1],17), ('dry-fork',bed,[0,1],18)]:
    marked = base.copy()
    for turn in turns:
        marked.alpha_composite(ImageChops.offset(paint,0,-offset).rotate(-90*turn))
    assert marked.getbbox() == base.getbbox()
    marked.save(out/(name+'.png'))
rim = canvas()
rim.paste(read('rim').crop((32,28,44,92)),(32,32))
rim = shade(rim,4,0)
rim.save(out/'rim.png')
crate = shade(read('crate'),8,5)
foam = ImageDraw.Draw(crate)
for x,y in [(35,57),(36,78),(92,73),(93,49),(77,86),(47,86)]:
    foam.arc((x-2,y-3,x+2,y+3),35,175,fill='#bededcce',width=2)
crate.save(out/'crate.png')

steel = Image.open(frames/'steel-crate.png').convert('RGBA')
steel = shade(steel.resize((128,128),Image.Resampling.LANCZOS),8,5)
foam = ImageDraw.Draw(steel)
for x,y in [(32,57),(34,77),(95,73),(96,49),(77,86),(47,86)]:
    foam.arc((x-2,y-3,x+2,y+3),35,175,fill='#bededcce',width=2)
steel.save(out/'steel-crate.png')
icon = Image.open(frames/'steel-crate-icon.png').convert('RGBA')
icon = ImageOps.pad(icon.crop(icon.getbbox()),(60,60),method=Image.Resampling.LANCZOS)
ImageOps.expand(icon,border=2,fill=(0,0,0,0)).save(out/'steel-crate-icon.png')


def stencil(sluice, vertical=False):
    mark = canvas()
    d = ImageDraw.Draw(mark)
    for x,y in ([(64,39),(89,64)] if sluice else [(64,39)]):
        d.rounded_rectangle((x-9,y-8,x+9,y+8),radius=4,fill='#201e1b')
        if not sluice:
            d.line([(x-6,y+3),(x,y-3),(x+6,y+3)],fill='#ffe28e',width=3)
        else:
            if y==39 or not vertical:
                d.rectangle((x-5,y-1,x+5,y+1),fill='#fff5b4')
            if y==39 or vertical:
                d.rectangle((x-1,y-5,x+1,y+5),fill='#fff5b4')
    return mark


stencil(False).save(out/'channel-mark.png')
stencil(True).save(out/'sluice-mark.png')
stencil(True,True).save(out/'sluice-vertical.png')
for role in ('channel','pump','advanced-pump','loader','collector','sluice','entrance','exit','crate'):
    poses = []
    if role!='crate':
        for i in range(4):
            pose = bed.copy()
            pose.alpha_composite(current[0].rotate(-90*i))
            for side in ([0] if role=='sluice' else [0,180]):
                pose.alpha_composite(rim.rotate(side-90*i))
            if role!='channel':
                count = 1 if role in ('entrance','exit') else 8
                parts = [shade(read(f'{role}-{i}-{j}'),11,6) for j in range(count)]
                sheet(role+(f'-{i}' if i else ''),parts)
                pose.alpha_composite(parts[-1] if role=='sluice' else parts[0])
            if i==0:
                preview = pose.copy()
            pose.alpha_composite(stencil(role=='sluice',i%2).rotate(-90*i))
            # Runtime draws the live machinery above this placement picture.
            pose.putalpha(bed.getchannel('A'))
            poses.append(pose)
        sheet(role+'-base',poses)
    else:
        preview = crate
    preview.crop(preview.getbbox()).resize((64,64),Image.Resampling.LANCZOS).save(out / (role+'-icon.png'))

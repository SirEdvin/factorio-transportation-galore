"""Pack the north-facing mechanisms and draw the flowing water, stencils and previews."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw

frames = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/hydraulic-flumes/art'
out.mkdir(parents=True, exist_ok=True)


def read(name):
    p = Image.open(frames / (name+'.png')).convert('RGBA')
    x, y, w, h = p.getbbox()
    assert p.size == (128,128) and min(x,y)>0 and max(w,h)<128, name
    return p


def sheet(name, images):
    image = Image.new('RGBA', (128*len(images),128))
    for i, frame in enumerate(images):
        image.paste(frame, (128*i,0))
    image.save(out / (name+'.png'))


def water(frame):
    image = Image.new('RGBA',(128,128))
    d = ImageDraw.Draw(image)
    d.rectangle((32,32,95,95), fill=(15,64,78,228))
    for i in range(19):
        x = i*17%60 + 34
        y = (i*23 - frame*4)%32
        for k in (-1,0,1):
            a = 32+y+32*k
            d.line((x,max(32,a),x,min(95,a+5+i%8)), fill=(40,125,155,190) if i%4 else (143,213,218,230), width=1+i%3)
    image.putalpha(image.getchannel('A').crop((32,32,96,96)).crop((-32,-32,96,96)))
    return image


sheet('water', [water(i) for i in range(8)])
for part in ('rim','crate'):
    read(part).save(out / (part+'.png'))
for role in ('channel','pump','loader','collector','sluice','entrance','exit','crate'):
    preview = read('bed')
    if role == 'crate':
        preview = read('crate')
    else:
        if role == 'channel':
            preview.alpha_composite(water(0))
        for angle in (0,180):
            if role!='sluice' or angle==0:
                preview.alpha_composite(read('rim').rotate(angle))
        if role != 'channel':
            poses = [read(f'{role}-{i}') for i in range(1 if role in ('entrance','exit') else 8)]
            sheet(role,poses)
            preview.alpha_composite(poses[0])
        stencil = Image.new('RGBA',(128,128))
        d = ImageDraw.Draw(stencil)
        for x,y in ([(64,38),(91,64)] if role=='sluice' else [(64,39)]):
            d.rounded_rectangle((x-8,y-7,x+8,y+7),radius=3,fill='#201e1b')
            if role=='sluice':
                d.rectangle((x-5,y-1,x+5,y+1),fill='#fff5b4')
                if y==38:
                    d.rectangle((x-1,y-5,x+1,y+5),fill='#fff5b4')
            else:
                d.line([(x-6,y+3),(x,y-3),(x+6,y+3)],fill='#ffe28e',width=3)
        marks = [stencil]*4
        if role == 'sluice':
            # Keep the minus horizontal when the gate points east or west.
            vertical = stencil.copy()
            d = ImageDraw.Draw(vertical)
            d.rectangle((85,59,97,69),fill='#201e1b')
            d.rectangle((90,59,92,69),fill='#fff5b4')
            vertical.save(out / 'sluice-vertical.png')
            marks[1] = marks[3] = vertical
        poses = [Image.alpha_composite(preview,mark).rotate(-90*i) for i,mark in enumerate(marks)]
        preview = poses[0]
        sheet(role+'-base', poses)
        if role in ('channel','sluice'):
            stencil.save(out / (role+'-mark.png'))
    preview.crop(preview.getbbox()).resize((64,64),Image.Resampling.LANCZOS).save(out / (role+'-icon.png'))
read('bed').save(out / 'bed.png')

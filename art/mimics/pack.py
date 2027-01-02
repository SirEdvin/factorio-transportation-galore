"""python3 -B art/mimics/pack.py FRAMES DESTINATION"""
import json
from pathlib import Path
import subprocess
import sys
from PIL import Image, ImageDraw, ImageFilter

frames,dest=map(Path,sys.argv[1:])
art=Path(__file__).resolve().parents[1]
dest.mkdir(parents=True,exist_ok=True)
subprocess.run([sys.executable,art/'pack-research.py',dest,frames/'research.png'],check=True)
subprocess.run([sys.executable,art/'brigade/pack-icons.py',dest,frames/'bay-icon.png',frames/'mimic-icon.png'],check=True)


def hull(points):
    def chain(seq):
        result=[]
        for p in seq:
            while len(result)>1:
                a,b=result[-2:]
                if (b[0]-a[0])*(p[1]-a[1])>(b[1]-a[1])*(p[0]-a[0]): break
                result.pop()
            result.append(tuple(p))
        return result[:-1]
    return chain(sorted(points))+chain(sorted(points,reverse=True))


def sprite(name):
    src=Image.open(frames/(name+'.png')).convert('RGBA')
    shadow=Image.new('RGBA',src.size)
    draw=ImageDraw.Draw(shadow)
    for points in json.loads((frames/(name+'.json')).read_text()):
        draw.polygon(hull(points),fill=(0,0,0,155))
    # Native entity shadows are opaque masks outside Factorio's shadow pass.
    # Project the raised box into the leg shadow, with one shared opacity.
    if name!='bay':
        rise=int(name.split('-')[1])/12 if name.startswith('lift-') else 1
        points=[]
        for z in (.424*rise,.424*rise+.72):
            for x in (-.46,.46):
                for y in (-.25,.36):
                    points.append((round(192+128*(x+.72*z)),round(192+128*(y+.32*z))))
        draw.polygon(hull(points),fill=(0,0,0,133))
    shadow=shadow.filter(ImageFilter.GaussianBlur(1.7))
    for im in (src,shadow):
        assert im.size==(384,384) and all(4<n<380 for n in im.getbbox()),name
    img=src.resize((192,192),Image.Resampling.LANCZOS)
    rgb=img.convert('RGB').filter(ImageFilter.UnsharpMask(.9,99,3));rgb.putalpha(img.getchannel('A'))
    rgb.save(dest/(name+'.png'))
    shadow.resize((192,192),Image.Resampling.LANCZOS).save(dest/(name+'-shadow.png'))


sprite('bay')
for i in range(13): sprite(f'lift-{i}')
for d in range(8):
    for i in range(16): sprite(f'walk-{d}-{i}')

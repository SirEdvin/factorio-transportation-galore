"""Pack orthographic Blender views and two directional induction sweeps."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw, ImageFilter

out = Path(__file__).resolve().parents[2] / 'transportation-galore/magnetic-freight-rails/art'
out.mkdir(parents=True, exist_ok=True)


def sheet(name, frames):
    size = frames[0].width
    strip = Image.new('RGBA', (size*len(frames),size))
    for i, frame in enumerate(frames):
        strip.paste(frame,(size*i,0))
    strip.save(out / (name+'.png'))


def frame(name, i):
    p = Image.open(Path(sys.argv[1]) / f'{name}-{i}.png').convert('RGBA')
    size = 320 if name=='station' else 128
    assert p.size == (size*2,size*2)
    # Reject low-alpha catcher noise beyond the cast shadow.
    p.putalpha(p.getchannel('A').point(lambda a: 0 if a<28 else .71*a if a<232 else a))
    x,y,r,b = p.getbbox()
    assert min(x,y,p.width-r,p.height-b)>0,(name,i,p.getbbox())
    return p.resize((size,size),Image.Resampling.LANCZOS)


for name in 'station shell shoes coil rail diagonal left right arc-left arc-right join-left join-right crossing branch merge'.split():
    poses = [frame(name,i) for i in range(1 if name in ('shell','shoes') else 4)]
    sheet(name, poses)
    if name!='shoes':
        p = poses[0]
        icon = p.crop(p.getchannel('A').point(lambda a: 255*(a>210)).getbbox())
        icon.thumbnail((64,64),Image.Resampling.LANCZOS)
        padded = Image.new('RGBA',(64,64))
        padded.paste(icon,((64-icon.width)//2,(64-icon.height)//2))
        padded.save(out/(name+'-icon.png'))

for name, color in [('boost','#69edff'),('regen','#ff9d38')]:
    frames = []
    for i in range(8):
        p = Image.new('RGBA',(128,128))
        d = ImageDraw.Draw(p)
        for x in (42,86):
            if name=='boost':
                y = 84-i*7
                d.rounded_rectangle((x-8,y-4,x+8,y+4),radius=3,fill=color)
                d.line((x-6,y-1,x+6,y-1),fill='#e8ffff',width=3)
            else:
                y = 40+i*6
                for dy in (-6,5):
                    d.ellipse((x-8,y+dy-5,x+8,y+dy+5),fill='#ff781b',outline=color,width=2)
                    d.line((x-5,y+dy,x+5,y+dy),fill='#fff2c2',width=4)
        frames.append(Image.alpha_composite(p.filter(ImageFilter.GaussianBlur(5)),p))
    sheet(name,frames)

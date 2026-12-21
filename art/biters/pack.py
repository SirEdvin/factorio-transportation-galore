"""Pack the rendered Sprite and Animation sheets with contact shadows."""
from pathlib import Path
import sys
from PIL import Image, ImageFilter

src = Path(sys.argv[1])
art = Path('transportation-galore/domesticated-cargo-biters/art')
art.mkdir(exist_ok=True,parents=True)
for name in ('walk','haul','tired','spent','saddle','broken','wreck','feed','vent','trough','loader','unloader','nest'):
    count = 1 if name in ('saddle','broken','wreck','feed','vent') else 8
    for i in range(count):
        im = Image.open(src/f'{name}-{i}.png').convert('RGBA')
        w = im.width
        x,y,a,b = im.getbbox()
        assert min(x,y,w-a,w-b)>0, (name,i,im.getbbox())
        shadow = Image.new('RGBA',im.size)
        shadow.putalpha(im.getchannel('A').filter(ImageFilter.GaussianBlur(2)).point(lambda v:v*.65))
        frame = Image.new('RGBA',im.size)
        frame.alpha_composite(shadow,(6,4))
        frame.alpha_composite(im)
        if not i:
            sheet = Image.new('RGBA',(w*count,w))
            if name not in ('haul','tired','spent'):
                icon = im.crop((x,y,a,b))
                icon.thumbnail((64,64), Image.Resampling.LANCZOS)
                canvas = Image.new('RGBA',(64,64))
                canvas.alpha_composite(icon,((64-icon.width)//2,(64-icon.height)//2))
                canvas.save(art/f'{name}-icon.png')
        sheet.alpha_composite(frame,(w*i,0))
    if name not in ('saddle','broken','feed'):
        sheet.save(art/f'{name}.png')

"""Pack the rendered Sprite and Animation sheets with contact shadows."""
from pathlib import Path
import sys
from PIL import Image, ImageFilter

src = Path(sys.argv[1])
art = Path('transportation-galore/domesticated-cargo-biters/art')
art.mkdir(exist_ok=True,parents=True)
roller=Image.open(src/'roller.png').convert('RGBA')
for name in ('cinch','walk','haul','tired','spent','saddle','broken','wreck','feed','vent','trough','loader','unloader','nest','pull'):
    count = 1 if name in ('saddle','broken','wreck','feed','vent','unloader') else 8 if name in ('walk','haul','tired','spent') else 16 if name=='cinch' else 28 if name=='pull' else 17
    for i in range(count):
        im = Image.open(src/f'{name}-{i}.png').convert('RGBA')
        w = im.width
        if name=='pull':
            im.paste((0,0,0,0),(0,0,w,w//4))
            im.alpha_composite(roller)
        x,y,a,b = im.getbbox()
        assert min(x,y,w-a,w-b)>0, (name,i,im.getbbox())
        shadow = Image.new('RGBA',im.size)
        shadow.putalpha(im.getchannel('A').filter(ImageFilter.GaussianBlur(2)).point(lambda v:v*.65))
        frame = Image.new('RGBA',im.size)
        frame.alpha_composite(shadow,(2,3) if count in (8,16) else (6,4))
        frame.alpha_composite(im)
        if not i:
            columns=8 if name=='cinch' else 7 if name=='pull' else count
            sheet = Image.new('RGBA',(w*columns,w*(count//columns)))
        if i==(8 if name in ('nest','trough') else 0) and name not in ('haul','tired','spent','cinch','pull'):
            if name in ('nest','trough'):
                im=im.crop((0,w//2-27,w,w))  # omit the rear circuit terminals
            icon=im.crop(im.getbbox())
            icon.thumbnail((64,64), Image.Resampling.LANCZOS)
            canvas = Image.new('RGBA',(64,64))
            canvas.alpha_composite(icon,((64-icon.width)//2,(64-icon.height)//2))
            canvas.save(art/f'{name}-icon.png')
        sheet.alpha_composite(frame,(w*(i%columns),w*(i//columns)))
    if name not in ('saddle','broken','feed'):
        sheet.save(art/f'{name}.png')

"""Pack orthographic HR frames and compose the two item icons."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw

src = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/railway-postal-service/art'
out.mkdir(parents=True, exist_ok=True)


def frame(name):
    im = Image.open(src / (name+'.png')).convert('RGBA')
    left, top, right, bottom = im.getbbox()
    assert left and top and right < im.width and bottom < im.height, name
    return im


for name in ['base', 'bag', 'rack', 'tower']:
    frame(name).save(out / (name+'.png'))
for d in 'nesw':
    sheet = Image.new('RGBA', (7*320, 320))
    for i in range(7):
        sheet.paste(frame(d+str(i)), (i*320, 0))
    sheet.save(out / (d+'.png'))

icon = frame('base')
icon.alpha_composite(frame('e0'), (54, -123))
icon.alpha_composite(frame('bag'), (106, -10))
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'station.png')
icon = frame('rack')
for i in [-1,0,1]:
    icon.alpha_composite(frame('bag'), (96, 93+i*66))
icon = icon.rotate(-53, expand=True, resample=Image.Resampling.BICUBIC)
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'wagon.png')
mark = Image.new('RGBA', (128,128))
draw = ImageDraw.Draw(mark)
draw.rounded_rectangle((4,4,123,123), radius=18, fill='#51e3f336', outline='#5bfffaef', width=5)
draw.ellipse((48,48,80,80), outline='#ffcd4eee', width=6)
mark.save(out/'target.png')

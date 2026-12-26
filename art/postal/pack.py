"""Pack orthographic HR frames and compose the two item icons."""
from pathlib import Path
import sys
import json
from PIL import Image, ImageDraw, ImageFilter

src = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/railway-postal-service/art'
out.mkdir(parents=True, exist_ok=True)


def frame(name):
    im = Image.open(src / (name+'.png')).convert('RGBA')
    left, top, right, bottom = im.getbbox()
    assert left and top and right < im.width and bottom < im.height, name
    if name == 'bag':
        # Keep a loaded pair inside the gap between adjacent running lines.
        small = im.resize((100,100), Image.Resampling.LANCZOS)
        im = Image.new('RGBA', im.size)
        im.alpha_composite(small, (14,14))
        mask = im.getchannel('A').filter(ImageFilter.GaussianBlur(3))
        contact = Image.new('RGBA', im.size)
        contact.paste((19,10,5,170), (3,6,131,134), mask)
        im = Image.alpha_composite(contact, im)
    return im


def shadow(name):
    mask = Image.new('L', (384,384))
    draw = ImageDraw.Draw(mask)
    for polygon in json.loads((src / (name+'.json')).read_text()):
        draw.polygon([(192+64*x,192+64*y) for x,y in polygon], fill=103)
    assert all(3 < v < 381 for v in mask.getbbox()), name
    image = Image.new('RGBA', (192,192))
    image.putalpha(mask.filter(ImageFilter.GaussianBlur(1.3)).resize(image.size))
    return image


for name in ['send','receive']:
    frame(name).save(out / (name+'.png'))
if 'roles' in sys.argv[2:]: sys.exit(0)

for name in ['base', 'bag', 'tower']:
    frame(name).save(out / (name+'.png'))
for name in ['base', 'tower']:
    shadow(name).save(out / (name+'-shadow.png'))
for d in 'nesw':
    for draw, size, suffix in [(frame,384,''),(shadow,192,'-shadow')]:
        sheet = Image.new('RGBA', (9*size, size))
        for i in range(9):
            sheet.paste(draw(d+str(i)), (i*size, 0))
        sheet.save(out / (d+suffix+'.png'))

icon = Image.new('RGBA', (448,448))
icon.alpha_composite(frame('base'), (72,176))
icon.alpha_composite(frame('e8'), (56,48))
icon.alpha_composite(frame('bag'), (238,183))
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'station.png')
# Positive local x faces the right side of north-facing stock.
rail = frame('rack')
rail.transpose(Image.Transpose.ROTATE_90).save(out/'rack.png')
frame('bag').transpose(Image.Transpose.ROTATE_90).save(out/'stowed.png')
icon = rail.copy()
icon.alpha_composite(frame('bag'), (143,139))
icon = icon.rotate(24, expand=True, resample=Image.Resampling.BICUBIC)
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'wagon.png')
mark = Image.new('RGBA', (128,128))
draw = ImageDraw.Draw(mark)
draw.rounded_rectangle((4,4,123,123), radius=18, fill='#51e3f336', outline='#5bfffaef', width=5)
draw.ellipse((48,48,80,80), outline='#ffcd4eee', width=6)
mark.save(out/'target.png')

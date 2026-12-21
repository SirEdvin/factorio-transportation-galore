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
    if name == 'stowed':
        # Leave daylight between adjacent sacks. Seat each within its one-tile pan.
        small = im.resize((108,108), Image.Resampling.LANCZOS)
        im = Image.new('RGBA', im.size)
        im.paste(small, (10,10))
        assert im.getchannel('A').point(lambda a: 255 if a>12 else 0).getbbox()[0] >= 32
    if name in ('bag', 'stowed'):
        contact = Image.new('RGBA', im.size)
        ImageDraw.Draw(contact).ellipse((30,72,105,107), fill=(12,7,3,155))
        im = Image.alpha_composite(contact.filter(ImageFilter.GaussianBlur(4)), im)
    return im


def shadow(name):
    mask = Image.new('L', (384,384))
    draw = ImageDraw.Draw(mask)
    # Allow for the pressure hoses behind the east-facing cylinders. Subtract
    # the same 28 HR pixels from the placement offset in display.pose.
    center = 192 if name in ('base','tower') else 220
    for polygon in json.loads((src / (name+'.json')).read_text()):
        draw.polygon([(center+64*x,192+64*y) for x,y in polygon], fill=103)
    assert all(3 < v < 381 for v in mask.getbbox()), name
    image = Image.new('RGBA', (192,192))
    image.putalpha(mask.filter(ImageFilter.GaussianBlur(1.3)).resize(image.size))
    return image


for name in ['base', 'bag', 'stowed', 'rack', 'tower']:
    frame(name).save(out / (name+'.png'))
for name in ['base', 'tower']:
    shadow(name).save(out / (name+'-shadow.png'))
for d in 'nesw':
    for draw, size, suffix in [(frame,384,''),(shadow,192,'-shadow')]:
        sheet = Image.new('RGBA', (9*size, 4*size))
        for i in range(34):
            sheet.paste(draw(d+str(i)), (i%9*size, i//9*size))
        sheet.save(out / (d+suffix+'.png'))

icon = Image.new('RGBA', (448,448))
icon.alpha_composite(frame('base'), (72,176))
icon.alpha_composite(frame('e8'), (94,48))
icon.alpha_composite(frame('bag'), (243,148))
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'station.png')
icon = frame('rack')
for i in [-1,1,3]:
    icon.alpha_composite(frame('stowed'), (96, 96+i*32))
icon = icon.rotate(-53, expand=True, resample=Image.Resampling.BICUBIC)
icon.crop(icon.getbbox()).resize((64,64), Image.Resampling.LANCZOS).save(out/'wagon.png')
mark = Image.new('RGBA', (128,128))
draw = ImageDraw.Draw(mark)
draw.rounded_rectangle((4,4,123,123), radius=18, fill='#51e3f336', outline='#5bfffaef', width=5)
draw.ellipse((48,48,80,80), outline='#ffcd4eee', width=6)
mark.save(out/'target.png')

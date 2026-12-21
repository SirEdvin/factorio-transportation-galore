"""Pack one quarter revolution of the fourfold rotor pair."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

root = Path(sys.argv[1])
out = Path(__file__).resolve().parents[2] / 'transportation-galore/quantum-exchange/art'
out.mkdir(parents=True, exist_ok=True)


def load(name):
    return Image.open(root / (name+'.png')).convert('RGBA')


bed = load('bed')
base = Image.new('RGBA', bed.size)
ImageDraw.Draw(base).rounded_rectangle((55,47,247,218), 23, fill=(0,0,0,82))
base.alpha_composite(bed)
base.save(out / 'chamber.png')
strip = Image.new('RGBA', (256*8,256*3))
a, b = load('outer'), load('inner')
for i in range(24):
    angle = 90*i/24
    frame = a.rotate(angle, Image.Resampling.BICUBIC)
    frame.alpha_composite(b.rotate(-angle, Image.Resampling.BICUBIC))
    strip.paste(frame, (256*(i%8),256*(i//8)))
    if i == 0:
        base.alpha_composite(frame,(0,-33))
strip.save(out / 'rings.png')
base.crop((28,8,228,208)).resize((64,64), Image.Resampling.LANCZOS).save(out / 'chamber-icon.png')
load('weight').resize((64,64), Image.Resampling.LANCZOS).save(out / 'weight.png')

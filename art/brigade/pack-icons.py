"""python3 art/brigade/pack-icons.py DESTINATION OUT/*-icon.png"""
from pathlib import Path
import sys
from PIL import Image, ImageFilter

for path in map(Path, sys.argv[2:]):
    image = Image.open(path).convert('RGBA')
    left, top, right, bottom = image.getbbox()
    assert min(left, top, image.width-right, image.height-bottom) > 3, path
    image = image.crop((left, top, right, bottom))
    image.thumbnail((58,58), Image.Resampling.LANCZOS)
    rgb = image.convert('RGB').filter(ImageFilter.UnsharpMask(.85,120,3))
    rgb.putalpha(image.getchannel('A'))
    icon = Image.new('RGBA', (64,64))
    icon.alpha_composite(rgb, ((64-image.width)//2,(64-image.height)//2))
    assert all(0 < edge < 64 for edge in icon.getbbox()), path
    icon.save(Path(sys.argv[1])/path.name)

"""python3 art/pack-research.py DESTINATION OUT/*.png"""
from pathlib import Path
import sys
from PIL import Image, ImageFilter

art = Path(sys.argv[1])
for source in map(Path, sys.argv[2:]):
    image = Image.open(source).convert('RGBA')
    left, top, right, bottom = image.getbbox()
    assert min(left, top, image.width-right, image.height-bottom) > 3, source
    image = image.crop((left, top, right, bottom))
    image.thumbnail((237,237), Image.Resampling.LANCZOS)
    rgb = image.convert('RGB').filter(ImageFilter.UnsharpMask(1.35,109,3))
    rgb.putalpha(image.getchannel('A'))
    icon = Image.new('RGBA', (256,256))
    x, y = (256-image.width)//2-2, (256-image.height)//2-3
    shade = Image.new('L', icon.size)
    shade.paste(image.getchannel('A'), (x+5,y+7))
    icon.putalpha(shade.filter(ImageFilter.GaussianBlur(2.1)).point(lambda n: n*.58))
    icon.alpha_composite(rgb, (x,y))
    assert all(0 < edge < 256 for edge in icon.getbbox()), source
    icon.save(art/source.name)

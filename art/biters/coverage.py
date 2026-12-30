"""Placement square: the prototype scales this texture to the live reach."""
from pathlib import Path
from PIL import Image, ImageDraw

out = Path('transportation-galore/domesticated-cargo-biters/art/coverage.png')
area = Image.new('RGBA', (1040, 1040), (89, 205, 143, 35))
draw = ImageDraw.Draw(area)
draw.rectangle((0, 0, 1039, 1039), outline=(22, 38, 29, 195), width=3)
draw.rectangle((1, 1, 1038, 1038), outline=(175, 247, 177, 235), width=1)
area.save(out)

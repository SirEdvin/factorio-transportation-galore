"""Downsample without recentering either layer."""
import sys
from pathlib import Path
from PIL import Image, ImageFilter
frames,output=map(Path,sys.argv[1:])
for name in ('egg-icon.png','egg-crack.png'):
    image=Image.open(frames/name).convert('RGBA')
    assert image.size==(640,640)
    image=image.resize((64,64),Image.Resampling.LANCZOS)
    rgb=image.convert('RGB').filter(ImageFilter.UnsharpMask(.9,110,3))
    rgb.putalpha(image.getchannel('A'))
    assert all(0<x<64 for x in rgb.getbbox())
    rgb.save(output/name)

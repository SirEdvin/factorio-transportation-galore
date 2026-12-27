from PIL import Image,ImageDraw,ImageFilter
from pathlib import Path
import sys
raw=Path(sys.argv[1])
out=Path('transportation-galore/mechanical-bucket-brigade/art')
sheet=Image.new('RGBA',(1536,384))
for i,d in enumerate('nesw'):
    im=Image.open(raw/('crane-'+d+'.png')).convert('RGBA')
    sh=Image.new('RGBA',im.size)
    sh.putalpha(im.getchannel('A').filter(ImageFilter.GaussianBlur(2)).point(lambda v:v*.41))
    x,y,u,v=sh.getbbox();print(d,x,y,u,v)
    assert x>0 and y>0 and u+24<384 and v+11<384
    sheet.alpha_composite(sh,(384*i+24,11));sheet.alpha_composite(im,(384*i,0))
sheet.save(out/'crane.png')
ring=Image.new('RGBA',(1600,1600));draw=ImageDraw.Draw(ring)
for r,col in ((384,'#ffecbacc'),(768,'#89cdffcc')):
    for i in range(0,360,6):draw.arc((800-r,800-r,800+r,800+r),i,i+(4 if r==384 else 5.5),col,5)
ring.save(out/'crane-reach.png')

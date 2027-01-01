"""Rebuild the anchored growth layers from the packed tissue and Runner.blend.

From the repo root, after pack.py (Blender 4, NumPy and Pillow):
  blender -b art/organism/Runner.blend -t 2 -P art/organism/runner.py -- "$OUT"
  python3 art/organism/germinate.py "$OUT/Runner.png" transportation-galore/factory-organism
"""
import heapq
import math
from pathlib import Path
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter


def runner(path, output):
    im = Image.open(path).convert('RGBA').resize((512, 128), Image.Resampling.LANCZOS)
    alpha = im.getchannel('A')
    im = ImageEnhance.Contrast(im).enhance(1.09).filter(ImageFilter.UnsharpMask(1.3, 96, 3))
    im.putalpha(alpha)
    shadow = Image.new('RGBA', im.size)
    shadow.putalpha(alpha.filter(ImageFilter.GaussianBlur(2)).point(lambda n: n * .65))
    base = Image.new('RGBA', im.size)
    base.alpha_composite(shadow, (3, 4))
    base.alpha_composite(im)
    base.save(output / 'vein.png')
    ring = Image.new('RGBA', (2048, 2048))
    pen = ImageDraw.Draw(ring)
    pen.ellipse((1, 1, 2046, 2046), fill=(237, 165, 105, 24), outline=(49, 22, 18, 195), width=15)
    pen.ellipse((4, 4, 2043, 2043), outline=(255, 214, 155, 255), width=9)
    ring.resize((1024, 1024), Image.Resampling.LANCZOS).save(output / 'reach.png')


names='Fan Fenestrated Braid Gills Gall Corm Mycelium Lace Carapace Runner'.split()
steps=192
stride=12

def arrival(im):
    alpha=im.getchannel('A');w,h=im.size
    # The opaque bundle's interior is a better route than jumping across
    # a fork, running down a tendril's cast shadow or cutting a corner.
    a=np.asarray(alpha,dtype=float)/255
    d=np.zeros_like(a);mask=alpha.point(lambda x:255 if x>166 else 0)
    for i in range(10):
        d+=np.asarray(mask,dtype=float)/255
        mask=mask.filter(ImageFilter.MinFilter(3))
    edge=1+3.4*np.exp(-d/2.6)+7*(1-a)**2
    cost=edge.ravel().tolist();total=w*h
    dist=[math.inf]*total
    # Offshoots can have a sub-pixel gap: allow crossing a few empty
    # pixels at a penalty, not a cheap straight shortcut through air.
    assert min(alpha.getbbox()[0], alpha.getbbox()[1], w-alpha.getbbox()[2], h-alpha.getbbox()[3]) > 5
    valid=(np.asarray(alpha.filter(ImageFilter.MaxFilter(9)))>0).ravel().tolist()
    y,x=np.unravel_index(np.argmin(np.where(a>.8, np.hypot(*np.ogrid[-h//2:h//2,-(w//2-192):w//2+192]),np.inf)),a.shape)
    seed=int(y*w+x);q=[(0.,seed)];dist[seed]=0.
    adj=[(1,1.),(-1,1.),(w,1.),(-w,1.),(w+1,1.414),(w-1,1.414),(-w+1,1.414),(-w-1,1.414)]
    while q:
        t,i=heapq.heappop(q)
        if t>dist[i]:continue
        for off,scale in adj:
            j=i+off
            if not valid[j]:continue
            v=t+scale*(cost[i]+cost[j])*.5
            if v<dist[j]:
                dist[j]=v;heapq.heappush(q,(v,j))
    f=np.array(dist).reshape(h,w)
    # Spread neighbouring fibres after a small leading thread. Delay the
    # edges of a thick cord enough for its core to take root first.
    y,x=np.indices((h,w));start=w//2-192
    core=np.minimum.accumulate(np.minimum(f,np.inf)[:,::-1].min(axis=0))[::-1]
    core=np.minimum(core, np.nanmax(core[np.isfinite(core)]))
    g=np.maximum(0,f-core[None,:])
    t=f+np.minimum(g,43)*.74+18*np.exp(-d/3.5)
    t=np.maximum(t, np.maximum(0,x-start)*.96)
    visible=(a>.45)&np.isfinite(t)
    end=np.percentile(t[visible],99.85)
    # The clasp has to form by contact. Keep a little time at the end
    # for the last thin roots and soft shadow, not a long invisible tail.
    t=np.where(np.isfinite(t),t,np.maximum(0,x-start)*end/384)
    p=t/end
    p=np.where(p<.87,p,.87+.13*(1-np.exp(-(p-.87)/.087)))
    m=np.minimum(steps-1,np.floor(steps*np.maximum(p,0))).astype(int)
    m[a==0]=-1
    assert not np.any(~np.isfinite(f) & (a>.6))
    return m

def generate(name):
    im=Image.open(root/('vein.png' if name=='Runner' else name+'.png')).convert('RGBA')
    if name!='Runner':im=im.crop((0,0,640,384))
    w,h=im.size
    print(name,end=' ');m=arrival(im);src=np.array(im);layer=[]
    pile=Image.new('RGBA',im.size)
    for j in range(0,steps,stride):
        y,x=np.where((m>=j)&(m<j+stride))
        if len(y):
            x0=max(0,int(x.min())//4*4-4);y0=max(0,int(y.min())//4*4-4)
            x1=min(w,(int(x.max())//4+2)*4);y1=min(h,(int(y.max())//4+2)*4)
        else:x0=y0=0;x1=y1=4
        layer.append((x0,y0,x1-x0,y1-y0))
    # One row per fixed patch. Every stage in that row has the same anchor.
    width=max(z[2] for z in layer);cols=min(stride,4096//width)
    assert cols==stride,width
    sheet=Image.new('RGBA',(width*stride,sum(z[3] for z in layer)))
    spec=[];row=0
    for k,(x,y,dx,dy) in enumerate(layer):
        zone=m[y:y+dy,x:x+dx];pixels=src[y:y+dy,x:x+dx]
        spec.append((row,dx,dy,x+dx//2-w//2,y+dy//2-h//2))
        for f in range(stride):
            part=Image.fromarray(np.where(((zone>=k*stride)&(zone<=k*stride+f))[:,:,None],pixels,0))
            sheet.paste(part,(dx*f,row))
            if f==stride-1:
                pile.alpha_composite(part,(x,y))
        row+=dy
    assert pile.tobytes()==im.tobytes(),name
    print(sheet.size,flush=True)
    sheet.save(root/('sprout-'+name+'.png'),compress_level=3)
    return name+'={'+','.join('{'+','.join(map(str,z))+'}' for z in spec)+'}'
if __name__=='__main__':
    source, method = map(Path, sys.argv[1:])
    root = method / 'art'
    runner(source, root)
    spec=[generate(n) for n in names]
    (method/'layers.lua').write_text('return {\n  '+',\n  '.join(spec)+'\n}\n')

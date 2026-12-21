"""blender -b -t 3 --python-exit-code 1 -P art/postal/model.py -- OUT"""
import sys
from pathlib import Path

# Same camera, weathering and geometry primitives as the brigade.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import (b, box, drum, pipe, start, render, worn, m, iron, black,
                   steel, copper, yellow, red, green)

blue = worn('Postal blue', (.035, .27, .38))
canvas = worn('Waxed canvas', (.99, .66, .26))
chalk = worn('Porcelain', (.96, .91, .73))

start('Sorting bin')
for z, w, mat in ((.1, 1.88, black), (.25, 1.8, iron), (.46, 1.62, blue), (.69, 1.7, steel)):
    box((0, 0, z), (w, w, .22), mat)
for i in (-1, 1):
    box((.7*i, 0, .8), (.23, 1.44, .22), yellow)
    drum(.7*i, .58, .91, .15, .12, red if i < 0 else green)
    for y in (-.58, -.35, .35):
        drum(.7*i, y, .9, .06, .06, steel, sides=6)
box((0, -.54, .83), (1.14, .44, .16), black)
for i in range(-2, 3):
    box((i*.19, -.54, .94), (.075, .35, .075), copper)
drum(0, .1, .77, .44, .53, blue, sides=12)
drum(0, .1, 1.21, .08, .58, yellow, sides=12)
drum(0, .1, 1.29, .12, .38, iron)
render('base', 4)

start('Trestle')
for i in (-1, 1):
    for j in (-1, 1):
        pipe((i*.69, j*.43, .85), (i*.4, j*.28, 5), .12, iron, 8)
    for k in range(3):
        z = 1.2 + k*1.25
        pipe((i*(.64-k*.08), -.4, z), (-i*(.56-k*.08), -.4, z+1.25), .065, yellow)
        box((0, 0, z), (1.5-k*.12, .83, .11), blue)
box((0, 0, 5.12), (1.2, .92, .35), steel)
drum(0, 0, 5.31, .29, .45, blue)
render('tower', 6, (0, -2))

start('Four saddle rack')
for side in [-1, 1]:
    box((side*.43, 0, .08), (.16, 4.2, .16), blue)
    for i in range(-2, 3):
        drum(side*.43, i, .16, .08, .07, steel, sides=6)
for i in range(-2, 2):
    box((0, i+.5, .08), (.69, .89, .14), black)
    box((0, i, .19), (.96, .12, .16), yellow)
box((0, 2, .19), (.96, .12, .16), yellow)
render('rack', 5)

start('Lead-sealed mail sack')
for z, h, r, top, mat in ((0, .14, .24, .38, copper), (.14, .45, .38, .32, canvas),
                           (.59, .15, .32, .11, canvas), (.74, .08, .14, .14, black),
                           (.82, .1, .1, .22, canvas)):
    drum(0, 0, z, h, r, mat, sides=10, top=top)
for i in (-1, 1):
    pipe((i*.18, -.32, .12), (i*.12, -.24, .58), .034, copper)
box((0, -.22, .62), (.33, .24, .12), chalk, .16)
box((0, -.26, .71), (.13, .12, .11), red)
render('bag', 2, (0, -.32))

for index, d in enumerate('nesw'):
    a = m.pi/2 - index*m.pi/2
    c, s = round(m.cos(a)), round(m.sin(a))
    def p(x, y, z):
        return (x*c-y*s, x*s+y*c, z)
    for step in range(7):
        start('Recoil fork ' + d)
        reach = .65 + step*.36
        elbow = p(reach*.52, 0, 3.18-step*.126)
        for side in (-1, 1):
            dy = side*.16
            pivot = p(0, dy, 1.44)
            pipe(pivot, elbow, .14, blue, 8)
            pipe(p(-.29, dy, 1.31), p(reach*.27, dy, 2.17-step*.055), .09, copper)
            pipe(elbow, p(reach, dy, 2.55), .1, yellow, 8)
            pipe(p(reach, dy, 2.55), p(reach, dy*2, 1.94), .057, steel)
            pipe(p(reach, dy*2, 1.94), p(reach+.18, dy*2, 2.04), .07, yellow)
        for k in (.62, .77, .92):
            pipe(p(k*reach, -.24, 2.55+(1-k)*2*(elbow[2]-2.55)),
                 p(k*reach, .24, 2.55+(1-k)*2*(elbow[2]-2.55)), .059, black, 8)
        for x,z in [(0,1.44), (reach*.52,elbow[2]), (reach,2.55)]:
            pipe(p(x,-.3,z), p(x,.3,z), .17, yellow)
            pipe(p(x,-.34,z), p(x,.34,z), .105, steel, 6)
        render(d+str(step), 5, (1.35*c, -1.35*s-1.42))

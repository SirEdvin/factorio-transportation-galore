"""Blender 4. Northbound channels, windings and transfer turntable."""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import start, box, drum, pipe, worn, render, m, iron, black, steel, yellow, copper, red, green

ceramic = worn('Ceramic', (.7, .85, .75))
enamel = worn('Deep blue', (.04, .35, .57))
start('shell')
box((0, 0, .1), (.68, .94, .18), black)
for i in range(-2, 3):
    box((i*.122, 0, .21), (.117, .87, .21), steel)
for sign in (-1, 1):
    box((0, sign*.31, .26), (.735, .106, .22), yellow)
    box((sign*.327, 0, .22), (.081, .65, .21), enamel)
    for side in (-1, 1):
        drum(side*.282, sign*.31, .365, .04, .044, iron, sides=6)
render('shell', 2)

start('station')
for x in (-1, 1):
    box((x, .36, .12), (.91, 2.26, .24), iron)
    for side in (-1, 1):
        box((x+side*.315, .76, .27), (.103, 1.48, .09), steel)
    for y in (-1, -.56):
        drum(x, y, .06, .52, .31, enamel)
        drum(x, y, .58, .08, .27, steel)
        drum(x, y, .66, .13, .11, copper)
    pipe((x, -1, .77), (x, -.56, .77), .06, black)
for z, height, radius, mat in ((.05,.34,1.31,iron), (.39,.09,1.22,steel), (.48,.1,1.09,black),
                                (.58,.06,.96,enamel), (.64,.06,.72,iron)):
    drum(0, 0, z, height, radius, mat, sides=48)
for i in range(16):
    a = i*m.pi/8
    box((1.14*m.cos(a), 1.14*m.sin(a), .51), (.14,.105,.08), yellow if i%2 else iron, a)
for y in (-.48, .48):
    box((0,y,.76), (1.66,.25,.21), yellow)
    for x in (-.56, .56):
        drum(x,y,.87,.036,.083,steel,sides=6)
for x, mat in ((-.2,red),(.2,green)):
    drum(x,-1.2,.1,.76,.117,ceramic)
    drum(x,-1.2,.86,.12,.108,mat)
render('station', 4)

# Pairs of half-rails, ordered from entry to exit. Diagonal sockets meet at corners.
N, E, S, W, NE, NW, SW, SE = (0,1),(1,0),(0,-1),(-1,0),(1,1),(-1,1),(-1,-1),(1,-1)
for name, ends in {'rail':[S,N], 'diagonal':[SW,NE], 'left':[S,W], 'right':[S,E],
                   'arc-left':[S,NW], 'arc-right':[S,NE], 'join-left':[SW,N], 'join-right':[SE,N],
                   'crossing':[S,N,W,E], 'branch':[S,N,E], 'merge':[S,N,W], 'coil':[S,N]}.items():
    start(name)
    box((0,0,.026), (.89,.89,.071), black)
    for x, y in ends:
        a = m.atan2(-x,y)
        l = m.hypot(x,y)*.5
        for k in (-1,1):
            side = k*.262
            for z,w,h,mat in ((.08,.17,.1,iron),(.14,.074,.035,steel)):
                box((x*.25+side*m.cos(a), y*.25+side*m.sin(a),z), (w,l+.01,h), mat, a)
        box((x*.26,y*.26,.08), (.3,.05,.06), copper, a)
    if name == 'coil':
        for k in (-1,1):
            box((k*.348,0,.14),(.243,.98,.275),enamel)
            for i in range(-3,4):
                box((k*.348,i*.106,.25),(.255,.076,.184),copper)
            for y in (-.418,.418):
                drum(k*.348,y,.27,.078,.073,ceramic)
    elif len(ends)>2 or ends[1] != N or ends[0] != S:
        drum(0,0,.125,.043,.249,iron)
        drum(0,0,.168,.038,.153,yellow if len(ends)==3 else steel,sides=6)
    render(name, 2)

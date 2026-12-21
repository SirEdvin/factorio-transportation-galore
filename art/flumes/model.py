"""Blender 4: reuse the brigade camera, bevels and weathered metal palette."""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import start, box, drum, pipe, worn, render, m, iron, black, steel, yellow, copper, red, green

wood = worn('Oak', (.85, .39, .09))
teal = worn('Verdigris', (.05, .6, .54))
start('crate')
for i in range(-2, 3):
    box((i*.114, 0, .09), (.11, .58, .14), wood)
for i in (-1, 1):
    box((i*.264, 0, .18), (.063, .6, .16), wood)
    box((0, i*.265, .18), (.47, .067, .16), wood)
    box((i*.165, 0, .16), (.065, .62, .23), iron)
    for k in (-1, 1):
        drum(i*.165, k*.23, .273, .021, .021, steel)
render('crate', 2)

start('bed')
box((0, 0, -.024), (1, 1, .075), black)
for i in range(-3, 4):
    box((0, i*.14, .019), (.92, .13, .033), iron)
render('bed', 2)
start('rim')
box((-.429, 0, .092), (.136, 1, .18), iron)
box((-.429, 0, .185), (.091, 1, .042), steel)
for y in (-.39, .28):
    box((-.429, y, .122), (.153, .125, .2), copper)
    drum(-.429, y, .22, .028, .038, steel, sides=6)
render('rim', 2)

for role in ('pump', 'loader', 'collector', 'sluice', 'entrance', 'exit'):
    for frame in range(1 if role in ('entrance', 'exit') else 8):
        start(role)
        t = frame*m.pi/4
        if role == 'pump':
            pipe((-.5, 0, .21), (0, 0, .21), .164, copper)
            pipe((-.48, 0, .21), (-.405, 0, .21), .208, steel)
            for z, h, r, mat in ((.04,.23,.39,iron), (.27,.085,.38,teal), (.36,.06,.33,black)):
                drum(0, 0, z, h, r, mat)
            for i in range(5):
                a = t/5 + i*m.tau/5
                box((.17*m.cos(a), .17*m.sin(a), .44), (.26,.085,.09), yellow, a+.42)
            drum(0, 0, .46, .06, .089, steel, sides=6)
        elif role == 'sluice':
            for y, mat in ((.23,red), (-.23,green)):
                drum(-.36, y, .08, .3, .089, iron)
                drum(-.36, y, .38, .08, .076, mat)
            drum(.32,.33,.06,.23,.119,copper)
            a = m.pi/2*(frame/7)
            box((.32-.33*m.cos(a), .33-.33*m.sin(a), .28), (.7,.103,.18), yellow, a)
            drum(.32,.33,.29,.12,.068,steel,sides=6)
        elif role in ('entrance', 'exit'):
            y = .26 if role == 'entrance' else -.26
            box((0,y,.19), (.99,.47,.35), iron)
            for x in range(-3,4):
                box((x*.138,y,.37), (.088,.46,.05), steel if x%2 else yellow)
            pipe((-.48,0,.33),(.48,0,.33),.054,copper)
        else:
            mat = yellow if role == 'loader' else teal
            h = .32+.17*m.cos(t)
            for sign in (-1,1):
                x = sign*.39
                box((x,0,.19),(.204,.88,.34),mat)
                for y in (-.3,.3):
                    drum(x,y,.35,.085,.074,steel,sides=6)
                grip = sign*(.17+.045*m.cos(t))
                pipe((x,-.185,.31),(x,.08,h+.17),.085,iron)
                pipe((x,.08,h+.17),(grip,-.19,h+.17),.069,steel)
                box((grip,-.19,h+.09),(.115,.24,.23),mat)
        render(f'{role}-{frame}', 2)

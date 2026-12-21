"""Twin coaxial bearings, insulated field coils and slotted ballast."""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import start, box, drum, pipe, worn, render, m, iron, black, steel, yellow, copper, red, green

jade = worn('Oxidised enamel', (.035, .42, .39))
china = worn('Glazed ceramic', (.91, .88, .75))
start('weight')
for i in range(4):
    box((0, 0, -.26 + .18*i), (1.42, .97, .175), iron if i != 3 else steel)
for x in (-.48, .48):
    box((x, 0, 0), (.17, 1, .78), yellow)
    drum(x, 0, .39, .07, .08, black, sides=6)
box((0, 0, .39), (.53, .25, .04), black)
render('weight', 2)

start('bed')
box((0, 0, .09), (2.79, 2.81, .25), black)
for x in (-1, 1):
    for y in (-1, 1):
        box((x, y, .26), (.92, .92, .38), iron)
        box((x, y, .46), (.82, .85, .09), jade)
        for i in (-1, 1):
            drum(x+i*.31, y+.29*y, .51, .08, .065, steel, sides=6)
        pipe((x, y, .56), (x*.65, y*.65, .71), .163, steel, 8)
    for i in range(-2, 3):
        drum(1.29*x, i*.25, .19, .45, .123, copper)
        drum(1.29*x, i*.25, .64, .06, .107, china)
    pipe((1.29*x, -.53, .76), (1.29*x, .53, .76), .043, black)
    for z, r, mat in ((.49,.126,china),(.59,.105,black),(.69,.13,china),(.79,.103,red if x<0 else green)):
        drum(.98*x, -1.42, z, .1, r, mat)
for z, r, mat in ((.2,1.26,steel),(.32,1.2,copper),(.46,1.16,black),(.57,.59,steel),(.63,.53,jade)):
    drum(0, 0, z, .14, r, mat, sides=64)
for y in (-1.32, 1.28):
    box((0,y,.38), (1.47,.37,.45), steel)
    box((0,y,.617), (1.32,.32,.053), black)
render('bed', 4)

for name, radius, enamel in [('outer', 1.035, jade), ('inner', .732, yellow)]:
    start(name)
    for i in range(48):
        a = i*m.pi/24
        x, y = radius*m.cos(a), radius*m.sin(a)
        box((x,y,0), (.24,radius*.14,.12), steel if i%12<8 else enamel, a)
        if i%12<5:
            box((x,y,.081), (.26,radius*.094,.065), copper, a)
        elif i%12==6:
            drum(x,y,.06,.034,.053,black,sides=6)
        elif i%12==9:
            box((x,y,.082), (.18,.065,.044), china, a)
    render(name, 4)

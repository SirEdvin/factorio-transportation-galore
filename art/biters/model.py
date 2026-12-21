"""blender -b -t 3 --python-exit-code 1 -P art/biters/model.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import b, box, drum, pipe, start, render, worn, m, iron, black, steel, copper, yellow, red, green, finish

shell = worn('Plum chitin', (.44, .068, .16))
ivory = worn('Horn', (1, .83, .51))
mint = worn('Enamel', (.045, .78, .65))
pod = worn('Chrysalis', (.84, .93, .12))


def sac(x, y, z, w, d, h, mat):
    b.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=(x,y,z))
    obj = finish(mat, 0)
    obj.scale = w,d,h


def saddle(z, broken=False):
    box((0,-.08,z),(.68,.55,.09),iron)
    for i in (-1,1):
        plate = box((i*.31,-.08,z-.045),(.18,.58,.23),mint, .5 if broken and i==1 else 0)
        plate.rotation_euler.y = i*.45
        for y in (-.26,.1):
            drum(i*.3,y,z+.04,.07,.046,steel,sides=6)
        pipe((i*.18,-.34,z),(i*.18,.18,z),.045,yellow)


for pose in ('walk','haul','tired','spent'):
    laden = pose in ('haul','spent')
    low = pose in ('tired','spent')
    for frame in range(8):
        start(pose)
        phase = frame*m.pi/4
        z = (.14 if low else .24 if laden else .3)+.025*m.sin(phase*2)
        for i in (-1,1):
            for k in (-1,0,1):
                t = phase+(k+i*.5)*m.pi
                joint = (i*.48, k*.36+.09*m.sin(t), z+.12)
                paw = (i*(.77 if low else .68), k*.48+.17*m.sin(t), .02+.13*max(0,m.cos(t)))
                pipe((i*.14,k*.22,z),joint,.09,shell,8,top=.06)
                pipe(joint,paw,.075,ivory,8,top=.012)
                sac(*joint,.082,.08,.08,copper)
            pipe((i*.15,.38,z),(i*.23,.61,z+.04),.084,copper,8,top=.053)
            pipe((i*.23,.61,z+.04),(i*.05,.75,z),.061,ivory,8,top=.008)
        sac(0,-.13,z,.34,.52,.21,shell)
        for k in range(3):
            sac(0,-.34-k*.12,z+.075,.32-k*.074,.16,.17,iron if k==1 else shell)
        sac(0,.35,z,.29,.26,.18,shell)
        for i in (-1,1):
            sac(i*.15,.49,z+.126,.062,.047,.045,pod)
        saddle(z+.21)
        if laden:
            box((0,-.08,z+.39),(.47,.45,.28),yellow)
            for i in (-1,1):
                box((i*.124,-.08,z+.4),(.062,.48,.31),black)
        render(f'{pose}-{frame}', 3)

for role in ('saddle','broken','wreck','feed','vent','trough','loader','unloader','nest'):
    for j in range(8 if role in ('nest','trough','loader','unloader') else 1):
        start(role)
        h = .5-.5*m.cos(j*m.pi/4)
        size = 3
        if role in ('saddle','broken','wreck'):
            if role=='wreck':
                box((0,0,.1),(.89,.8,.2),black,.24)
                for i in (-1,1): box((i*.22,0,.24),(.2,.8,.12),yellow,.24)
            saddle(.4,role!='saddle')
            if role!='saddle': pipe((-.13,.15,.46),(.35,-.28,.6),.065,red)
        elif role=='feed':
            for x,y,z in ((-.21,.06,.12),(.18,.12,.1),(0,-.16,.19)):
                drum(x,y,z,.22,.21,pod,sides=7)
        elif role=='vent':
            drum(0,0,0,.22,.47,iron,sides=8)
            drum(0,0,.16,.7,.21,copper,top=.32)
            for k in range(4): drum(0,0,.37+.17*k,.085,.29+.022*k,mint)
            drum(0,0,.94,.06,.25,black)
            drum(0,0,1,.04,.16,pod)
        else:
            nest = role=='nest'
            size = 5 if nest else 4
            r = 1.24 if nest else .78
            drum(0,0,.02,.28,r+.13,iron,sides=8)
            for i in (-1,1):
                box((i*r,0,.19),(.24,2*r,.33),steel)
                for k in (-1,1):
                    drum(i*r,k*(r-.1),.31,.1,.091,black,sides=6)
                drum(i*r,.32,.37,.45,.084,iron)
                drum(i*r,.32,.82,.1,.096,red if i<0 else green)
            if nest:
                for z,rad,mat in ((.22,1.22,copper),(.36,1.17,iron),(.55,1.06,steel),(.65,1,black)):
                    drum(0,0,z,.17,rad,mat,sides=16)
                for x,y,k in ((-.33,.26,1),(.39,.2,.85),(.04,-.36,.74)):
                    sac(x,y,.8,.43*k,.44*k,.55*k+.2*h,pod)
                for i in range(8):
                    a=i*m.pi/4
                    pipe((1.24*m.cos(a),1.24*m.sin(a),.3),(.91*m.cos(a),.91*m.sin(a),1),.102,mint)
                box((0,-1.07,.26),(1.32,.56,.58),iron)
                box((0,-1.28,.28),(.99,.31,.43),black)
                for i in (-1,1): box((i*.54,-1.32,.32),(.11,.2,.59),yellow)
            elif role=='trough':
                box((0,0,.42),(1.46,1.55,.29),copper)
                box((0,0,.57),(1.23,1.28,.1),black)
                for i in range(12):
                    drum(.35*(i%3-1),.29*(i//3-1.5),.61,.14+.1*h,.14,pod,sides=7)
                for i in (-1,1): pipe((i*r,-.6,.24),(i*r,.14,.79),.094,mint)
            else:
                paint = yellow if role=='loader' else mint
                for i in range(7):
                    pipe((-.49,-.65+i*.21,.38),(.49,-.65+i*.21,.38),.093,steel)
                for i in (-1,1):
                    x=i*(.55-.25*h)
                    pipe((i*.68,-.21,.36),(x,-.21,.84),.102,copper)
                    box((x,-.19,.88),(.22,.91,.26),paint)
                    drum(x,-.2,1.01,.04,.071,iron)
                    for k in (-1,1): box((x-.08*i,-.19+.38*k,.83),(.29,.12,.31),steel)
                for i in (-1,1): box((i*.14,-.78,.52),(.13,.49,.09),paint,i*(.8 if role=='loader' else -.8))
        render(f'{role}-{j}',size)

"""blender -b -t 1 --python-exit-code 1 -P art/quantum/model.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import start, box, drum, pipe, worn, render, m, iron, black, steel, yellow, copper, red, green, b, s, out

jade = worn('Petrol enamel', (.035, .17, .18))
china = worn('Porcelain', (.73, .67, .49))
bronze = worn('Gunmetal', (.26, .21, .14))
s.cycles.samples = 12
s.render.resolution_percentage = 200
s.view_settings.exposure = -.65
sun = next(o for o in s.objects if o.type == 'LIGHT')
sun.rotation_euler = (.78, 0, 3.98)


def save(name):
    s.camera.data.ortho_scale = 6
    s.render.resolution_x = s.render.resolution_y = 384
    b.ops.wm.save_as_mainfile(filepath=str(out / (name+'.blend')), compress=True)


start('weight')
for i in range(4):
    box((0, 0, -.26 + .18*i), (1.42, .97, .175), iron if i != 3 else steel)
for x in (-.48, .48):
    box((x, 0, 0), (.17, 1, .78), yellow)
    drum(x, 0, .39, .07, .08, black, sides=6)
box((0, 0, .39), (.53, .25, .04), black)
render('weight', 2)

# Cylindrical vault with a flared base and a deep, unlit transfer well.
start('vault')
for z, h, r, mat in [(0,.18,1.43,black),(.16,.18,1.39,iron),(.3,.34,1.28,jade),
                     (.58,.1,1.31,bronze),(.67,.08,1.24,steel),(.74,.04,1.18,black)]:
    drum(0,0,z,h,r,mat,sides=48)
for i in range(24):
    a = m.tau*i/24
    x, y = m.cos(a), m.sin(a)
    box((x*1.29,y*1.29,.37),(.16,.21,.45),jade if i%3 else iron,a)
    drum(x*1.27,y*1.27,.64,.08,.048,steel,sides=6)
for i in range(-4,5):
    box((0,.135*i,.786),(2*m.sqrt(.37-(.135*i)**2),.077,.018),iron)

for d in (-1,1):
    # Rear capacitor stacks. Tie the bus bars into the shoulder of the drum.
    x, y = 1.075*d, .99
    box((x,y,.27),(.72,.79,.53),iron,.17*d)
    for z, h, r, mat in [(.46,.19,.4,jade),(.63,.9,.29,black),(1.49,.14,.36,iron),
                         (1.62,.08,.31,bronze),(1.69,.035,.23,black),(1.72,.05,.135,steel)]:
        drum(x,y,z,h,r,mat)
    for j in range(6):
        drum(x,y,.68+.137*j,.1,.326,copper,sides=24)
    for i in (-1,1):
        pipe((x+i*.26,y-.22,.58),(x+i*.26,y-.22,1.62),.041,steel)
        drum(x+i*.26,y-.22,1.61,.055,.06,iron,sides=6)
    pipe((x,y,1.75),(x*.72,.79,1.76),.066,bronze)
    pipe((x*.72,.79,1.76),(x*.54,.76,.8),.065,black)
    box((d*1.31,-.1,.42),(.35,.9,.67),iron)
    for j in range(4):
        box((d*1.36,-.37+.18*j,.78),(.255,.119,.105),bronze)
    # Front contact caps stay on the original wire anchors.
    box((d*1.04,-1.02,.27),(.59,.79,.54),jade,-d*.24)
    box((d*1.04,-1.02,.56),(.51,.68,.09),iron,-d*.24)
    for z, mat in [(.51,china),(.61,black),(.69,china),(.77,red if d<0 else green)]:
        drum(.98*d,-1.43,z,.095,.113,mat)
    pipe((1.02*d,-1.36,.71),(1.37*d,-.52,.68),.054,black)
    pipe((1.2*d,-.74,.65),(1.37*d,-.52,.68),.077,copper)
    drum(d*1.22,-1.13,.58,.08,.067,steel,sides=6)
box((0,-1.295,.31),(1.48,.39,.61),iron)
box((0,-1.34,.625),(1.38,.29,.066),bronze)
box((0,-1.35,.67),(1.24,.19,.047),black)
for j in range(-5,6):
    box((j*.115,-1.495,.29),(.056,.05,.4),bronze)
for j in range(5):
    x = -.48+j*.235
    pipe((x,1.29,.42),(x,1.29,1.07),.099,iron)
    drum(x,1.29,1.07,.075,.085,china)
pipe((-.5,1.29,1.16),(.5,1.29,1.16),.045,copper)
save('vault')
render('bed', 6)

# Two leaves slide behind the inner race. The packer crops them to its bore.
for d, name in [(-1,'left'),(1,'right')]:
    start(name)
    box((d*.343,0,-.093),(.68,1.37,.1),black)
    for j in range(-2,3):
        box((d*.35,.27*j,-.027),(.63,.259,.085),bronze if j%2 else iron)
        box((d*.38,.27*j,.02),(.4,.163,.044),jade)
        drum(d*.214,.27*j,.037,.036,.038,steel,sides=6)
    box((d*.105,0,.026),(.134,1.32,.075),yellow)
    box((d*.025,0,.006),(.042,1.32,.091),steel)
    for j in (-1,1):
        box((d*.35,.32*j,.081),(.38,.115,.074),steel)
        box((d*.49,.32*j,.097),(.23,.17,.13),iron)
    save(name)
    render(name, 2)

for name,r in [('outer',1.045),('inner',.789)]:
    start(name)
    for i in range(48):
        a = i*m.tau/48
        x,y = m.cos(a),m.sin(a)
        def lug(radius,width,length,z,mat):
            box((radius*x,radius*y,z),(width,length,.066),mat,a)
        if name=='outer':
            lug(r,.256,.139,-.04,iron)
            if i%12<7:
                lug(r,.22,.102,.018,copper)
            elif i%12==9:
                lug(r,.239,.55,.033,jade)
                lug(r,.185,.27,.086,yellow)
                drum(r*x,r*y,.117,.037,.057,black,sides=6)
        else:
            lug(r,.172,.108,-.031,bronze)
            if i%12==0:
                lug(r,.173,.345,.013,china)
            elif i%3==0:
                lug(r,.2,.11,.015,steel)
    save(name)
    render(name, 3)

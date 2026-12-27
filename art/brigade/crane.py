"""blender -b -t 6 --python-exit-code 1 -P art/brigade/crane.py -- raw"""
import math as m
import sys
from pathlib import Path
import bpy as b
sys.path.insert(0,str(Path(__file__).parent))
import model as M
from model import box, drum, pipe, steel, yellow, copper, iron, black, red, green

M.start('Cast outriggers')
base=M.root
s=M.s
s.name='Brigade | twin-ram slewing crane'
s.camera.data.ortho_scale=6
s.render.resolution_x=s.render.resolution_y=384
s.cycles.samples=16
slate=M.worn('Blue grey enamel',(.145,.215,.26))

def hose(path,r,mat):
    cu=b.data.curves.new('Flexible conduit','CURVE')
    cu.dimensions='3D';cu.bevel_depth=r;cu.bevel_resolution=2
    c=cu.splines.new('BEZIER');c.bezier_points.add(len(path)-1)
    for p,co in zip(c.bezier_points,path):
        p.co=co;p.handle_left_type=p.handle_right_type='AUTO'
    ob=b.data.objects.new('Return hose',cu);s.collection.objects.link(ob)
    ob.parent=M.root;cu.materials.append(mat)

def bolt(x,y,z,r=.065):
    drum(x,y,z,.04,r*1.35,black,sides=12)
    drum(x,y,z+.04,.07,r,steel,sides=6)

for i in [-1,1]:
    for j in [-1,1]:
        x,y=i*1.49,j*1.49
        a=m.atan2(j,i)
        box((x,y,.10),(.78,.74,.19),black)
        box((x,y,.23),(.72,.68,.15),slate)
        for k in [-1,1]:bolt(x+k*.222,y-k*j*i*.202,.305)
        box((i*1.01,j*1.01,.36),(1.58,.42,.31),iron,a)
        box((i*1.10,j*1.10,.53),(1.3,.32,.08),slate,a)
        for k in [-1,1]:
            ox,oy=k*j*.135,-k*i*.135
            pipe((x+ox,y+oy,.48),(.57*i+ox,.57*j+oy,.92),.076,steel)
            pipe((i*1.18+ox,j*1.18+oy,.63),(.64*i+ox,.64*j+oy,.9),.114,iron)
        drum(x,y,.36,.18,.19,yellow,sides=8)
        bolt(x,y,.54,.088)
    # Wire contacts on fixed, insulated cross shoes.
    x=i*1.48
    box((x,-1.05,.27),(.38,.47,.29),iron)
    drum(x,-1,.37,.69,.095,copper)
    for z in [.48,.63,.78,.93]: drum(x,-1,z,.091,.156,red if i<0 else green)
    drum(x,-1,1.04,.08,.096,steel,sides=6)
    hose([(x,-1,.57),(i*1.06,-1.37,.37),(i*.77,-1.27,.39),(i*.54,-.74,.47)],.055,black)
    hose([(x,-1,.76),(i*1.06,-1.24,.49),(i*.8,-1.15,.42),(i*.54,-.74,.51)],.028,red if i<0 else green)
# Bolted bearing with exposed teeth and a service lip.
for z,h,r,mat in [(0,.26,1.23,black),(.24,.23,1.26,iron),(.46,.13,1.27,steel),(.59,.22,1.10,black),(.81,.13,1.17,copper),(.94,.15,1.14,iron),(1.09,.08,1.07,slate)]:
    drum(0,0,z,h,r,mat,sides=40)
for i in range(32):
    a=i*m.tau/32;x,y=m.cos(a),m.sin(a)
    box((1.12*x,1.12*y,.69),(.18,.115,.22),iron,a)
    if i%2==0:bolt(.979*x,.979*y,1.16,.055)
# Rotating cradle: counterweight, ribbed winch and landing prongs.
b.ops.object.empty_add();M.root=b.context.object;M.root.name='Swivel';M.root.parent=base
box((-.83,0,1.21),(1.12,1.48,.21),black)
pipe((-1.07,-.76,1.53),(-1.07,.76,1.53),.355,iron)
for i in range(-5,6):
    y=i*.093;pipe((-1.07,y-.028,1.53),(-1.07,y+.028,1.53),.34,copper)
for i in [-1,1]:
    pipe((-1.07,i*.55,1.53),(-1.07,i*.69,1.53),.39,slate)
    pipe((-1.07,i*.69,1.53),(-1.07,i*.79,1.53),.215,steel)
    bolt(-1.07,i*.61,1.91)
    box((.94,i*.39,1.09),(1.44,.19,.19),yellow)
    pipe((.54,i*.38,.7),(1.49,i*.39,1.05),.091,steel)
    box((1.49,i*.39,1.22),(.19,.21,.33),yellow)
    box((1.49,i*.39,1.41),(.2,.22,.07),iron)
    hose([(-1.06,i*.71,1.53),(-.78,i*.84,1.38),(-.29,i*.81,1.34),(.14,i*.53,1.62)],.059,black)
    box((.01,i*.42,1.49),(1.08,.24,.63),yellow)
    for x in [-.35,.35]:bolt(x,i*.42,1.805)
    pipe((0,i*.53,1.53),(0,i*.66,1.53),.192,iron)
    pipe((0,i*.66,1.53),(0,i*.71,1.53),.11,steel,6)
drum(0,0,1.14,.47,.51,black)
drum(0,0,1.60,.12,.32,steel)
s.render.filepath='//east.png'
b.ops.wm.save_as_mainfile(filepath=str(M.out/'slewing-crane.blend'),compress=True)

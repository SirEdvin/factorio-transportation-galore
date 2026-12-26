"""blender -b -t 2 --python-exit-code 1 -P art/quantum/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, render, cream, brass, paint
from model import b, start, box, drum, pipe, finish, worn, m, iron, black, steel, copper


jade = worn('Petrol enamel', (.018,.319,.342))
plate = worn('Electrolytic copper', (.72,.128,.021))
field = worn('Transfer field', (.01,.47,.68))
shader = field.node_tree.nodes['Principled BSDF']
shader.inputs['Emission Color'].default_value = (.001,.375,1,1)
shader.inputs['Emission Strength'].default_value = 2.45


def ring(x,y,z,r,gauge,mat):
    b.ops.mesh.primitive_torus_add(location=(x,y,z),major_radius=r,minor_radius=gauge,
                                   major_segments=48,minor_segments=12)
    for face in finish(mat,0).data.polygons: face.use_smooth=True


def chamber(x,y,load):
    for z,h,r,mat in ((0,.17,1.08,black),(.14,.15,1.14,iron),(.26,.39,1.04,jade),
                      (.63,.12,1.09,steel),(.75,.078,1.03,black)):
        drum(x,y,z,h,r,mat,sides=48)
    ring(x,y,.82,.9,.103,copper)
    ring(x,y,.84,.697,.048,field)
    for i in range(16):
        a=i*m.pi/8
        u,v=m.cos(a),m.sin(a)
        box((x+1.045*u,y+1.045*v,.443),(.15,.168,.363),iron,a)
        if i%2==0:
            box((x+.93*u,y+.93*v,.87),(.289,.208,.136),paint,a)
            drum(x+.93*u,y+.93*v,.938,.058,.068,black,sides=6)
        else:
            box((x+.816*u,y+.816*v,.867),(.155,.176,.085),cream,a)
    for i in range(-2,3):
        box((x+.161*i,y-1.071,.379),(.093,.156,.371),brass if i==0 else steel)
    for sign in (-1,1):
        u,v=x+.846*sign,y+.733
        drum(u,v,.09,1.22,.215,iron)
        for i in range(5): drum(u,v,.586+.133*i,.084,.244,copper,sides=24)
        drum(u,v,1.239,.146,.256,jade)
        drum(u,v,1.378,.075,.174,brass,sides=12)
        pipe((u,v,1.456),(x+.476*sign,v,.881),.06,steel)
    for i in range(4):
        box((x,y,1.104+.157*i),(1.075,.767,.143),load,-.29)
    ring(x,y,.99,.585,.023,field)


def exchange():
    start('Quantum exchange | paired transfer wells')
    model.root.scale.y=1
    chamber(-.975,-.889,steel)
    chamber(.975,.889,plate)
    # The streams coalesce at the receiving well.
    for side in (-1,1):
        for i in range(14):
            a=m.pi*(i+1)/15
            x=side*(.975*m.cos(a)+.967*m.sin(a))
            y=side*.889*m.cos(a)-(1.85 if side>0 else -1.24)*m.sin(a)
            z=1.732-side*.52*m.sin(a)+(.245*m.sin(2*a) if side>0 else 0)
            size=.069+.009*i
            box((x,y,z),(size,size,size),field,a+.26)


def interplanetary():
    start('Interplanetary exchange | Nauvis and Vulcanus')
    model.root.scale.y=1
    for side in (-1,1):
        chamber(side*1.195,-.93+side*.31,plate if side>0 else steel)
    for side in (-1,1):
        for i in range(10):
            a=m.pi*(i+1.35)/11.7
            x=side*1.17*m.cos(a)
            y=-.93+side*.31*m.cos(a)+(.403 if side>0 else -2.04)*m.sin(a)
            z=1.658+side*.428*m.sin(a)
            size=.082+.011*i
            box((x,y,z),(size,size,size),field,a)


exchange()
render('quantum-exchange', .814, .954, 5.38)
interplanetary()
render('quantum-planetary', .824, 1.299, 5.58)

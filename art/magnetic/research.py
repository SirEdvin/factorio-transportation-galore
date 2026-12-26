"""blender -b -t 2 --python-exit-code 1 -P art/magnetic/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, scene, render, cream, slate
from model import b, box, drum, pipe, start, worn, m, iron, black, steel, copper, finish


porcelain = worn('Vitreous steel', (.65,.72,.74))
blue = worn('Anodised stator', (.028,.118,.165))
orange = worn('Safety orange', (1,.245,.009))
windings = worn('Copper winding', (.89,.24,.046))
windings.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color=(.271,.042,.009,1)
glass = worn('Induction strip', (.016,.49,.63))
for mat in (porcelain,blue,orange,glass):
    ramp=mat.node_tree.nodes['Color Ramp'].color_ramp
    ramp.elements[0].position,ramp.elements[1].position=.243,.392
lamp=glass.node_tree.nodes['Principled BSDF']
lamp.inputs['Emission Color'].default_value=(.014,.55,.72,1)
lamp.inputs['Emission Strength'].default_value = 1.65


def shell(sections,mat):
    verts,faces=[],[tuple(reversed(range(8)))]
    for x,w,lo,hi in sections:
        n=len(verts)
        for y,z in ((-.77*w,lo),(.77*w,lo),(w,lo+.058),(w,hi-.073),
                    (.72*w,hi),(-.72*w,hi),(-w,hi-.073),(-w,lo+.058)):
            verts.append((x,y,z))
        if n:
            for i in range(8):
                j=(i+1)%8
                faces.append((n-8+i,n-8+j,n+j,n+i))
    faces.append(tuple(range(n,n+8)))
    mesh=b.data.meshes.new('Capsule fairing')
    mesh.from_pydata(verts,[],faces)
    obj=b.data.objects.new('Capsule fairing',mesh)
    scene.collection.objects.link(obj)
    b.context.view_layer.objects.active=obj
    finish(mat,.035)


def magnetic_freight():
    start('Magnetic freight | launching a loaded shell')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.742
    for side in (-1,1):
        y=side*.51
        box((-.08,y,.024),(3.69,.211,.185),blue)
        box((-.08,y,.143),(3.71,.137,.072),steel)
        box((-.08,y,.192),(3.49,.062,.032),glass)
        box((1.713,y,.049),(.176,.238,.229),iron)
        drum(1.711,y,.159,.058,.053,cream,sides=6)
        for x in (-1.36,-.71):
            box((x,side*.841,.281),(.248,.273,.618),slate)
            drum(x,side*.85,.59,.081,.093,steel,sides=6)
    shell([(-1.68,.383,.32,.622),(-1.441,.667,.278,.693),(.971,.667,.278,.693),
           (1.647,.448,.343,.575),(1.916,.256,.395,.551)],black)
    shell([(.723,.673,.488,1.08),(1.094,.626,.485,1.042),
           (1.651,.445,.459,.751),(1.937,.244,.458,.629)],porcelain)
    shell([(.76,.489,.952,1.122),(1.069,.434,.935,1.111),(1.53,.252,.704,.864)],blue)
    box((1.63,0,.792),(.103,.499,.092),glass).rotation_euler.y=.42
    for side in (-1,1):
        box((-.326,side*.586,.761),(1.996,.172,.315),orange)
        box((-.326,side*.588,.931),(1.806,.115,.06),cream)
        box((-1.458,side*.394,.753),(.42,.384,.288),porcelain,side*.19)
        box((.52,side*.669,.654),(.438,.076,.121),iron)
        for x in (.384,.642):
            pipe((x,side*.688,.654),(x,side*.723,.654),.042,steel,6)
    # Strap the load to the open deck ahead of the coil.
    for i in range(5):
        box((.053,0,.74+.097*i),(1.042,.896,.094),steel)
    for x in (-.251,.342):
        box((x,0,.962),(.116,.927,.53),copper)
    for i in range(7):
        outer=i in (0,6)
        b.ops.mesh.primitive_torus_add(location=(-1.63+.178*i,0,.771),rotation=(0,m.pi/2,0),
            major_radius=.962,minor_radius=.109 if outer else .086,major_segments=56,minor_segments=16)
        ring=finish(iron if outer else windings,0)
        for f in ring.data.polygons: f.use_smooth=True


magnetic_freight()
render('magnetic-freight-rails', .928, .628, 5.18)

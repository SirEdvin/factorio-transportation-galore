"""blender -b -t 2 --python-exit-code 1 -P art/biters/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, render, cream, brass, paint
from model import b, start, box, drum, pipe, finish, worn, m, iron, black, steel, copper

shell = worn('Mulberry chitin', (.267,.053,.074))
ridge = worn('New growth', (.59,.166,.084))
joint = worn('Flexible cuticle', (.135,.032,.018))
horn = worn('Horn', (.95,.674,.328))
olive = worn('Lichen enamel', (.315,.408,.051))
strap = worn('Harness webbing', (.073,.031,.013))
eye = worn('Amber', (1,.23,.004))
for mat in (shell,ridge,joint,horn,eye,strap):
    shader=mat.node_tree.nodes['Principled BSDF']
    shader.inputs['Metallic'].default_value=0
    shader.inputs['Roughness'].default_value=.32 if mat!=strap else .84
    ramp=mat.node_tree.nodes['Color Ramp'].color_ramp
    ramp.elements[0].position=.24
    ramp.elements[1].position=.57


def lobe(pos,size,mat,tilt=0):
    b.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20,location=pos)
    obj=finish(mat,0)
    obj.scale=size
    obj.rotation_euler.y=tilt
    for face in obj.data.polygons: face.use_smooth=True
    return obj


def claw(points,mat):
    for (x,y,z,r),(u,v,w,t) in zip(points,points[1:]):
        pipe((x,y,z),(u,v,w),r,mat,16,top=t)
        if t>.03: lobe((u,v,w),(t,t,t),mat)


def animal():
    start('Cargo biter | trail worker')
    model.root.scale.y=1
    model.root.rotation_euler.z=.49
    lobe((.23,0,1.203),(1.72,.918,.789),joint)
    for x,z,w,h in ((1.634,1.297,.629,.584),(.979,1.501,.801,.663),(.25,1.54,.913,.776),(-.524,1.514,.928,.804)):
        lobe((x,0,z),(.754,w,h),shell,.163)
        for k in (-1,1):
            claw([(x+.235,k*w*.56,z+.31,.186),(x+.552,k*w*.695,z+.48,.114),
                  (x+.958,k*w*.76,z+.644,.004)],ridge)
    for side in (-1,1):
        for x,dx in ((-.86,-.957),(.02,.093),(1.078,1.129)):
            knee=(x+.43*dx,side*(1.564 if dx<0 else 1.605),1.266)
            heel=(x+dx+(.44 if side>0 else 0),side*(2.127 if dx<1 else 1.908),.358)
            pipe((x,side*.44,1.08),knee,.217,joint,top=.159)
            lobe(knee,(.237,.226,.261),shell)
            a,c,h=knee
            claw([(*knee,.185),(a+.32*dx,c+.27*side,.941,.137),(*heel,.097)],ridge)
            claw([(*knee,.124),(a+.232,c+.285*side,h+.207,.005)],horn)
            u,v,w=heel
            claw([(u,v,w,.107),(u-.061,v+side*.083,.119,.074),(u-.338,v+side*.157,.036,.004)],horn)
    for i in range(3):
        x=1.27+.322*i
        lobe((x,0,1.379-.086*i),(.571-.088*i,.783-.165*i,.647-.115*i),shell,.249)
    lobe((-1.405,0,1.028),(.819,.831,.688),joint,-.35)
    lobe((-1.394,0,1.363),(.832,.854,.631),shell,-.368)
    for side in (-1,1):
        lobe((-1.716,.511*side,1.439),(.598,.319,.195),ridge,-.386)
        lobe((-1.955,.691*side,1.173),(.262,.212,.183),black,-.31)
        lobe((-2.058,.801*side,1.184),(.157,.106,.114),eye,-.31)
        lobe((-2.108,.88*side,1.213),(.063,.043,.082),black,-.31)
        lobe((-1.928,.486*side,.828),(.45,.34,.368),ridge)
        claw([(-2.024,.55*side,.875,.242),(-2.417,.815*side,.734,.198),
              (-2.782,.829*side,.62,.138),(-3.026,.568*side,.615,.082),(-3.122,.179*side,.827,.005)],horn)
        claw([(-2.455,.858*side,.702,.114),(-2.594,.464*side,.75,.004)],horn)
        claw([(-1.178,.611*side,1.613,.129),(-1.306,.888*side,1.869,.092),(-1.606,1.083*side,2.104,.006)],ridge)
        for i in range(3):
            claw([(-2.083,.177*side,.723+i*.165,.092),(-2.355,.051*side,.654+i*.165,.005)],cream)


def harness():
    for x in (-.312,.836):
        for side in (-1,1):
            points=[(x,0,2.317),(x,.544*side,2.19),(x,.883*side,1.827),(x,.841*side,1.018)]
            for a,c in zip(points,points[1:]): pipe(a,c,.086,strap,12)
            box((x,.532*side,2.195),(.243,.256,.139),brass).rotation_euler.x=-side*.415
    for side in (-1,1):
        y=side*1.012
        box((.261,y,1.693),(1.438,.721,.741),olive)
        box((.261,y,1.326),(1.491,.75,.133),iron)
        box((.261,y,2.079),(1.545,.814,.142),paint)
        box((.261,y,2.152),(1.406,.678,.076),black)
        for i in range(4):
            box((.261,y,2.226+i*.104),(1.243,.579,.097),steel if side<0 else copper)
        for x in (-.163,.686):
            box((x,y,1.972),(.143,.849,1.317),strap)
            box((x,y+side*.453,1.755),(.244,.085,.245),brass)
            box((x,y+side*.51,1.754),(.124,.041,.117),iron)
            box((x,y,2.632),(.171,.258,.06),steel)


animal()
harness()
render('cargo-biters', .898, 1.247, 6.66)


def panniers():
    ramp=strap.node_tree.nodes['Color Ramp'].color_ramp
    ramp.elements[0].position,ramp.elements[1].position=.36,.51
    start('Reinforced panniers | twin load frames')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.49
    for y in (-.516,.516):
        for r,depth,width,mat in ((.673,.168,.323,strap),(.796,.123,.241,steel)):
            for i in range(12):
                a=(i+.5)*m.pi/12
                box((r*m.cos(a),y,1.312+r*m.sin(a)),(depth,width,.221),mat).rotation_euler.y=-a
        for k in (-1,1):
            box((.769*k,y,1.226),(.337,.389,.603),iron)
            pipe((.745*k,y-.223,1.373),(.745*k,y+.223,1.373),.127,brass)
    box((0,0,2.146),(.422,1.423,.165),olive)
    for y in (-.516,.516):
        pipe((0,y,2.219),(0,y,2.285),.106,brass,6)
    for k in (-1,1):
        x=1.47*k
        box((x,0,.722),(1.232,1.526,1.334),olive)
        box((x,0,.112),(1.344,1.632,.224),iron)
        box((x,0,1.367),(1.395,1.691,.173),paint)
        box((x,0,1.439),(1.247,1.538,.112),black)
        for i in range(5):
            box((x,0,1.531+.109*i),(1.139,1.374,.107),steel if k<0 else copper,.023*(i%3-1))
        for side in (-1,1):
            u=x+side*.539
            box((u,0,1.096),(.148,1.722,1.88),iron)
            box((u,-.866,.765),(.178,.065,1.286),steel)
            for z in (.279,1.238):
                pipe((u,-.884,z),(u,-.961,z),.075,brass,6)
        for side in (-1,1):
            box((x,-.812,.624),(1.253,.075,.132),steel).rotation_euler.y=side*.666
        pipe((x,-.834,.624),(x,-.899,.624),.119,brass,6)
        for y in (-.421,.421):
            box((x,y,1.096),(1.432,.204,1.938),strap)
            box((x+.746*k,y,.862),(.096,.332,.365),brass)
            box((x+.809*k,y,.862),(.063,.177,.221),iron)
            box((x,y,2.079),(.336,.213,.055),cream)
        pipe((x-.298,-.96,1.117),(x+.298,-.96,1.117),.077,strap)
        for dx in (-.29,.29):
            pipe((x+dx,-.796,1.237),(x+dx,-.96,1.117),.079,brass)


panniers()
render('biter-capacity', 1.005, 1.151, 5.57)


feed = worn('Press cake', (.39,.54,.035))
meal = worn('Fresh nutrients', (.85,.806,.699))
for mat in (feed,meal):
    mat.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value=0
    mat.node_tree.nodes['Noise Texture'].inputs['Scale'].default_value=19
    ramp=mat.node_tree.nodes['Color Ramp'].color_ramp
    ramp.elements[0].color=(.333,.127,.062,1) if mat==meal else (.083,.068,.001,1)
    ramp.elements[0].position,ramp.elements[1].position=.302,.529


def culture():
    start('Pellet fermentation | colony ration press')
    model.root.scale.y=1
    model.root.rotation_euler.z=.526
    y=.531
    for z,h,r,mat in ((.051,.235,.984,iron),(.27,1.289,.928,olive),(.341,.127,.967,steel),
                      (1.322,.151,.981,iron),(1.498,.159,1.02,paint),(1.652,.061,.936,black)):
        drum(0,y,z,h,r,mat,sides=48)
    for i in range(10):
        a=i*m.tau/10
        x,v=.926*m.cos(a),y+.926*m.sin(a)
        box((x,v,.917),(.097,.109,1.237),copper,a)
        pipe((x,v,1.386),(1.104*x,y+1.104*(v-y),1.386),.08,brass,6)
    drum(0,y,1.691,.602,.879,meal,sides=48,top=.055)
    for x,v,z,r in ((0,0,2.174,.172),(-.425,.166,1.934,.202),(.401,-.183,1.956,.167),(.106,-.589,1.826,.149)):
        b.ops.mesh.primitive_ico_sphere_add(subdivisions=3,radius=r,location=(x,y+v,z))
        finish(meal,0).scale.z=.771
    for i in range(57):
        a=i*2.4;r=.217+.551*(i%7)/6
        b.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.045+.022*m.sin(i),location=(r*m.cos(a),y+r*m.sin(a),2.324-.732*r))
        finish(meal,0)
    points=[(-.817,y,.556),(-1.266,y,.556),(-1.392,y,.729),(-1.392,y,1.703),(-1.282,y,1.835),(-1.014,y,1.835),(-.957,y,1.515)]
    for a,c in zip(points,points[1:]): pipe(a,c,.105,copper)
    for i in range(6): drum(-1.392,y,.837+.132*i,.071,.168,brass)
    pipe((0,-.238,.779),(0,-.582,.779),.614,steel,28)
    pipe((0,-.58,.779),(0,-.641,.779),.494,black,28)
    for i in range(3):
        a=m.pi/2+i*m.tau/3
        x,z=.226*m.cos(a),.83+.226*m.sin(a)
        pipe((x,-.636,z),(x,-.725,z),.181,brass)
        pipe((x,-.712,z),(x,-.912,z),.128,feed,7)
    box((0,-1.043,.121),(1.428,1.279,.148),iron)
    for k in (-1,1): box((.683*k,-1.043,.234),(.094,1.322,.293),paint)
    for i,(x,v) in enumerate(((-.406,-1.01),(.027,-1.152),(.431,-1.028),(-.27,-1.449),(.322,-1.463))):
        drum(x,v,.194,.326+.065*m.cos(i*3),.207,feed,sides=7,top=.171).rotation_euler.x=.133*m.sin(3*i)


culture()
render('biter-culture', 1.028, 1.145, 4.329)

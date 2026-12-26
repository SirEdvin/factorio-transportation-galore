"""Spring-return postal hook. Render with Blender 4.0.2, then run pack.py."""
import json, sys
from pathlib import Path
from mathutils import Vector, geometry
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'brigade'))
import model as kit
from model import b, box, drum, pipe, start, render, worn, m, red, green

scene=kit.s
scene.cycles.samples=16
scene.world.color=(.28,.31,.38)
sun=next(o for o in scene.objects if o.type=='LIGHT')
sun.rotation_euler=(.88,0,1.88)
sun.data.energy=5.8
sun.data.color=(1,.90,.76)
b.ops.object.light_add(type='AREA',location=(-3,-3,6),rotation=(.53,-.42,0))
b.context.object.data.energy=134
b.context.object.data.size=3


def stock(name,color,gloss=.41,metallic=.62):
    mat=worn(name,color)
    nodes=mat.node_tree.nodes
    shader=nodes['Principled BSDF']
    shader.inputs['Roughness'].default_value=gloss
    shader.inputs['Metallic'].default_value=metallic
    noise=next(n for n in nodes if n.type=='TEX_NOISE')
    noise.inputs['Scale'].default_value=6 if metallic else 17
    noise.inputs['Detail'].default_value=6
    a,z=next(n for n in nodes if n.type=='VALTORGB').color_ramp.elements
    a.color=(*((.041,.021,.014) if metallic else tuple(.48*c for c in color)),1)
    a.position,z.position=.404,.505
    bump=nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value=.36
    bump.inputs['Distance'].default_value=.015
    link=mat.node_tree.links.new
    link(noise.outputs['Fac'],bump.inputs['Height'])
    link(bump.outputs['Normal'],shader.inputs['Normal'])
    return mat

iron=stock('Gunmetal',(.113,.105,.093))
rim=stock('Mill scale',(.043,.038,.033))
steel=stock('Forged steel',(.68,.62,.56),.27,.78)
tin=stock('Pewter',(.31,.28,.249),.37)
brass=stock('Bearing bronze',(.49,.27,.11),.33)
paint=stock('Oxide primer',(.347,.071,.032),.47,.38)
yellow=stock('Chipped ochre',(.89,.425,.034),.51,.29)
cloth=stock('Flax sailcloth',(.90,.605,.281),.91,0)
seam=stock('Hemp cord',(.342,.157,.052),.87,0)
rope=stock('Red binding tape',(.68,.035,.01),.68,0)
paper=stock('Manila ticket',(.99,.88,.61),.83,0)


def cast(name,offset):
    b.context.view_layer.update()
    shapes=[]
    for obj in kit.root.children:
        pts=[]
        for v in obj.data.vertices:
            x,y,z=obj.matrix_world @ v.co
            pts.append(Vector((x+.74*z-offset[0],-y/m.sqrt(2)+.18*z-offset[1])))
        shapes.append([list(pts[i]) for i in geometry.convex_hull_2d(pts)])
    (kit.out/(name+'.json')).write_text(json.dumps(shapes))


def line(points,r,mat):
    for a,z in zip(points,points[1:]): pipe(a,z,r,mat,10)


def bar(a,z,width,depth,mat):
    a,z=Vector(a),Vector(z)
    beam=box((a+z)*.5,(width,depth,(z-a).length),mat)
    beam.rotation_euler=(z-a).to_track_quat('Z','Y').to_euler()


def bolt(x,y,z,r=.057):
    drum(x,y,z,.038,r*1.27,rim)
    drum(x,y,z+.036,.055,r,steel,sides=6)


# Role hardware fits the front of the common sill, below the swinging pouch.
for mode in ('send','receive'):
    start('Dispatch lift' if mode=='send' else 'Receiving hopper')
    box((0,-.52,.305),(1.44,.58,.135),rim)
    if mode=='send':
        for i in (-1,1):
            x=i*.57
            box((x,-.51,.49),(.29,.55,.27),iron)
            bar((x,-.65,.48),(x,-.28,1.34),.18,.19,yellow)
            bar((x,-.34,1.22),(x,-.13,1.36),.18,.22,yellow)
            pipe((x,-.85,.54),(x,-.64,.54),.134,brass)
            pipe((x,-.88,.54),(x,-.83,.54),.066,steel,6)
        for j in range(3):
            y,z=-.74+j*.155,.495+j*.241
            pipe((-.455,y,z),(.455,y,z),.113,steel)
            for i in (-1,1):pipe((i*.32,y,z),(i*.43,y,z),.12,rim)
    else:
        box((0,-.50,.4),(1.27,.53,.17),rim)
        for i in (-1,1):
            bar((i*.52,-.51,.33),(i*.74,-.51,.79),.72,.117,paint)
            box((i*.741,-.51,.79),(.127,.844,.104),brass)
        for y in (-.185,-.849):
            box((0,y,.532),(1.39,.074,.39),paint)
            box((0,y,.752),(1.54,.102,.107),brass)
        for x in (-.55,.55):
            box((x,-.90,.525),(.127,.077,.413),tin)
            bolt(x,-.833,.79,.048)
    scene.camera.data.ortho_scale=2
    scene.render.resolution_x=scene.render.resolution_y=128
    b.ops.wm.save_as_mainfile(filepath=str(kit.out/(mode+'.blend')),compress=True,copy=True)
    render(mode,2)
if 'roles' in kit.args: sys.exit(0)


# Box-gusset dispatch pouch. The shoulders fold under a stiff leather flap.
start('Railway dispatch pouch • waxed canvas and steel bail')
leather=stock('Oiled hide',(.125,.043,.018),.7,0)
canvas=stock('Waxed ochre canvas',(.68,.365,.095),.83,0)
verts=[]
faces=[]
N=48
for k,(z,width,depth) in enumerate([(-.58,.46,.115),(-.54,.56,.18),(-.46,.59,.22),
        (-.23,.57,.23),(.04,.576,.215),(.24,.54,.19),(.42,.51,.144),(.46,.48,.105)]):
    for j in range(N):
        a=2*m.pi*j/N
        def corner(v): return m.copysign(abs(v)**.36,v)
        x=width*corner(m.cos(a))
        pleat=.023*m.sin(19*x+6*z)+.011*m.cos(32*x-4*z)
        verts.append((x,(depth+pleat)*corner(m.sin(a)),z+.018*m.sin(6*x+z)))
        if k:
            i=(k-1)*N+j
            h=(k-1)*N+(j+1)%N
            faces.append((i,h,h+N,i+N))
faces.extend([tuple(reversed(range(N))),tuple(range(len(verts)-N,len(verts)))])
mesh=b.data.meshes.new('Double gusset')
mesh.from_pydata(verts,[],faces)
body=b.data.objects.new('Pouch',mesh)
scene.collection.objects.link(body)
body.parent=kit.root
mesh.materials.append(canvas)
for face in mesh.polygons: face.use_smooth=True
box((0,0,-.52),(1.13,.377,.115),leather)
box((0,0,.405),(1.11,.41,.122),leather)
box((0,-.221,.219),(1.115,.076,.36),cloth).rotation_euler.x=-.22
box((0,-.272,.089),(1.098,.041,.088),rope)
for sign in (-1,1):
    x=.374*sign
    line([(x,.154,.28),(x,.17,.452),(x,-.217,.492),(x,-.294,.346),(x,-.303,-.089),(x,-.238,-.48)],.05,leather)
    box((x,-.32,.004),(.147,.045,.147),brass)
    box((x,-.352,.011),(.077,.023,.067),rim)
    box((.49*sign,-.183,-.431),(.17,.088,.19),leather)
    pipe((.51*sign,-.233,-.43),(.51*sign,-.261,-.43),.029,tin)
box((.011,-.248,-.207),(.44,.033,.247),leather,-.064)
box((.011,-.271,-.207),(.38,.022,.19),paper,-.064)
for z in (-.18,-.226):box((-.022,-.291,z),(.218,.012,.018),seam)
line([(-.187,0,.45),(-.19,0,.661),(-.124,0,.758),(.124,0,.758),(.19,0,.661),(.187,0,.45)],.055,steel)
for x in (-.19,.19):box((x,0,.472),(.147,.212,.118),brass)
render('bag',2)

# Two J hooks bolted to a narrow sill. Leave the space below them open.
start('Twin forged hooks • rub rail and cheek plates')
box((0,.13,.024),(2.86,.19,.159),rim)
box((0,.11,.12),(2.8,.16,.056),tin)
for sign in (-1,1):
    x=.74*sign
    for dx in (-.45,.45):
        box((x+dx,.223,0),(.218,.473,.168),iron)
        bolt(x+dx,.287,.104,.061)
    box((x,.048,.045),(.385,.29,.238),iron)
    pipe((x-.175,-.082,.127),(x+.175,-.082,.127),.118,brass)
    line([(x,.047,.142),(x,-.256,.08),(x,-.354,-.032),(x,-.488,-.051),(x,-.586,.039),(x,-.6,.245)],.097,yellow)
    pipe((x,-.6,.17),(x,-.6,.277),.095,steel,top=.063)
    bolt(x,.123,.164,.063)
render('rack',5)


start('Trackside hook • anchor plate, gussets and fluted iron post')
for z,w,h,mat in [(.09,1.66,.15,rim),(.208,1.53,.1,iron),(.284,1.38,.058,tin)]:
    box((0,0,z),(w,w,h),mat)
for i in (-1,1):
    for j in (-1,1): bolt(i*.63,j*.63,.33,.079)
    for z,h,r,mat in [(.26,.26,.115,iron),(.51,.21,.076,brass),(.7,.19,.093,red if i<0 else green)]:
        drum(.7*i,.27,z,h,r,mat)
    bar((i*.55,0,.32),(i*.155,0,.97),.15,.18,iron)
    bar((0,i*.55,.32),(0,i*.155,.97),.15,.18,iron)
for z,h,r,mat in [(.31,.15,.46,rim),(.46,.19,.35,paint),(.65,.94,.229,iron),
                  (.72,.09,.26,brass),(1.24,.15,.25,yellow),(1.46,.16,.28,rim)]:
    drum(0,0,z,h,r,mat,sides=12)
cast('base',(.5,0))
render('base',4)

start('Elevated service • riveted portal and bearing plate')
for i in [-1,1]:
    for j in [-1,1]:
        bar((.65*i,.43*j,.42),(.51*i,.35*j,5.08),.18,.18,iron)
    for k in range(3):
        z=.86+k*1.36
        bar((.61*i,-.39,z),(-.55*i,-.39,z+1.36),.093,.071,tin)
        box((.59*i,-.45,z),(.27,.12,.27),paint)
        pipe((.59*i,-.49,z),(.59*i,-.56,z),.075,steel,6)
    pipe((.32*i,0,.6),(.32*i,0,4.92),.09,brass)
for j in range(4): box((0,0,.86+j*1.36),(1.45,.89,.103),rim)
for z,h,r,mat in [(4.91,.12,.79,iron),(5.03,.095,.64,tin),(5.12,.11,.49,paint)]: drum(0,0,z,h,r,mat)
cast('tower',(2,0))
render('tower',6,(0,-2))

for index,d in enumerate('nesw'):
    angle=-index*m.pi/2
    c,s=round(m.cos(angle)),round(m.sin(angle))
    def p(x,y,z): return Vector((x*c-y*s,x*s+y*c,z))
    for frame in range(9):
        start('Forged mail hook • torsion spring and polished nose '+d)
        pipe(p(-.51,0,1.66),p(.51,0,1.66),.12,rim)
        for i in (-1,1):
            pipe(p(i*.365,0,1.66),p(i*.448,0,1.66),.209,paint,12)
            pipe(p(i*.451,0,1.66),p(i*.535,0,1.66),.108,brass,6)
            coil=[p(i*(.105+.25*j/30),.159*m.cos(j*.628),1.66+.159*m.sin(j*.628)) for j in range(31)]
            line(coil,.037,steel)
        angle_up=(8-frame)*m.pi/13
        ca,sa=m.cos(angle_up),m.sin(angle_up)
        def tip(y,z,x=0): return p(x,y*ca-z*sa,1.66+y*sa+z*ca)
        bar(tip(0,0),tip(.85,0),.184,.198,iron)
        pipe(tip(.52,0),tip(.68,0),.157,brass)
        line([tip(.75,0),tip(.95,-.02,-.26),tip(1.22,-.15,-.36),tip(1.46,-.25,-.25),
              tip(1.59,-.27),tip(1.54,-.22,.25),tip(1.37,-.074,.38),tip(1.21,.06,.37)],.116,yellow)
        pipe(tip(1.21,.06,.37),tip(1.08,.24,.29),.114,steel,top=.042)
        name=d+str(frame)
        cast(name,(-s*.75+1.58,-c*.75+.39))
        render(name,6,(-s*.75,-c*.75-1.0))

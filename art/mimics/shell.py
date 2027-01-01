"""blender -b -t 3 --python-exit-code 1 -P art/mimics/shell.py -- OUT

Factorio supplies the chest in the world. Render only its undercarriage
there; the angled inventory and research views need their own 3D shell.
"""
import json
import sys
from pathlib import Path
from mathutils import Vector

sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from research_rig import model, scene, paint, brass, cream, slate, render
from model import b, out, m, start, box, drum, pipe, steel, black, iron, copper, red, green, worn

case=worn('Oxidised plate',(.088,.073,.072))
edge=worn('Burnished corners',(.20,.164,.16))
lid=worn('Cold rolled lid',(.095,.064,.11))
rib=worn('Polished corrugation',(.55,.437,.602))
handle=worn('Tarnished pull',(.61,.49,.21))
for metal in (case,edge,lid,rib,handle):
    nodes=metal.node_tree.nodes
    nodes['Principled BSDF'].inputs['Metallic'].default_value=.73
    nodes['Principled BSDF'].inputs['Roughness'].default_value=.36
    nodes['Color Ramp'].color_ramp.elements[0].position=.27


def terminal():
    box((-.08,0,.033),(.73,.78,.065),black)
    box((-.08,0,.077),(.60,.62,.045),iron)
    for i in range(-2,3):
        box((-.08,i*.108,.11),(.43,.055,.04),slate)
    for sign in (-1,1):
        x=-.08+sign*.299
        box((x,0,.12),(.092,.86,.103),steel)
        for end in (-1,1):
            box((x,end*.339,.164),(.15,.16,.13),paint)
            drum(x,end*.339,.23,.024,.038,black,sides=6)
        pipe((-.1,sign*.385,.06),(.37,sign*.385,.06),.039,iron)
        pipe((.37,sign*.385,.06),(.37,-.07,.06),.042,copper)
    box((.365,-.16,.114),(.213,.533,.19),black)
    for y,material in ((-.02,red),(-.26,green)):
        drum(.34,y,.195,.054,.106,steel,sides=8)
        drum(.34,y,.249,.072,.089,material)
        drum(.34,y,.321,.023,.042,cream,sides=6)


def strongbox(x,y,z):
    # One deep skirt conceals the linkage. The front folds continue into
    # the pressed lid, with a single drop handle between the centre folds.
    box((x,y,z+.312),(.864,.537,.613),case)
    box((x,y,z+.036),(.905,.59,.072),edge)
    box((x,y,z+.606),(.92,.599,.048),black)
    box((x,y,z+.658),(.905,.59,.065),lid)
    for sign in (-1,1):
        box((x+sign*.423,y,z+.346),(.072,.61,.692),edge)
        box((x+sign*.425,y,z+.689),(.074,.607,.071),rib)
        box((x,y+sign*.277,z+.684),(.868,.046,.062),lid)
        for h in (.06,.55):
            u=x+sign*.422
            pipe((u,y-.303,z+h),(u,y-.317,z+h),.018,steel,8)
        for i in (-1,0,1):
            box((x+sign*.434,y+i*.154,z+.32),(.03,.065,.49),edge)
    for i in range(-2,3):
        u=x+i*.145
        box((u,y,z+.694),(.084,.51,.077),rib)
        box((u,y-.27,z+.302),(.069,.038,.498 if i else .306),case)
    box((x,y-.303,z+.648),(.876,.038,.046),steel)
    box((x,y-.307,z+.472),(.203,.032,.169),black)
    for side in (-1,1):
        u=x+side*.073
        pipe((u,y-.32,z+.514),(u,y-.355,z+.423),.017,handle,8)
        pipe((u,y-.304,z+.514),(u,y-.34,z+.514),.026,edge,8)
    pipe((x-.075,y-.355,z+.423),(x+.075,y-.355,z+.423),.023,handle,10)


def step(t):
    # One cycle spans .96 tiles. Counter-travel at ground speed while
    # planted; roll back through the air with zero world speed at contact.
    stance=6/16
    if t<stance: return .96*(stance/2-t),0
    u=(t-stance)/(1-stance)
    return .96*(stance/2-t+u*u*(3-2*u)),.174*m.sin(m.pi*u)**2


def mimic(rise,phase=None,heading=0,*,icon=False):
    x=0
    z=.06+rise*.424
    y=0 if icon else -.09
    if icon: strongbox(x,y,z)
    # Three banks of telescoping struts. Stagger the strokes across the
    # front lip and between banks, without reversing time through a turn.
    for row in (-1,0,1):
        for col in range(6):
            u=col-2.5
            stride,lift=step((phase+col/16+row*.26)%1) if phase is not None else (0,0)
            hip=Vector((u*.153,y+row*.215,z+.038))
            foot=Vector((u*(.144+.044*rise)+stride*m.sin(heading),
                         y+row*(.185+.275*rise)+stride*m.cos(heading),.044+.104*(1-rise)+lift))
            knee=hip.lerp(foot,.51)+Vector((u*.009,-.045*rise-.29*lift,.15*lift))
            pipe(hip,knee,.055,iron,8,top=.045)
            pipe(knee,foot,.038,steel,8,top=.032)
            pipe(knee.lerp(foot,.28),knee,.051,paint,8,top=.055)
            box(foot,(.10,.127,.067),black)
            box(foot+Vector((0,-.013,.036)),(.093,.116,.048),brass if row==-1 else edge)


def pose(name,draw,save=False):
    start(name);draw()
    # Project each solid onto the floor, independent of the chest's height.
    b.context.view_layer.update()
    shapes=[]
    for obj in model.root.children:
        points=[]
        for vertex in obj.data.vertices:
            x,y,z=obj.matrix_world @ vertex.co
            points.append((round(192+128*(x+.72*z)),round(192+128*(-y/m.sqrt(2)+.32*z))))
        shapes.append(points)
    (out/(name+'.json')).write_text(json.dumps(shapes))
    scene.render.filepath=str(out/(name+'.png'))
    if save: b.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
    b.ops.render.render(write_still=True)
    for obj in [*model.root.children,model.root]: b.data.objects.remove(obj,do_unlink=True)


# Show the walking mechanism in profile for research. Keep the lid bare
# and leave the docking hardware to the separate bay illustration.
for name in ('bay-icon','mimic-icon','research'):
    start(name);model.root.scale.y=1
    if name=='bay-icon': terminal()
    else: mimic(1,.58,m.pi/2,icon=True)
    model.root.rotation_euler.z=.52 if name=='research' else -.41
    scene.cycles.samples=16
    render(name,.94 if name=='research' else .83 if name=='mimic-icon' else .89,
           .635 if name=='research' else .59 if name=='mimic-icon' else .11,
           2.23 if name=='research' else 2.08 if name=='mimic-icon' else 1.48)
scene.camera.rotation_euler.x=m.pi/4
scene.camera.location=(0,-50,50)
scene.camera.data.ortho_scale=3
scene.render.resolution_x=scene.render.resolution_y=384
scene.cycles.samples=6
scene.render.use_persistent_data=True
pose('bay',terminal,True)
for i in range(13): pose('lift-'+str(i),lambda: mimic(i/12),i in (0,12))
for direction in range(8):
    for frame in range(16):
        pose(f'walk-{direction}-{frame}',lambda: mimic(1,frame/16,direction*m.pi/4),
             direction==2 and frame==5)

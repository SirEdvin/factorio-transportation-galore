"""blender -b -t 1 --python-exit-code 1 -P art/flumes/model.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
import model as kit
from model import start, box, drum, pipe, worn, m, iron, black, steel, yellow, copper, red, green

wood = worn('Oil soaked oak', (.55, .25, .055))
wood.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = .03
rail = worn('Oiled steel', (.18, .133, .103))
bright = worn('Scuffed nickel', (.69, .64, .67))
brass = worn('Latch brass', (.87, .51, .12))
blue = worn('Blued ribs', (.245, .21, .26))
scene = kit.s
scene.world.color = (.13,.117,.127)
sun = kit.b.context.object
sun.rotation_euler = (.87,0,-1.95)
sun.data.energy = 4.8
kit.b.ops.object.light_add(type='AREA',location=(-1.5,1.5,3))
strip = kit.b.context.object
strip.rotation_euler = (-strip.location).to_track_quat('-Z','Y').to_euler()
strip.data.shape = 'RECTANGLE'
strip.data.size, strip.data.size_y, strip.data.energy = 4,.8,48
for mat in (steel,bright,blue,rail,iron,brass):
    nodes = mat.node_tree.nodes
    shader = nodes['Principled BSDF']
    shader.inputs['Metallic'].default_value = .68
    shader.inputs['Roughness'].default_value = .34
    bump = nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = .22
    bump.inputs['Distance'].default_value = .018
    noise = nodes.get('Noise Texture')
    noise.inputs['Scale'].default_value = 5
    mat.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height'])
    mat.node_tree.links.new(bump.outputs[0],shader.inputs['Normal'])
scene.cycles.samples = 22
scene.camera.data.ortho_scale = 2
scene.render.resolution_x = scene.render.resolution_y = 128


def render(role, frame=None):
    # Turn under the fixed light, before the brigade rig's depth correction.
    root = kit.root
    kit.b.ops.object.empty_add()
    swivel = kit.b.context.object
    for obj in root.children:
        obj.parent = swivel
    swivel.parent = root
    if not frame:
        kit.b.ops.wm.save_as_mainfile(filepath=str(kit.out / (role+'.blend')), copy=True)
    for i in range(1 if frame is None else 4):
        swivel.rotation_euler.z = -i*m.pi/2
        name = role if frame is None else f'{role}-{i}-{frame}'
        scene.render.filepath = str(kit.out / (name+'.png'))
        kit.b.ops.render.render(write_still=True)
    if role=='steel-crate':
        swivel.rotation_euler.z = m.radians(24)
        scene.render.filepath = str(kit.out / 'steel-crate-icon.png')
        kit.b.ops.render.render(write_still=True)
    for obj in [*swivel.children, swivel, root]:
        kit.b.data.objects.remove(obj, do_unlink=True)


# Painted into the bed at packing time, not a marker above the water.
start('flow-paint')
paint = worn('Traffic yellow', (.86,.51,.002))
ramp = paint.node_tree.nodes.get('Color Ramp').color_ramp
ramp.elements[0].color = (.69,.35,.001,1)
paint.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value = .02
for mat,w,tip,heel,z in [(black,.218,.14,-.035,0),(paint,.184,.104,.005,.005)]:
    outline = [(-w,tip-.114),(0,tip),(w,tip-.114),(w,heel-.114),(0,heel),(-w,heel-.114)]
    mesh = kit.b.data.meshes.new(mat.name)
    mesh.from_pydata([(x,y,z) for x,y in outline],[],[(5,4,3,2,1,0)])
    obj = kit.b.data.objects.new(mat.name,mesh)
    scene.collection.objects.link(obj)
    obj.parent = kit.root
    mesh.materials.append(mat)
scene.view_settings.look = 'None'
scene.view_settings.view_transform = 'Standard'
render('flow-paint')
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'

# Park the blade against the closed bank while both outlets are exposed.
start('parked-sluice')
box((-.39,0,.048),(.21,.98,.12),iron)
box((-.39,0,.117),(.16,.76,.045),yellow)
for y in (-.12,.12):
    box((-.39,y,.143),(.17,.067,.028),rail)
for y,mat in ((.27,red),(-.27,green)):
    drum(-.39,y,.135,.064,.106,steel)
    drum(-.39,y,.199,.055,.073,mat)
drum(.365,.337,.01,.095,.138,rail)
drum(.365,.337,.105,.047,.085,steel,sides=6)
render('parked-sluice')
if 'paint-only' in sys.argv:
    sys.exit(0)


def elbow(r,a,z):
    return .5-r*m.cos(a),.5-r*m.sin(a),z


start('elbow-bed')
# Form the bend from one casting: rectangular slats fan apart at the outer rail.
box((0,0,-.044),(1.06,1.06,.12),iron)
for i in range(1,4):
    a=i*m.pi/8
    box(elbow(.5,a,.016),(.76,.013,.008),rail,a)
render('elbow-bed')

start('elbow')
# Corner gusset, with a raised outside lip and a recessed fastener.
box((-.32,-.32,.042),(.36,.36,.086),rail)
for x,y in ((-.465,-.24),(-.24,-.465)):
    box((x,y,.084),(.07 if x<y else .52,.52 if x<y else .07,.062),iron)
drum(-.345,-.345,.083,.045,.099,blue)
drum(-.345,-.345,.128,.043,.058,steel,sides=6)
for r,sgn in ((.067,1),(.933,-1)):
    for radius,z,width,mat in [(r,.065,.09,black),(r,.104,.065,rail),(r+.09*sgn,.105,.018,iron)]:
        for i in range(18):
            a=i*m.pi/36
            pipe(elbow(radius,a-.006,z),elbow(radius,a+m.pi/36+.006,z),width,mat)
for a in (.28,.7854,1.29):
    box(elbow(.923,a,.16),(.155,.105,.06),rail,a)
    drum(*elbow(.923,a,.19),.026,.036,steel,sides=6)
render('elbow')

start('crate')
box((0,0,.043), (.78,.59,.086), rail)
for i in range(4):
    box((0,(i-1.5)*.117,.19), (.68,.11,.21), wood)
for sign in (-1,1):
    x = sign*.36
    y = sign*.261
    box((x,0,.204), (.074,.59,.38), rail)
    box((0,y,.204), (.7,.066,.38), rail)
    for i in range(-2,3):
        box((i*.122,sign*.293,.212), (.083,.044,.284), blue)
    box((x,0,.408), (.085,.6,.072), bright)
    box((0,y,.406), (.71,.083,.061), steel)
    for end in (-1,1):
        box((x,end*.263,.237), (.104,.118,.461), blue)
        box((x,end*.263,.439), (.114,.142,.08), bright)
        drum(x,end*.263,.479,.021,.029,rail,sides=6)
    box((0,sign*.304,.301), (.173,.047,.155), black)
    box((0,sign*.343,.27), (.164,.047,.056), brass)
    for end in (-1,1):
        pipe((end*.073,y,.362),(end*.073,sign*.344,.27),.02,bright)
render('crate')

start('bed')
box((0,0,-.055), (1.03,1.03,.095), black)
for i in range(-2,3):
    box((0,i*.197,.005), (.98,.19,.021), iron)
render('bed')
start('rim')
box((-.407,0,.045), (.186,1.06,.087), black)
box((-.429,0,.069), (.131,1.06,.095), rail)
pipe((-.433,-.54,.114),(-.433,.54,.114),.062,rail)
box((-.348,0,.112), (.034,1.05,.049), iron)
for y in (.31,.375):
    pipe((-.434,y-.026,.114),(-.434,y+.026,.114),.086,iron)
box((-.411,.344,.171), (.17,.112,.066), rail)
drum(-.415,.344,.197,.025,.039,steel,sides=6)
render('rim')

# Bank mechanism faces the chosen neighbor, independently of downstream.
for role in ('scoop','rollers'):
    for frame in range(8):
        start(role)
        t = frame*m.tau/8
        stroke = (1-m.cos(t))/2
        box((0,.43,.09),(.84,.24,.18),black)
        for sign in (-1,1):
            x=.356*sign
            box((x,.45,.17),(.112,.48,.22),rail)
            for y in (.29,.60):
                drum(x,y,.28,.05,.05,bright,sides=6)
        if role=='scoop':
            pipe((-.29,.54,.24),(.29,.54,.24),.135,copper)
            for sign in (-1,1):
                x=.235*sign
                drum(x,.49,.28,.113,.111,blue)
                drum(x,.49,.39,.04,.063,bright,sides=6)
                pipe((x,.49,.32),(x*.8,.32-.23*stroke,.29+.16*stroke),.063,steel)
            y=.33-.23*stroke
            z=.23+.16*stroke
            box((0,y,z),(.53,.19,.16),brass)
            for x in (-.185,0,.185):
                box((x,y-.095,z-.046),(.091,.123,.16),yellow)
        else:
            for y in (.25,.44,.63):
                pipe((-.3,y,.224),(.3,y,.224),.101,iron)
                for i in range(4):
                    a=i*m.pi/2+t/4
                    v,w=y+.093*m.sin(a),.224+.093*m.cos(a)
                    pipe((-.29,v,w),(.29,v,w),.031,bright)
            for sign in (-1,1):
                box((sign*.36,.44,.33),(.088,.222,.081),brass)
        render(role,frame)

for role in ('pump','advanced-pump','loader','collector','sluice','entrance','exit'):
    for frame in range(1 if role in ('entrance','exit') else 8):
        start(role)
        t = frame*m.pi/4
        if role == 'pump':
            pipe((-.54,0,.214),(0,0,.214),.203,rail)
            pipe((-.5,0,.214),(-.425,0,.214),.245,steel)
            for z,h,r,mat in ((.01,.14,.475,black),(.14,.211,.428,iron),(.351,.068,.47,rail),(.419,.041,.405,steel),(.46,.018,.349,black)):
                drum(0,0,z,h,r,mat,sides=28)
            for i in range(8):
                a = (i+.5)*m.tau/8
                drum(.432*m.cos(a),.432*m.sin(a),.415,.049,.043,bright,sides=6)
            for i in range(5):
                a = t/5 + i*m.tau/5
                box((.19*m.cos(a),.19*m.sin(a),.519),(.274,.093,.083),brass,a+.49)
            drum(0,0,.54,.074,.112,rail)
            drum(0,0,.614,.044,.074,bright,sides=6)
            for y in (-.33,.33):
                pipe((.27,y,.14),(.42,y,.14),.116,steel)
            for i in range(11):
                y=(i-5)*.064
                z=.164+.181*m.cos(y*4.8)
                pipe((.419,y-.042,z),(.419,y+.042,z),.11 if i%2 else .117,copper if i%2 else rail)
        elif role == 'advanced-pump':
            # Two opposed plungers driven by a single walking beam.
            kit.root.scale.z=.78
            pipe((-.54,0,.2),(-.28,0,.2),.192,rail)
            pipe((-.51,0,.2),(-.426,0,.2),.239,steel)
            box((0,0,.114),(.87,.64,.19),rail)
            pipe((-.34,0,.25),(.34,0,.25),.138,copper)
            pipe((0,-.4,.225),(0,.385,.225),.157,iron)
            for sign in (-1,1):
                x = sign*.245
                for z,h,r,mat in ((.035,.119,.237,black),(.154,.085,.23,steel),
                                  (.239,.222,.207,iron),(.461,.062,.224,brass),(.523,.036,.158,rail)):
                    drum(x,0,z,h,r,mat,sides=24)
                for y in (-.17,.17):
                    pipe((x,y,.185),(x,y,.49),.039,bright)
                    drum(x,y,.491,.049,.048,steel,sides=6)
                pipe((x,.36,.19),(x,.15,.272),.085,copper)
                pipe((x,-.18,.27),(x,-.36,.27),.106,rail)
                drum(x,-.35,.19,.15,.112,steel,sides=8)
                drum(x,-.35,.34,.036,.073,rail,sides=6)
                height=.794+sign*.156*m.cos(t)
                drum(x,0,.54,height-.54,.108,bright)
                box((x,0,height),(.273,.268,.122),yellow)
                pipe((x,-.174,height),(x,.157,height),.069,rail)
                pipe((x,-.186,height),(x,-.159,height),.046,steel,sides=6)
                pipe((0,-.13,.794),(x,-.13,height),.056,brass)
            pipe((0,-.26,.27),(0,-.14,.794),.069,blue)
            pipe((-.25,.36,.19),(.25,.36,.19),.084,copper)
            pipe((0,-.198,.794),(0,.186,.794),.083,iron)
            pipe((0,-.233,.794),(0,-.198,.794),.064,bright,sides=6)
        elif role == 'sluice':
            box((-.387,0,.13),(.23,.885,.26),iron)
            pipe((-.39,-.43,.28),(-.39,.43,.28),.125,rail)
            for y,mat in ((.23,red),(-.23,green)):
                drum(-.36,y,.28,.147,.117,steel)
                drum(-.36,y,.427,.084,.081,mat)
            pipe((-.36,.23,.27),(.38,.38,.085),.063,copper)
            drum(.345,.345,.015,.31,.173,black)
            drum(.345,.345,.325,.098,.166,rail)
            a = m.pi/2*frame/7
            def paddle(d,z,length,width,height,mat):
                box((.345-d*m.cos(a),.345-d*m.sin(a),z), (length,width,height),mat,a)
            paddle(.371,.182,.742,.211,.29,rail)
            paddle(.371,.359,.742,.186,.094,yellow)
            for d in (.23,.43,.63):
                paddle(d,.411,.071,.19,.041,iron)
            paddle(.729,.335,.085,.212,.174,bright)
            drum(.345,.345,.423,.058,.131,steel)
            drum(.345,.345,.481,.064,.08,rail,sides=6)
        elif role in ('entrance','exit'):
            sign = 1 if role=='entrance' else -1
            for i in range(5):
                y = sign*(.073+i*.092)
                pipe((0,y-.06,.04),(0,y+.06,.04),.453-.013*i,iron if i%2 else rail)
            pipe((0,0,.04),(0,sign*.087,.04),.469,brass if sign==1 else steel)
            pipe((0,0,.04),(0,-sign*.02,.04),.394,black)
            for x in (-.41,.41):
                box((x,sign*.25,.116),(.148,.5,.23),rail)
                drum(x,sign*.09,.235,.04,.055,steel,sides=6)
        else:
            lift = (1-m.cos(t))*.5
            for sign in (-1,1):
                x = sign*.403
                box((x,0,.134),(.238,.94,.266),rail)
                box((x,0,.269),(.265,.87,.086),blue)
                for y in (-.34,.34):
                    drum(x,y,.292,.112,.121,iron)
                    drum(x,y,.404,.051,.081,bright,sides=6)
                    drum(x,y,.455,.009,.039,rail,sides=6)
                if role=='loader':
                    grip = sign*(.264-.139*lift)
                    pipe((x,-.26,.322),(x,.215,.385),.117,copper)
                    for y in (-.19,-.12,-.05,.02,.09):
                        pipe((x,y,.357+y*.13),(x,y+.023,.36+y*.13),.128,rail)
                    pipe((x,.215,.398),(grip,-.11,.397+.17*lift),.092,bright)
                    box((grip,-.11,.343+.17*lift),(.152,.437,.212),brass,sign*.22)
                    drum(x,.215,.373,.129,.114,rail)
                    drum(x,.215,.502,.041,.065,steel,sides=6)
                else:
                    pipe((x,-.29,.343),(x,.29,.343),.152,iron)
                    for i in range(5):
                        a = (i+t/m.tau)*m.tau/5
                        p = x+.148*m.cos(a)
                        z = .343+.148*m.sin(a)
                        pipe((p,-.24,z),(p,.24,z),.047,bright)
                    for y in (-.245,.245):
                        pipe((x,y-.032,.343),(x,y+.032,.343),.169,rail)
                    box((sign*.29,.305,.292+.246*lift),(.283,.15,.197),blue)
                    box((sign*.214,.305,.385+.246*lift),(.112,.16,.051),brass)
        render(role,frame)

start('steel-crate')
# A pressed well between two rolled, banded flotation tubes.
box((0,0,.108),(.645,.54,.19),iron)
box((0,0,.209),(.59,.51,.04),blue)
for i in range(-2,3):
    box((i*.104,0,.24),(.054,.46,.036),steel)
for sign in (-1,1):
    y = sign*.238
    box((0,y,.205),(.595,.076,.343),blue)
    box((0,y,.38),(.567,.09,.061),bright)
    for i in (-1,0,1):
        box((i*.165,sign*.282,.204),(.077,.058,.32),steel)
    x = sign*.309
    pipe((x,-.245,.244),(x,.245,.244),.132,steel)
    for end in (-1,1):
        pipe((x,end*.234,.244),(x,end*.306,.244),.137,iron,top=.083)
        pipe((x,end*.306,.244),(x,end*.32,.244),.057,brass,sides=8)
        pipe((x,end*.104,.244),(x,end*.18,.244),.148,rail)
        pipe((x,end*.11,.244),(x,end*.162,.244),.151,yellow)
        box((sign*.226,end*.237,.372),(.092,.122,.106),iron)
        drum(sign*.226,end*.237,.425,.026,.032,bright,sides=6)
    box((0,sign*.305,.192),(.123,.038,.102),black)
    pipe((-.077,sign*.337,.203),(.077,sign*.337,.203),.024,brass)
scene.cycles.samples = 48
scene.render.resolution_x = scene.render.resolution_y = 384
render('steel-crate')

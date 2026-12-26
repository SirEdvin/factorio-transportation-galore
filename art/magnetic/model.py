"""Blender 4. Paired induction runners, transfer saddle and open skimmer."""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
import model as kit
from model import b, s, m, start, box, drum, pipe, worn, iron, black, steel, copper, red, green

ceramic = worn('Porcelain', (.83, .78, .61))
blue = worn('Petrol enamel', (.042, .175, .21))
orange = worn('Safety orange', (1, .245, .009))
rail = worn('Brushed runner', (.245, .26, .26))
bronze = worn('Windings', (.76, .226, .041))
porcelain = worn('Vitreous steel', (.62, .68, .69))
stator = worn('Anodised stator', (.038, .112, .155))
glass = worn('Induction strip', (.016, .49, .63))
for mat in (porcelain,stator,glass,orange,rail):
    ramp = next(n.color_ramp for n in mat.node_tree.nodes if n.type=='VALTORGB')
    ramp.elements[0].position, ramp.elements[1].position = .245, .39
    mat.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .33
lamp = glass.node_tree.nodes['Principled BSDF']
lamp.inputs['Emission Color'].default_value = (.014,.55,.72,1)
lamp.inputs['Emission Strength'].default_value = .62
s.cycles.samples = 10
s.objects['Sun'].rotation_euler = (.68, 0, m.pi*1.25)
s.world.color = (.33, .36, .42)
s.render.image_settings.color_mode = 'RGBA'


def export(size=2, fixed=False):
    root = kit.root
    name = root.name
    # Turn the mechanism beneath the projection, not the finished sprite and sunlight.
    b.ops.object.empty_add()
    base = b.context.object
    base.scale.y = m.sqrt(2)
    root.scale.y = 1
    root.parent = base
    s.camera.data.ortho_scale = size
    s.render.resolution_x = s.render.resolution_y = 128*size
    if not fixed:
        b.ops.mesh.primitive_plane_add(size=24)
        floor = b.context.object
        floor.is_shadow_catcher = True
    s.render.filepath = '//'+name+'-0.png'
    b.ops.wm.save_as_mainfile(filepath=str(kit.out / (name+'.blend')), compress=True)
    for i in range(1 if fixed else 4):
        root.rotation_euler.z = -m.pi*i/2
        s.render.filepath = str(kit.out / f'{name}-{i}.png')
        b.ops.render.render(write_still=True)
    for obj in [*root.children, root, base]:
        b.data.objects.remove(obj, do_unlink=True)
    if not fixed:
        b.data.objects.remove(floor, do_unlink=True)


def stud(x, y, z, r=.041):
    drum(x,y,z,.025,r*1.35,black)
    drum(x,y,z+.024,.036,r,steel,sides=6)


def hose(points, r, mat=black):
    for a,z in zip(points,points[1:]):
        pipe(a,z,r,mat)


def fairing(sections, mat):
    # Cross sections along the spine: station, half-beam, keel and crown.
    verts,faces=[],[(0,1,2,3)]
    for y,w,lo,hi in sections:
        n=len(verts)
        verts.extend([(-w,y,lo),(w,y,lo),(.84*w,y,hi),(-.84*w,y,hi)])
        if n:
            for j in range(4):
                k=(j+1)%4
                faces.append((n-4+k,n-4+j,n+j,n+k))
    faces.append((n+3,n+2,n+1,n))
    mesh=b.data.meshes.new('Formed skin')
    mesh.from_pydata(verts,[],faces)
    obj=b.data.objects.new('Fairing',mesh)
    s.collection.objects.link(obj)
    b.context.view_layer.objects.active=obj
    kit.finish(mat,.036)


start('shell')
fairing([(-.94,.27,.09,.19),(-.79,.49,.032,.205),(.21,.49,.032,.205),
         (.58,.34,.058,.17),(.77,.125,.095,.134)],black)
fairing([(.135,.49,.15,.385),(.34,.453,.15,.38),(.634,.297,.12,.246),(.791,.118,.098,.152)],porcelain)
fairing([(.178,.341,.353,.406),(.334,.307,.33,.406),(.527,.15,.262,.315)],stator)
box((0,.554,.277),(.26,.061,.048),glass)
box((0,-.235,.209),(.75,.828,.042),iron)
for i in range(-2,3):
    box((0,i*.128-.219,.236),(.64,.054,.032),rail)
for k in (-1,1):
    box((k*.41,-.251,.245),(.17,.99,.161),orange)
    box((k*.429,-.188,.347),(.102,.678,.057),ceramic)
    box((k*.326,-.763,.259),(.265,.303,.233),porcelain,k*.19)
    box((k*.315,-.814,.391),(.199,.069,.043),orange)
    box((k*.314,-.67,.389),(.183,.082,.046),black)
    stud(k*.398,.149,.369)
box((0,-.626,.272),(.671,.115,.129),orange)
box((0,-.765,.204),(.306,.144,.082),stator)
export(fixed=True)

start('station')
# The sending fork sits on the left looking out. Opposite it is a flared catch with rollers.
for k in (-1,1):
    box((k*.95,.02,.114),(.98,2.77,.225),iron)
    box((k,.99,.14),(.8,1.02,.194),black)
    for j in (-1,1):
        x = k+j*.196
        box((x,.972,.251),(.157,1.055,.084),stator)
        box((x,1.006,.296),(.061,1.01,.026),glass)
        if k<0:
            box((k+j*.381,.93,.307),(.191,.912,.266),stator)
            box((k+j*.377,.88,.439),(.166,.746,.126),porcelain)
            box((k+j*.361,1.285,.377),(.171,.182,.129),glass)
            stud(k+j*.377,.815,.508)
        else:
            box((k+j*.35,1.023,.285),(.172,.809,.19),iron,-j*.22)
            for i in range(3):
                x,y = k+j*(.293+i*.072),.766+i*.265
                drum(x,y,.345,.162,.126,rail)
                drum(x,y,.504,.039,.096,ceramic)
                stud(x,y,.537)
    # Rear capacitor stack with a ceramic bushing and a heavy lead to the ring.
    x,y = k*1.035,-.934
    for z,h,r,mat in ((.21,.57,.405,stator),(.31,.075,.424,rail),(.71,.055,.414,glass),
                      (.769,.128,.401,steel),(.899,.07,.29,iron),(.97,.104,.161,black)):
        drum(x,y,z,h,r,mat,sides=24)
    for i in range(3):
        drum(x,y,1.055+i*.075,.051,.131,ceramic)
    hose([(x,y,1.265),(k*.915,-.818,1.31),(k*.721,-.72,.954),(k*.61,-.56,.723)],.049,copper)
    hose([(x,-1.23,.86),(k*.78,-1.37,.78),(k*.488,-1.26,.58),(k*.28,-1.15,.59)],.056)
    box((k*1.276,.005,.292),(.315,.893,.34),blue)
    for j in range(5):
        box((k*1.276,.13*j-.26,.47),(.237,.064,.083),rail)
for z,h,r,mat in ((.02,.315,1.196,iron),(.33,.096,1.156,rail),(.424,.14,1.096,black),
                  (.56,.049,1.014,copper),(.609,.042,.938,steel),(.65,.038,.86,iron),(.688,.02,.782,black)):
    drum(0,0,z,h,r,mat,sides=48)
for i in range(12):
    a = m.pi*i/6
    x,y = 1.013*m.cos(a),1.013*m.sin(a)
    box((x,y,.588),(.3,.501,.167),stator,a)
    stud(x,y,.677,.049)
for i in range(-3,4):
    pipe((i*.177,-.508,.702),(i*.177,.508,.702),.07,rail)
for k in (-1,1):
    box((k*.646,0,.737),(.214,1.382,.161),porcelain)
    box((k*.563,0,.821),(.067,.979,.04),glass)
    for j in (-1,1):
        box((k*.59,j*.618,.809),(.273,.187,.17),orange)
        stud(k*.59,j*.618,.9,.047)
        box((j*.292,k*.854,.687),(.537,.197,.133),steel)
        box((j*.292,k*.837,.761),(.454,.061,.028),stator)
box((0,-1.23,.343),(1.224,.463,.558),iron)
for x,mat in ((-.2,red),(.2,green)):
    for z in (.61,.72,.83):
        drum(x,-1.2,z,.088,.128,ceramic)
    drum(x,-1.2,.917,.11,.094,mat)
export(5)

# A brake coil closes two laminated shoes over the trailing windings.
start('shoes')
for k in (-1,1):
    box((k*.34,-.325,.15),(.321,.49,.262),black)
    for y in (-.448,-.287):
        drum(k*.34,y,.279,.057,.161,rail)
        drum(k*.34,y,.336,.064,.124,ceramic)
        drum(k*.34,y,.4,.036,.078,iron)
    box((k*.34,-.174,.357),(.32,.097,.164),orange)
export(fixed=True)

N,E,S,W,NE,NW,SW,SE = (0,1),(1,0),(0,-1),(-1,0),(1,1),(-1,1),(-1,-1),(1,-1)
for name, ends in {'rail':[S,N], 'diagonal':[SW,NE], 'left':[S,W], 'right':[S,E],
                   'arc-left':[S,NW], 'arc-right':[S,NE], 'join-left':[SW,N], 'join-right':[SE,N],
                   'crossing':[S,N,W,E], 'branch':[S,N,E], 'merge':[S,N,W], 'coil':[S,N]}.items():
    start(name)
    # The ground stays visible between runners. Only the anchor bridges the gap.
    box((0,0,.027),(.719,.107,.068),iron,m.atan2(-ends[0][0],ends[0][1]))
    for port,(x,y) in enumerate(ends):
        a = m.atan2(-x,y)
        length = m.hypot(x,y)*.5
        for k in (-1,1):
            for side,z,w,h,mat in ((.211,.057,.204,.085,black),(.209,.112,.166,.081,stator),
                                    (.267,.157,.056,.046,steel),(.173,.156,.064,.029,glass)):
                box((x*.25+k*side*m.cos(a),y*.25+k*side*m.sin(a),z),(w,length+.021,h),mat,a)
            # Stepped ferrules neck down towards each outgoing socket.
            if port==1 or (name=='branch' and port==2) or (name=='crossing' and port==3):
                for t,w,h,mat in ((.315,.224,.132,iron),(.38,.194,.093,bronze),(.454,.134,.076,ceramic)):
                    side = .201 if name!='coil' else .16
                    box((x*t+k*side*m.cos(a),y*t+k*side*m.sin(a),.21),(w,h,.09),mat,a)
    if name=='coil':
        for k in (-1,1):
            box((k*.341,0,.119),(.295,.974,.201),stator)
            for i in range(5):
                box((k*.341,-.273+i*.133,.209),(.22,.094,.12+i*.031),bronze)
            box((k*.445,0,.252),(.094,.873,.238),steel)
            for y in (-.416,.416):
                box((k*.341,y,.236),(.29,.133,.244),porcelain)
                stud(k*.341,y,.361,.042)
    elif name not in ('rail','diagonal'):
        drum(0,0,.116,.074,.319,iron)
        drum(0,0,.19,.024,.241,glass)
        drum(0,0,.214,.051,.179,stator,sides=12)
        stud(0,0,.265,.071)
    export()

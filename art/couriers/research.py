"""blender -b -t 2 --python-exit-code 1 -P art/couriers/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, scene, render, brass, cream, slate, paint
from model import b, box, drum, pipe, start, worn, m, iron, black, steel, copper, finish


def hoop(x, y, z, radius, gauge, mat):
    b.ops.mesh.primitive_torus_add(location=(x,y,z), major_radius=radius, minor_radius=gauge,
                                  major_segments=32, minor_segments=8)
    finish(mat, 0)


def pin(x,y,z,r):
    drum(x,y,z,.055,r,black)
    drum(x,y,z+.04,.05,r*.81,steel,sides=8)
    drum(x,y,z+.085,.012,r*.41,iron,sides=6)


def scarab(direction):
    start('Courier | articulated brass scarab')
    model.root.scale.y = 1.0
    a = m.pi / 2 * direction
    c, s = m.cos(a), m.sin(a)
    def p(x, y, z):
        return x*c+y*s, y*c-x*s, z
    z = .219
    box(p(0,.06,z),(.47,.76,.16),iron,-a)
    for side in (-1, 1):
        for i in (-1, 0, 1):
            hip = p(.18*side, i*.19, z+.04)
            knee = p((.492-.09*abs(i))*side, i*.399, z+.118+.05*(i==0))
            foot = p((.805-.262*abs(i))*side, i*.708+.025*side, .042)
            pipe(hip,knee,.089,slate,8,top=.061)
            pipe(knee,foot,.067,steel,8,top=.031)
            pipe(knee,tuple(.5*(f+k) for f,k in zip(foot,knee)),.076,iron,8)
            drum(*knee,.05,.089,paint,sides=8)
            pin(*knee,.064)
            pipe(tuple(.49*f+.51*k for f,k in zip(foot,knee)),
                 tuple(.61*f+.39*k for f,k in zip(foot,knee)),.078,copper,12)
            pipe(knee,tuple(.66*f+.34*k for f,k in zip(foot,knee)),.069,brass,8,top=.052)
            box(foot,(.141,.18,.103),black,-a)
            drum(*foot,.065,.060,slate,sides=8)
            drum(foot[0],foot[1],foot[2]+.062,.018,.036,steel,sides=6)
        tip = p(side*.275,.653,z+.095)
        pipe(p(side*.108,.32,z+.107),tip,.036,brass)
        drum(*tip,.075,.054,copper,sides=8)
        box(p(side*.177,.3,z+.09),(.177,.324,.173),paint,-a+side*.24)
        drum(*p(side*.155,.427,z+.145),.09,.078,black)
        drum(*p(side*.155,.427,z+.23),.034,.055,cream)
    drum(*p(0,.235,z),.175,.213,iron)
    for i in range(3): box(p(0,.245+.068*i,z+.193),(.214,.032,.055),brass,-a)
    # Flared basket with exposed vertical ribs.
    bx,by,_ = p(0,-.218,0)
    drum(bx,by,z,.23,.265,slate,top=.37,sides=12)
    hoop(bx,by,z+.08,.303,.028,copper)
    drum(bx,by,z+.23,.035,.34,black)
    hoop(bx,by,z+.26,.35,.035,paint)
    hoop(bx,by,z+.276,.314,.014,cream)
    for i in range(8):
        t = m.tau*i/8
        pipe((bx+.267*m.cos(t),by+.267*m.sin(t),z+.025),
             (bx+.35*m.cos(t),by+.35*m.sin(t),z+.281),.029,steel)
    # Uneven stack of rolled plate in the open well.
    metal = worn('Cold rolled iron', (.61,.74,.85))
    for i,angle in enumerate([-.22,-.11,-.18,.015]):
        box((bx+.012*(i%2),by,.48+i*.059),(.446,.328,.054),metal,angle)
        if i<3: box((bx,by,.512+i*.059),(.411,.305,.012),iron,angle)
    for i in range(10):
        t=m.tau*(i+.5)/10
        drum(bx+.35*m.cos(t),by+.35*m.sin(t),.48,.02,.018,cream,sides=8)
    # Winding key rises from a ratcheted socket in front of the well.
    x,y,_=p(-.086,.16,0)
    drum(x,y,.385,.145,.116,brass,sides=12)
    hoop(x,y,.50,.102,.018,black)
    drum(x,y,.507,.333,.053,steel,sides=8)
    drum(x,y,.633,.335,.064,brass,sides=8)
    hoop(x,y,.655,.070,.013,cream)
    for sign in (-1,1):
        b.ops.mesh.primitive_torus_add(location=(x+sign*.146,y,1.055),major_radius=.125,
              minor_radius=.039,major_segments=40,minor_segments=10,rotation=(1.03,0,0))
        finish(brass,0)
    box((x,y,.96),(.123,.089,.128),brass)
    pipe((x,y-.048,.957),(x,y-.065,.957),.033,iron,8)


def basket_foot():
    drum(0,0,.02,.14,.394,iron,sides=12)
    drum(0,0,.075,.045,.416,copper,sides=12)
    drum(0,0,.14,.095,.47,brass,sides=16)
    drum(0,0,.22,.07,.45,black,sides=16)
    hoop(0,0,.23,.455,.027,cream)
    for i in range(12):
        a = i*m.tau/12
        x,y = m.cos(a),m.sin(a)
        box((x*.38,y*.38,.076),(.15,.115,.125),slate,a)
        yield x,y


def plates(count):
    plate = worn('Blue steel',(.51,.68,.82))
    plate.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color = (.113,.128,.139,1)
    for i in range(count):
        width = .59+.034*min(i,6)
        a = [.09,-.08,.18,-.045][i%4]
        box((.022*(-1)**i,0,.303+i*.091),(width,width*.82,.073),plate,a)
        if i<count-1: box((0,0,.348+i*.091),(width*.95,width*.76,.022),iron,a)


def basket():
    start('Courier | removable flared pannier')
    model.root.scale.y = 1
    model.root.rotation_euler.z = -.31
    # Quick-release socket below the brass cage.
    for x,y in basket_foot():
        pipe((x*.445,y*.445,.2),(x*.636,y*.636,.845),.056,brass,8,top=.073)
        pipe((x*.598,y*.598,.732),(x*.647,y*.647,.898),.080,paint,8)
        pipe((x*.697,y*.697,.826),(x*.743,y*.743,.826),.036,steel,8)
    for z,r in [(.344,.488),(.56,.55),(.78,.62)]:
        hoop(0,0,z,r,.03,copper)
    hoop(0,0,.81,.637,.067,iron)
    hoop(0,0,.856,.646,.06,brass)
    hoop(0,0,.894,.62,.021,cream)
    # Cold rolled sheets visible both above and through the cage.
    plates(9)
    # Bail pivots clear of the rim, with a replaceable dark grip.
    for sign in (-1,1):
        def side(x,y,z): return sign*x,y,z
        pipe(side(.61,0,.786),side(.815,0,.786),.163,slate,12)
        pipe(side(.801,0,.786),side(.853,0,.786),.121,brass,12)
        pipe(side(.848,0,.786),side(.88,0,.786),.068,steel,6)
        path = [side(.745,0,.80),side(.745,.15,1.31),side(.624,.21,1.485),side(.34,.24,1.51)]
        for a,bp in zip(path,path[1:]): pipe(a,bp,.064,brass,12)
        for pt in path[1:-1]:
            b.ops.mesh.primitive_uv_sphere_add(radius=.066,location=pt)
            finish(brass,0)
        pipe(side(.298,.24,1.51),side(.396,.24,1.51),.112,copper,12)
    pipe((-.325,.24,1.51),(.325,.24,1.51),.115,iron,16)
    for i in range(-3,4):
        pipe((i*.081-.027,.24,1.51),(i*.081+.027,.24,1.51),.122,slate,16)


def deep_basket():
    start('Courier | double-depth basket')
    model.root.scale.y = 1
    model.root.rotation_euler.z = -.27
    # The same foot carries a second course of ribs above the joint ring.
    for x,y in basket_foot():
        pipe((x*.445,y*.445,.2),(x*.605,y*.605,.757),.056,brass,8,top=.073)
        pipe((x*.605,y*.605,.757),(x*.643,y*.643,1.30),.064,paint,8)
        for r,z in [(.626,.735),(.668,1.28)]:
            pipe((x*r,y*r,z),(x*(r+.09),y*(r+.09),z),.056,iron,8)
            pipe((x*(r+.081),y*(r+.081),z),(x*(r+.113),y*(r+.113),z),.038,cream,6)
    for z,r in [(.4,.51),(.575,.558),(.932,.616),(1.102,.625)]:
        hoop(0,0,z,r,.03,copper)
    for z,r in [(.735,.608),(1.28,.65)]:
        hoop(0,0,z,r,.088,slate)
        hoop(0,0,z-.061,r,.052,brass)
        hoop(0,0,z+.065,r,.050,paint)
        hoop(0,0,z+.098,r-.008,.021,cream)
    # One uninterrupted stack, clamped in a deep well.
    plates(15)
    # Two short lifting ears leave the open top accessible to a loader.
    for sign in (-1,1):
        def side(x,y,z): return sign*x,y,z
        box(side(.711,0,1.016),(.113,.25,.71),iron)
        box(side(.776,0,1.016),(.054,.14,.65),steel)
        for z in (.735,1.28):
            pipe(side(.66,0,z),side(.825,0,z),.137,slate,12)
            pipe(side(.812,0,z),side(.867,0,z),.102,brass,12)
            pipe(side(.862,0,z),side(.899,0,z),.062,steel,6)
        for y in (-.177,.177):
            pipe(side(.739,y,1.285),side(1.042,y,1.619),.066,brass,12)
            pipe(side(.741,y,1.15),side(.84,y,1.41),.047,iron,8)
            pipe(side(1.042,y-.058,1.619),side(1.042,y+.058,1.619),.093,paint,12)
        pipe(side(1.042,-.13,1.619),side(1.042,.13,1.619),.084,black,16)
        for i in (-1,0,1):
            pipe(side(1.042,i*.077-.021,1.619),side(1.042,i*.077+.021,1.619),.091,slate,16)


def axle(x,z,y1,y2,r,mat,sides=16):
    pipe((x,y1,z),(x,y2,z),r,mat,sides)


def wheel(x,z,y,r,gauge,mat):
    b.ops.mesh.primitive_torus_add(location=(x,y,z),rotation=(m.pi/2,0,0),
          major_radius=r,minor_radius=gauge,major_segments=64,minor_segments=12)
    finish(mat,0)


def winding_drive():
    start('Courier | single crank winding drive')
    model.root.scale.y = 1
    model.root.rotation_euler.z = .19
    model.root.scale.x = -1
    # Exposed crank on the front face of the flywheel.
    x,z = -.395,1.076
    wheel(x,z,.068,.58,.104,iron)
    wheel(x,z,.105,.631,.048,steel)
    wheel(x,z,-.014,.592,.054,brass)
    wheel(x,z,-.047,.564,.023,cream)
    for i in range(5):
        a = i*m.tau/5+.47
        dx,dz=m.cos(a),m.sin(a)
        pipe((x,.035,z),(x+.565*dx,.035,z+.565*dz),.094,paint,8,top=.054)
        axle(x+.578*dx,z+.578*dz,-.031,-.088,.032,slate,6)
    wheel(x,z,.016,.487,.018,copper)
    axle(x,z,.327,-.058,.191,slate,12)
    axle(x,z,-.052,-.111,.16,copper,16)
    axle(x,z,-.11,-.158,.115,steel,8)
    axle(x,z,-.15,-.17,.064,iron,6)
    # Offset link to the ratcheting collar.
    cx,cz=x+.322,z+.164
    axle(cx,cz,.04,-.178,.127,iron)
    pipe((cx,-.137,cz),(.68,-.137,.994),.088,steel,8)
    for px,pz in [(cx,cz),(.68,.994)]:
        axle(px,pz,-.095,-.216,.124,paint,12)
        axle(px,pz,-.215,-.251,.078,iron,8)
        axle(px,pz,-.248,-.268,.042,cream,6)
    # Two jaws descend over the courier key.
    x=.625
    box((.124,.251,1.054),(1.135,.19,.175),slate)
    drum(x,.046,.855,.465,.186,iron,sides=12)
    for i in range(10):
        a=i*m.tau/10
        box((x+.167*m.cos(a),.046+.167*m.sin(a),1.167),(.063,.058,.206),copper,a)
    drum(x,.046,1.265,.08,.23,brass,sides=12)
    drum(x,.046,1.34,.075,.132,steel,sides=6)
    drum(x,.046,.766,.205,.317,paint,sides=12)
    hoop(x,.046,.772,.308,.038,steel)
    hoop(x,.046,.93,.307,.026,black)
    for sign in (-1,1):
        p=x+sign*.243
        box((p,.035,.681),(.13,.18,.312),slate)
        axle(p,.727,-.05,-.105,.056,steel,6)
        box((p,-.014,.562),(.158,.245,.097),steel)
        axle(p,.651,-.06,-.098,.023,copper,8)
    for sign in (-1,1):
        b.ops.mesh.primitive_torus_add(location=(x+sign*.193,-.084,.405),major_radius=.167,
              minor_radius=.053,major_segments=40,minor_segments=10,rotation=(1.24,0,0))
        finish(brass,0)
    drum(x,-.084,-.006,.403,.076,brass,sides=10)
    box((x,-.084,.30),(.17,.134,.125),paint)
    drum(x,-.084,-.06,.132,.146,slate,sides=8)
    hoop(x,-.084,.066,.132,.021,cream)


def twin_drive():
    start('Courier | twin crank winding drive')
    model.root.scale.y = 1
    model.root.rotation_euler.z = -.26
    box((0,.259,1.51),(1.6,.186,.24),slate)
    # Opposed crank pins and two steel links share the drive collar.
    for sign in (-1,1):
        x,z=sign*.696,1.56
        wheel(x,z,.076,.519,.102,iron)
        wheel(x,z,.11,.566,.054,steel)
        wheel(x,z,-.014,.528,.068,brass)
        wheel(x,z,-.063,.506,.022,cream)
        for i in range(5):
            a = i*m.tau/5+.32+.12*sign
            dx,dz=sign*m.cos(a),m.sin(a)
            pipe((x,.035,z),(x+.52*dx,.035,z+.52*dz),.082,paint,8,top=.043)
            axle(x+.527*dx,z+.527*dz,-.046,-.091,.033,slate,6)
        wheel(x,z,.025,.434,.02,copper)
        axle(x,z,.337,-.072,.162,slate,12)
        axle(x,z,-.052,-.118,.137,copper,16)
        axle(x,z,-.117,-.158,.096,steel,8)
        axle(x,z,-.151,-.181,.065,iron,6)
        cx,cz=x-sign*.202,z-.218
        tx,tz=sign*.213,.971
        axle(cx,cz,.04,-.214,.118,iron)
        pipe((cx,-.171,cz),(tx,-.171,tz),.10,steel,8)
        pipe((cx,-.256,cz),(tx,-.256,tz),.025,slate,8)
        for px,pz in [(cx,cz),(tx,tz)]:
            axle(px,pz,-.095,-.236,.129,paint,12)
            axle(px,pz,-.23,-.27,.082,iron,8)
            axle(px,pz,-.269,-.292,.049,cream,6)
    drum(0,.026,.964,.624,.211,slate,sides=12)
    for i in range(10):
        a=i*m.tau/10
        box((.197*m.cos(a),.026+.197*m.sin(a),1.21),(.063,.067,.335),copper,a)
    drum(0,.026,1.326,.071,.232,steel,sides=12)
    drum(0,.026,1.427,.125,.139,brass,sides=6)
    drum(0,.026,.767,.27,.374,paint,sides=12)
    hoop(0,.026,.782,.363,.04,steel)
    hoop(0,.026,1.016,.356,.033,black)
    # Jaws engage the same two-loop key as the first drive.
    for sign in (-1,1):
        p=sign*.291
        box((p,.035,.681),(.151,.19,.334),slate)
        axle(p,.706,-.053,-.117,.063,steel,6)
        box((p,-.014,.562),(.175,.245,.097),steel)
        b.ops.mesh.primitive_torus_add(location=(sign*.225,-.084,.358),major_radius=.197,
              minor_radius=.066,major_segments=40,minor_segments=10,rotation=(1.24,0,0))
        finish(brass,0)
    drum(0,-.084,-.116,.481,.091,brass,sides=10)
    box((0,-.084,.252),(.203,.151,.152),paint)
    drum(0,-.084,-.186,.151,.171,slate,sides=8)
    hoop(0,-.084,-.047,.159,.024,cream)


blue = worn('Tempered strip',(.30,.49,.665))
blue.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color = (.048,.075,.094,1)


def spring_barrel(phase=0):
    # The ratchet and inner arbor stay visible behind the blued ribbon.
    drum(0,0,-.116,.143,.795,iron,sides=48)
    drum(0,0,.002,.081,.838,brass,sides=48)
    for i in range(20):
        a=i*m.tau/20+phase
        box((.84*m.cos(a),.84*m.sin(a),.016),(.173,.121,.113),paint,a)
    drum(0,0,.08,.062,.784,black,sides=48)
    hoop(0,0,.108,.781,.029,copper)
    drum(0,0,.11,.327,.171,brass,sides=16)
    hoop(0,0,.431,.15,.024,cream)
    box((0,0,.484),(.188,.188,.161),iron,.27)
    box((0,0,.571),(.119,.119,.022),steel,.27)
    box((0,0,.585),(.099,.024,.016),iron,.27)
    verts,faces=[],[(0,1,2,3)]
    for i in range(241):
        t=i/240
        a=-.664+(t-1)*m.tau*2.7
        x,y=m.cos(a),m.sin(a)
        r=.139+.616*t
        n=len(verts)
        for radius,z in [(r-.047,.15),(r+.047,.15),(r+.047,.407),(r-.047,.407)]:
            verts.append((radius*x,radius*y,z))
        if n:
            for j in range(4):
                k=(j+1)%4
                faces.append((n-4+k,n-4+j,n+j,n+k))
    faces.append((n+3,n+2,n+1,n))
    mesh=b.data.meshes.new('Rolled spring strip')
    mesh.from_pydata(verts,[],faces)
    obj=b.data.objects.new('Mainspring',mesh)
    scene.collection.objects.link(obj)
    b.context.view_layer.objects.active=obj
    finish(blue,.013)
    obj.data.materials.append(steel)
    for i in range(3,len(faces)-1,4): mesh.polygons[i].material_index=1
    return a, r, x, y


def mainspring():
    start('Courier | open spring barrel')
    model.root.scale.y = 1
    model.root.rotation_euler.z = .38
    a,r,x,y=spring_barrel()
    def tab(u,v,h): return r*x-u*y+v*x,r*y+u*x+v*y,h
    box(tab(.403,0,.278),(.846,.094,.257),blue,a+m.pi/2)
    box(tab(.413,0,.401),(.84,.087,.015),steel,a+m.pi/2)
    box(tab(.608,0,.276),(.171,.106,.279),copper,a)
    box(tab(.806,0,.258),(.333,.402,.36),slate,a)
    box(tab(.83,0,.369),(.391,.227,.232),brass,a)
    for v in [-.116,.116]: pin(*tab(.83,v,.468),.052)
    drum(*tab(1.049,0,.196),.19,.176,paint,sides=12)
    drum(*tab(1.049,0,.384),.014,.102,black,sides=12)
    drum(*tab(1.049,0,.397),.049,.066,steel,sides=6)
    hoop(*tab(1.049,0,.391),.118,.021,cream)


def paired_springs():
    start('Courier | coupled spring barrels')
    model.root.scale.y = 1
    model.root.rotation_euler.z = .79
    # Two meshing ratchets share the same bridge, one half a tooth out of phase.
    box((0,0,-.139),(1.86,1.31,.184),iron)
    for side in (-1,1):
        y=.764*side
        box((0,y,-.106),(1.736,.246,.21),copper)
        box((0,y,.098),(.447,.275,.384),slate)
        box((0,y,.32),(.615,.309,.115),brass)
        for x in (-.185,.185): pin(x,y,.364,.088)
    for side in (-1,1):
        frame=set(model.root.children)
        a,r,x,y=spring_barrel(0 if side==-1 else m.pi/20)
        box((r*x,r*y,.284),(.242,.189,.359),brass,a)
        pin(r*x,r*y,.448,.081)
        for obj in set(model.root.children)-frame:
            obj.location.x=side*(.886+obj.location.x)
            obj.scale.x*=side
            obj.rotation_euler.z*=side


scarab(1.245)
render('clockwork-couriers', .837, .247, 2.09)
basket()
render('basket-1', 1.075, .725, 2.56)
deep_basket()
render('basket-2', 1.055, .88, 2.92)
winding_drive()
render('winding-1', 1.229, .86, 2.74)
twin_drive()
render('winding-2', 1.24, 1.03, 3.35)
mainspring()
render('range-1', .548, .398, 3.18)
paired_springs()
render('range-2', .539, .265, 3.85)
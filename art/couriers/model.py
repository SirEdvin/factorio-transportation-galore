"""blender -b -t 1 --python-exit-code 1 -P art/couriers/model.py -- OUT"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
part = sys.argv.pop() if sys.argv[-1] in ('beetle','station','crane','jump','exits') else 'all'
from model import b, box, drum, pipe, start, render, worn, m, iron, black, steel, copper, yellow, finish, out

# Warm castings, pale rubbed contact edges, small areas of surviving paint.
paint = worn('Chipped ochre', (.85,.36,.027))
brass = worn('Rubbing brass', (.67,.345,.098))
cream = worn('Nickel', (.91,.82,.65))
slate = worn('Parkerized steel', (.175,.165,.141))
scene = b.context.scene
scene.world.color = (.235,.203,.18)
sun = next(obj for obj in scene.objects if obj.type=='LIGHT')
sun.rotation_euler = (.96,0,-1.31)
sun.data.energy = 5.3
scene.cycles.samples = 24
scene.render.resolution_percentage = 150
for mat in (paint,brass,cream,slate,iron,steel,copper,black):
    nodes = mat.node_tree.nodes
    noise = nodes.get('Noise Texture')
    ramp = nodes.get('Color Ramp').color_ramp
    ramp.elements[0].position,ramp.elements[1].position = .395,.53
    ramp.elements[0].color = (.037,.014,.006,1)
    noise.inputs['Scale'].default_value = 7
    noise.inputs['Detail'].default_value = 3
    bump = nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = .23
    bump.inputs['Distance'].default_value = .012
    link = mat.node_tree.links.new
    link(noise.outputs['Fac'],bump.inputs['Height'])
    link(bump.outputs['Normal'],nodes['Principled BSDF'].inputs['Normal'])
b.context.preferences.filepaths.save_version = 0


def frame(name):
    assert not (out/(name+'.png')).exists(), 'Render to a fresh directory'
    size = 3 if name.startswith('unloader-') else 2
    shift = -.25 if size==3 else 0
    if name.endswith('-0') or name.startswith('roller-'):
        scene.camera.data.ortho_scale = size
        scene.camera.location = (0,-50-shift/m.sqrt(2),50-shift/m.sqrt(2))
        scene.render.resolution_x = scene.render.resolution_y = 64*size
        b.ops.wm.save_as_mainfile(filepath=str(out / ((name if name.startswith('roller-') else name[:-2])+'.blend')), compress=True)
    render(name, size, (0,shift))


def hoop(x, y, z, radius, gauge, mat):
    b.ops.mesh.primitive_torus_add(location=(x,y,z), major_radius=radius, minor_radius=gauge,
                                  major_segments=32, minor_segments=8)
    finish(mat, 0)


def pin(x,y,z,r):
    drum(x,y,z,.055,r,black)
    drum(x,y,z+.04,.05,r*.81,steel,sides=8)
    drum(x,y,z+.085,.012,r*.41,iron,sides=6)


def scarab(direction, walk=0, fold=0, flight=0):
    start('Scarab')
    a = m.pi / 2 * direction
    c, s = m.cos(a), m.sin(a)
    def p(x, y, z):
        return x*c+y*s, y*c-x*s, z
    tuck = max(0, fold)
    z = .205 - .15*tuck + .026*m.sin(2*walk)
    box(p(0,.06,z),(.47,.76,.16),iron,-a)
    for side in (-1, 1):
        for i in (-1, 0, 1):
            # Alternating tripods. Plant through half a tile, lift on return.
            u = (walk/m.tau + .5*(i + (side == 1))) % 1
            stride = (.25-u if u<.5 else -.25*m.cos(m.tau*(u-.5))) * (1-tuck)
            lift = max(0,-m.sin(u*m.tau)) * (1-tuck)
            stretch = fold if i == 1 else tuck
            hip = p(.18*side, i*.19, z+.04)
            knee = p((.412-.20*stretch+.053*lift)*side, i*.31+.41*stride, z+.145+.065*lift-.11*tuck)
            foot = p((.655-.39*stretch-.158*abs(i))*side, i*(.425-.19*stretch)+stride, .036+.152*lift)
            if flight:
                # Pull the feet back under the rim; the basket stays level.
                knee = p((.49-.08*abs(i))*side,i*.31-.08,z+.23)
                foot = p((.47-.06*abs(i))*side,i*.32-.21,z+.085)
            pipe(hip,knee,.089,slate,8,top=.061)
            pipe(knee,foot,.067,steel,8,top=.031)
            pipe(knee,tuple(.5*(f+k) for f,k in zip(foot,knee)),.076,iron,8)
            drum(*knee,.05,.089,paint,sides=8)
            pin(*knee,.052)
            box(foot,(.08,.129,.072),black,-a)
        tip = p(side*.275,.585-.22*tuck,z+.095)
        pipe(p(side*.108,.32,z+.107),tip,.028,steel)
        drum(*tip,.05,.04,copper)
        box(p(side*.177,.3,z+.09),(.12,.29,.135),paint,-a+side*.24)
        drum(*p(side*.143,.394,z+.13),.07,.05,cream)
    drum(*p(0,.235,z),.175,.213,iron)
    for i in range(3): box(p(0,.245+.068*i,z+.193),(.214,.032,.055),slate,-a)
    # The dark well stays clear for the live item sprite.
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
    # A rotating butterfly key, broadside at rest.
    kx,ky,_ = p(0,.135,0)
    drum(kx,ky,z+.14,.29,.055,steel)
    drum(kx,ky,z+.21,.106,.133,brass,sides=8)
    hoop(kx,ky,z+.311,.095,.021,black)
    for sign in (-1,1):
        def point(j):
            u = sign*(.139+.104*m.cos(j*m.tau/12))
            # Compensate for the ground-plane stretch on the raised key.
            return (kx+u*m.cos(walk/2),ky+u*m.sin(walk/2)/m.sqrt(2),z+.443+.094*m.sin(j*m.tau/12))
        for j in range(12):
            pipe(point(j),point(j+1),.034,brass,8)


def ease(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)


def crane(j):
    start('Receiving crane')
    # Split legs straddle the right rail. The jib is stayed from the mast cap.
    for y in (-.34,.29):
        pipe((.415,y,.23),(.47,0,1.04),.084,slate,8,top=.063)
        drum(.415,y,.22,.112,.104,brass,sides=8)
    drum(.47,0,.81,.76,.099,iron,sides=8)
    for z in (.86,1.03,1.43): hoop(.47,0,z,.101,.027,paint)
    pipe((.47,0,1.48),(.34,0,1.94),.062,paint,8)
    for y in (-.049,.049):
        pipe((.34,y,1.94),(-.658,y,1.56),.021,steel,8)
        pipe((.34,y,1.94),(.678,y,1.55),.028,iron,8)
    box((0,0,1.535),(1.428,.128,.112),yellow)
    box((0,0,1.47),(1.45,.154,.038),slate)
    for i in range(3): box((.615,0,1.22+i*.099),(.21,.226,.098),slate)
    for x,z,r in [(.34,1.94,.069),(-.656,1.54,.064),(.47,1.524,.128)]:
        pipe((x,.084,z),(x,-.099,z),r,iron,12)
        pipe((x,-.098,z),(x,-.129,z),r*.62,brass,8)
        pipe((x,-.122,z),(x,-.145,z),r*.33,steel,6)
    # Screen-space load path (tiles) shared with display.tool. Keep the rig vertical.
    x = -.49*(1-ease(j/5)+ease((j-13)/5))
    h = .645-.305*ease((j-4)/4)+.305*ease((j-10)/4)-.37*ease((j-17)/3)+.37*ease((j-21)/3)
    grip = ease((j-7)/3)-ease((j-19)/3)
    z = h*m.sqrt(2)
    box((x,0,1.453),(.228,.185,.126),iron)
    for side in (-1,1):
        px=x+side*.063
        pipe((px,-.067,1.515),(px,-.119,1.515),.053,steel,10)
        pipe((px,0,1.44),(x+side*.041,0,z+.257),.024,black,8)
        pipe((px,-.018,1.44),(x+side*.041,-.018,z+.257),.011,steel,8)
    box((x,0,z+.254),(.235,.139,.111),yellow)
    for side in (-1,1):
        elbow=(x+side*(.316-.129*grip),0,z+.112)
        toe=(x+side*(.329-.207*grip),0,z-.133)
        pipe((x+.073*side,0,z+.24),elbow,.046,brass,8)
        pipe(elbow,toe,.047,steel,8,top=.03)
        pipe(toe,(toe[0]-.071*side,0,toe[2]+.012),.032,iron,8)
        pipe(elbow,(elbow[0],-.058,elbow[2]),.055,iron,10)
    frame(f'unloader-{j}')


if part in ('all','jump'):
    for d in range(4):
        scarab(d, flight=1)
        frame(f'jump{d}-0')
    if part=='jump': sys.exit(0)

if part not in ('beetle','exits'):
    for j in range(24): crane(j)
if part=='crane': sys.exit(0)

for d in range(0 if part in ('station','exits') else 4):
    for j in range(16):
        scarab(d,walk=j*m.tau/16)
        frame(f'walk{d}-{j}')
    for j, bend in enumerate((0,-.24,-.36,.12,.43,.78,.95,1)):
        scarab(d,fold=bend)
        frame(f'fold{d}-{j}')

# Flush rotary cam with a slotted tongue pointing out of the detent.
for d in range(0 if part in ('station','exits') else 4):
    start('Turn stop')
    a = d*m.pi/2
    def turn(x,y):
        return x*m.cos(a)+y*m.sin(a),y*m.cos(a)-x*m.sin(a)
    drum(0,0,.005,.037,.287,iron,sides=8)
    hoop(0,0,.048,.215,.035,slate)
    box((*turn(0,.14),.085),(.192,.48,.074),slate,-a)
    box((*turn(0,.32),.127),(.19,.084,.025),copper,-a)
    drum(0,0,.115,.052,.098,steel,sides=6)
    for sign in (-1,1):
        drum(*turn(.225*sign,-.084),.043,.044,.042,slate,sides=6)
    frame(f'arrow-{d}')

if part=='beetle': sys.exit(0)

start('Crossing frogs')
for a in (0,m.pi/2):
    for side in (-1,1):
        box((side*.094*m.cos(a),side*.094*m.sin(a),.04),(.082,.83,.078),iron,a)
        box((side*.094*m.cos(a),side*.094*m.sin(a),.081),(.035,.77,.019),steel,a)
drum(0,0,.075,.026,.186,black,sides=8)
drum(0,0,.101,.027,.13,slate,sides=8)
for i in (-1,1):
    for j in (-1,1):
        drum(i*.282,j*.282,.015,.048,.066,iron,sides=6)
        drum(i*.282,j*.282,.063,.029,.035,copper,sides=6)
frame('junction-0')

def ram(fixed, rod, r):
    mid = tuple(.45*x+.55*y for x,y in zip(fixed,rod))
    pipe(fixed,rod,.54*r,cream)
    pipe(fixed,mid,r,iron,sides=10)
    drum(*fixed,.06,r,brass,sides=8)


# The two cheeks narrow around the last roller on the outgoing edge.
for d in range(4):
    start('Tapered departure rollers')
    a = d*m.pi/2
    def at(x,y,z):
        return x*m.cos(a)+y*m.sin(a),y*m.cos(a)-x*m.sin(a),z
    for y,half,r,metal in ((.365,.244,.056,black),(.447,.176,.041,steel),(.524,.107,.041,cream)):
        pipe(at(-half,y,.06),at(half,y,.06),r,metal)
    for hand in (-1,1):
        box(at(hand*.279,.336,.073),(.141,.157,.126),iron,-a)
        box(at(hand*.171,.44,.093),(.154,.36,.13),black,hand*.79-a)
        box(at(hand*.171,.44,.167),(.106,.35,.059),yellow,hand*.79-a)
        drum(*at(hand*.278,.332,.194),.033,.05,iron,sides=8)
        drum(*at(hand*.278,.332,.222),.018,.032,cream,sides=6)
    frame(f'roller-{d}')

for role in ('dock','burner','electric'):
    start(role)
    box((0,0,.066),(.955,.93,.125),black)
    for side in (-1,1):
        box((side*.403,0,.112),(.189,.95,.18),slate)
        box((0,side*.381,.113),(.64,.142,.133),iron)
        for end in (-1,1):
            box((.409*side,end*.387,.192),(.225,.204,.155),iron)
            pin(.415*side,end*.393,.234,.064)
        for k in range(3): box((side*.425,.103*k-.19,.212),(.146,.051,.056),slate)
    if role=='dock':
        # A sunken roller bed below the articulated service heads.
        for i in range(-2,3):
            y=i*.124
            pipe((-.325,y,.119),(.325,y,.119),.052,steel if i%2 else slate)
        for side in (-1,1):
            pipe((side*.29,-.36,.205),(side*.29,.36,.205),.033,steel)
            drum(.37*side,.267,.18,.249,.116,iron,sides=8)
            hoop(.37*side,.267,.4,.102,.018,brass)
            pin(.37*side,.267,.421,.075)
        for i in range(4): box((-.18+i*.12,-.382,.19),(.072,.115,.029),brass,-.27)
    else:
        drum(-.304,0,.11,.285,.215,iron,sides=12)
        drum(.12,.008,.09,.19,.342,black)
        hoop(.12,.008,.253,.322,.032,slate)
        box((.124,-.348,.203),(.281,.235,.243),iron)
        for x in (-.02,.261): pipe((x,-.47,.31),(x,-.217,.31),.033,brass)
        drum(.425,.265,.174,.35,.117,slate,sides=8)
        hoop(.425,.265,.454,.11,.022,copper)
        if role=='burner':
            drum(-.32,.176,.29,.519,.139,slate,top=.096)
            hoop(-.32,.176,.784,.113,.032,steel)
            drum(-.32,.176,.806,.01,.09,black)
            for h in (.415,.55): hoop(-.32,.176,h,.139,.026,copper)
            box((-.323,-.217,.273),(.325,.348,.365),iron)
            for k in range(4): box((-.32,-.33+.084*k,.46),(.255,.046,.048),slate)
            pipe((-.282,-.376,.315),(-.038,-.376,.26),.046,steel)
        else:
            for k in range(5): hoop(-.29,0,.29+.078*k,.163,.044,copper)
            drum(-.29,0,.63,.057,.176,slate,sides=8)
            for i in (-1,1):
                drum(-.295,.29*i,.11,.33,.079,cream)
                drum(-.295,.29*i,.44,.066,.059,iron)
    frame(role+'-0')

if part=='exits': sys.exit(0)

for j in range(24):
    a = j*m.tau/24
    start('Flywheel and connecting rod')
    x,y = .12,.008
    hoop(x,y,.324,.275,.047,iron)
    hoop(x,y,.362,.28,.022,steel)
    for i in range(4):
        t = a+i*m.tau/4
        pipe((x,y,.33),(x+.276*m.cos(t),y+.276*m.sin(t),.33),.04,brass)
    drum(x-.23*m.cos(a),y-.23*m.sin(a),.35,.043,.066,paint,sides=8)
    drum(x,y,.3,.091,.092,steel,sides=6)
    crank = (x+.127*m.cos(a),y+.127*m.sin(a),.393)
    slide = (x,crank[1]-m.sqrt(.326**2-(crank[0]-x)**2),.393)
    box(slide,(.162,.125,.082),brass)
    pipe(crank,slide,.047,steel)
    pin(*crank,.067)
    frame(f'wheel-{j}')


def linkage(side,x,y,z,reach):
    # Shoulder, rocker, sliding piston and offset return linkage share pivots.
    axle=(side*.408,.265,.492)
    elbow=(side*(.57-.272*reach),.023+.19*reach,.655+.099*reach)
    wrist=(x,y,z)
    pipe(axle,elbow,.094,slate,8,top=.074)
    pipe(elbow,wrist,.067,iron,8)
    ram((side*.508,-.295,.193),elbow,.066)
    pipe((elbow[0],elbow[1]-.06,elbow[2]+.038),(x,y-.06,z+.038),.025,steel)
    for pivot in [axle,elbow,wrist]: pin(*pivot,.083)


for j in range(48):
    start('Ratcheting spindle')
    u=min(j,48-j)
    h=ease(u/10)
    spin=2*m.tau*ease((j-10)/28)
    x,y=.501*(1-h),-.188+.248*h
    z=.54+.42*ease(u/7)-.209*ease((u-7)/5)+.028*m.sin(spin*3)
    linkage(1,x,y,z,h)
    drum(x,y,z-.235,.285,.098,slate,sides=10)
    drum(x,y,z-.122,.102,.173,paint,sides=8)
    hoop(x,y,z-.116,.162,.024,steel)
    for sign in (-1,1):
        r=sign*(.155+.04*(1-h))
        box((x+r*m.cos(spin),y+r*m.sin(spin),z-.172),(.076,.105,.195),steel,spin)
        drum(x+r*m.cos(spin),y+r*m.sin(spin),z-.07,.084,.041,iron,sides=6)
    box((x,y,z+.08),(.30,.063,.042),brass,spin)
    frame(f'chuck-{j}')

for j in range(24):
    start('loader')
    h=ease((j-2)/8)-ease((j-15)/8)
    lift=ease(j/6)-ease((j-18)/6)
    tip=ease((j-8)/5)-ease((j-14)/6)
    x,y,z=.306*h-.468,-.155+.178*h,.294+.424*lift-.13*tip
    linkage(-1,x,y+.136,z+.027,h)
    angle=1.12*tip
    def panel(pos,size,mat):
        dx,dy,dz=pos
        center=(x+dx*m.cos(angle)+dz*m.sin(angle),y+dy,z+dz*m.cos(angle)-dx*m.sin(angle))
        box(center,size,mat).rotation_euler.y=angle
    panel((0,0,0),(.322,.391,.083),iron)
    panel((-.142,0,.081),(.068,.409,.205),paint)
    for d in (-1,1): panel((0,d*.185,.056),(.304,.047,.131),brass)
    for i in range(-1,2): panel((.115,i*.103,.044),(.257,.054,.052),steel)
    frame(f'loader-{j}')

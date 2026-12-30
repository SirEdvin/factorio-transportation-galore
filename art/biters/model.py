"""Blender hardware layers. The engine provides the living bodies and machines."""
import sys
from pathlib import Path
from mathutils import Matrix
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'brigade'))
import model
from model import b, s, out, m, start, render, box, drum, pipe, worn, steel, black, iron, copper, yellow, red, green

b.context.preferences.filepaths.save_version=0
s.cycles.samples=10
olive=worn('Enamel / lichen',(.38,.47,.088))
bone=worn('Enamel / cream',(.91,.82,.55))
raw=worn('Resin / honey',(.98,.34,.028))
feed=worn('Press cake',(.66,.8,.084))
strap=worn('Webbing',(.115,.055,.029))


def joint(x,y,z,r):
    drum(x,y,z-.045,.09,r,black)
    drum(x,y,z+.045,.055,r*.83,steel)
    drum(x,y,z+.1,.036,r*.42,iron,sides=6)


def hose(points,r=.032,mat=black):
    for a,c in zip(points,points[1:]):pipe(a,c,r,mat,10)


def case(x,y,z):
    box((x,y,z),(.68,.55,.31),raw)
    box((x,y,z+.16),(.72,.58,.055),yellow)
    for i in (-1,1):
        box((x+i*.185,y,z+.012),(.087,.607,.392),strap)
        box((x+i*.185,y-.185,z+.224),(.105,.103,.044),steel)
    box((x,y,z+.199),(.35,.38,.025),bone)


def cinch(direction):
    # Wrap the two bands down the flanks, under the swivelling tray.
    a=direction*m.pi/8
    def point(x,y,z):
        return (x*m.cos(a)+y*m.sin(a),y*m.cos(a)-x*m.sin(a),z)
    for side in (-1,1):
        for y in (-.285,.285):
            hose([point(x*side,y,z) for x,z in [(0,.02),(.23,-.025),(.38,-.24),(.42,-.57)]],.066,strap)
            pipe(point(side*.38,y,-.24),point(side*.39,y,-.32),.077,steel,8)
        pipe(point(side*.42,-.34,-.57),point(side*.42,.34,-.57),.071,olive,10)
        for y in (-.285,.285):joint(*point(side*.42,y,-.56),.067)
    drum(0,0,-.17,.21,.365,iron,sides=12,top=.41)
    drum(0,0,.03,.067,.41,copper,sides=12)


def tray(role,t):
    loaded=role in ('haul','spent')
    z=.025 if role in ('tired','spent') else .095
    box((0,0,z),(.83,.64,.105),black)
    box((0,0,z+.055),(.72,.55,.052),iron)
    for side in (-1,1):
        x=side*.39
        box((x,0,z+.08),(.092,.69,.19),olive)
        for y in (-.27,.27):joint(x,y,z+.13,.061)
        # Spring plungers compress without moving the cargo or its label.
        lift=.045*m.sin(t)*side
        pipe((x,.16,z+.13),(x,-.06+lift,z+.13),.046,steel)
        pipe((x,-.19,z+.13),(x,-.05+lift,z+.13),.056,yellow if loaded else copper)
    if loaded:case(0,0,z+.237)


def tack(role):
    z=.04 if role=='wreck' else .14
    for side in (-1,1):
        x=side*.39
        box((x,-.022,z),(.153,.73,.147),olive,.39 if role in ('broken','wreck') and side==1 else 0)
        for y in (-.26,.21):
            pipe((x,y,z),(0,y,z+.08),.049,strap,10)
            joint(x,y,z+.07,.087)
    if role=='wreck':
        for i in range(4):box((-.32+i*.17,.03,.06),(.115,.89,.1),iron,.11*i)
        box((.15,-.35,.15),(.37,.27,.15),yellow,-.53)


def contacts(x):
    for side,cap in ((-1,red),(1,green)):
        a=x*side
        drum(a,.48,0,.49,.088,iron)
        for i in range(3):drum(a,.48,.43+i*.072,.044,.095,bone)
        drum(a,.48,.62,.08,.063,cap)
        pipe((a,.48,.27),(a*.76,.17,.11),.056,iron)


def shutter(q):
    # Split the incubation lock to expose the dark exit between the respirators.
    box((0,-1.126,.18),(.94,.58,.31),black)
    for side in (-1,1):
        x=side*(.21+.34*q)
        box((x,-1.143,.38),(.4,.55,.12),olive,side*.08)
        for j in range(3):box((x,-1.34+.182*j,.46),(.39,.045,.055),steel)
        box((side*.44,-1.436,.16),(.16,.104,.23),yellow)
        hose([(side*.41,-1.32,.29),(side*.84,-1.12,.33),(side*1.04,-.83,.34),(side*1.16,-.48,.57)],.058,iron)
        joint(side*1.04,-.83,.34,.1)


def trough(q):
    y=-.69
    for side in (-1,1):
        pipe((side*.39,-.27,.14),(side*.39,y-.23,.14),.08,steel)
        box((side*.57,y,.2),(.16,.56,.27),olive)
        joint(side*.57,y,.34,.081)
    box((0,y,.19),(1.06,.53,.2),iron)
    box((0,y-.247,.28),(1.08,.087,.134),bone)
    for j in range(8):
        drum(-.36+.24*(j%4),y-.069+.176*(j//4),.26,.165+.068*m.sin(j*3+q*7),.12,feed,sides=7,top=.086)
    # The pump lowers a curved dosing nozzle into the hopper.
    end=(.28,-.43-.47*q,.75-.31*q)
    pipe((-.1,-.13,.77),end,.097,copper,10,top=.077)
    drum(*end,.12,.135,olive,top=.1)
    if q>.3:
        for i in range(3):
            drum(.23+.07*i,-.88-.117*i*q,.3+.11*m.cos(i+q*7),.134,.08,feed,sides=7)


def side_bay(side):
    # Keep the approach centred and both wire terminals in place. The frame
    # shares the two-tile width with a ground pad for Factorio's chest layer.
    if side<0:loading_bay()
    else:receiving_bay()
    fit=Matrix.Translation((-.28*side,0,0)) @ Matrix.Diagonal((.68,1,1,1))
    for obj in model.root.children:
        basis=obj.matrix_basis
        obj.data.transform(basis.inverted() @ fit @ basis)
    contacts(.78)
    x=side*.625
    box((x,-.29,.055),(.737,.98,.11),black)
    for y in (-.71,.095):
        box((x,y,.121),(.73,.115,.118),iron)
        for dx in (-.29,.29):drum(x+dx,y,.18,.04,.038,steel,sides=6)
    for a in (.43,.58):
        pipe((a*side,.06,.17),(a*side,.42,.17),.053,copper)
        pipe((a*side,.42,.17),(.21*side,.42,.17),.053,steel)


def loading_bay():
    # Open gantry over the outbound skids; leave the cross-slide clear.
    box((0,0,.1),(1.68,1.58,.18),black)
    box((0,.41,.42),(1.31,.84,.59),iron)
    for i in range(-3,4):box((.174*i,.43,.74),(.095,.77,.07),steel)
    for y in (.04,.81):box((0,y,.76),(1.32,.081,.083),steel)
    for i in range(6):
        y=-.12-i*.14
        pipe((-.59,y,.265),(.59,y,.265),.074,iron if i%2 else steel)
    for side in (-1,1):
        x=side*.685
        box((x,-.4,.34),(.27,.98,.44),iron)
        box((x,-.81,.49),(.213,.19,.22),yellow)
        box((x,-.23,.97),(.244,.29,1.54),iron)
        pipe((x,-.401,.55),(x,-.401,1.69),.056,steel)
        pipe((x,-.401,.57),(x,-.401,1.02),.088,copper)
        pipe((x,.6,.22),(x,-.17,1.42),.074,steel)
        joint(x,-.75,.6,.074)
    box((0,-.208,1.695),(1.74,.35,.226),iron)
    for y in (-.36,-.06):box((0,y,1.813),(1.76,.062,.1),steel)
    for x in (-.72,.72):joint(x,-.2,1.82,.121)
    pipe((-.41,-.22,1.88),(.41,-.22,1.88),.17,yellow)
    for x in (-.42,-.22,.22,.42):pipe((x-.036,-.22,1.88),(x+.036,-.22,1.88),.193,iron)
    hose([(.46,-.22,1.87),(.89,-.27,1.77),(.94,-.53,.81),(.77,-.59,.48)],.049,black)


def boom(q):
    # Sliding shoe, twin lift chains and spreader descend together to the swivel.
    x,y,z=.27*(1-q),.65*(1-q),.627+.31*(1-q)+.13*m.sin(m.pi*q)
    for side in (-1,1):
        a=x+side*.32
        pipe((a,.78,1.013),(a,y,1.013),.052,steel)
        pipe((a,y,1.014),(a,y,z),.033,black)
        box((a,y,1.014),(.14,.164,.11),iron)
        joint(a,y,1.035,.066)
        pipe((a,y,z),(x+side*.393,y,z-.04),.064,yellow)
        box((x+side*.393,y,z-.197),(.087,.15,.34),steel)
    box((x,y,z),(.68,.114,.076),yellow)
    case(x,y,z-.295)


def receiving_bay():
    # Ribbed freight locker over an open roller bed. Leave the grab's throat dark.
    box((0,0,.1),(1.68,1.58,.18),black)
    box((0,.365,.55),(1.32,.93,.91),iron)
    box((0,-.115,.58),(1.17,.085,.67),black)
    box((0,.355,1.02),(1.36,.98,.08),iron)
    for i in range(-3,4):
        box((i*.178,.35,1.075),(.095,.88,.064),steel)
    for y in (-.12,.805):
        box((0,y,1.07),(1.35,.076,.1),steel)
        for x in (-.59,.59):drum(x,y,1.115,.03,.044,black,sides=6)
    box((0,-.18,.915),(.29,.089,.2),iron)
    box((0,-.227,.96),(.195,.036,.055),bone)
    for i in range(6):
        y=-.26-i*.121
        pipe((-.57,y,.265),(.57,y,.265),.066,steel if i%2 else iron)
    for side in (-1,1):
        x=side*.69
        box((x,-.45,.31),(.26,.9,.42),iron,side*.095)
        box((x,-.55,.535),(.105,.69,.08),steel,side*.095)
        box((side*.745,-.821,.395),(.21,.132,.24),yellow,side*.095)
        box((x,.056,.55),(.19,.42,.89),iron)
        box((x,-.17,.655),(.163,.088,.61),copper)
        joint(x,-.193,.48,.137)
        joint(side*.725,-.74,.56,.075)
        pipe((x,.12,.87),(side*.873,-.36,.31),.058,steel)
    # Offset winch motor, cooling fins and a flexible lead into its bearing block.
    pipe((.847,.28,.46),(.847,-.14,.46),.152,olive)
    for y in (.22,.12,.02,-.08):pipe((.847,y,.46),(.847,y-.042,.46),.158,iron)
    hose([(.83,.27,.46),(.93,.34,.36),(.923,.57,.27),(.65,.62,.27)],.041,black)
    pipe((-.89,.285,.44),(-.89,-.28,.44),.081,copper)
    pipe((-.89,-.28,.44),(-.71,-.39,.38),.068,iron)


def intake(frame):
    # Only a confirmed transfer starts this single reach, clamp and draw.
    travel=.64*(1-m.cos(m.pi*max(0,frame-4)/23))
    grip=min(1,max(0,(frame-2)/2))
    centre=-.28*min(1,travel/.76)
    case(centre,travel,.332)
    for side in (-1,1):
        x=centre+side*.44
        y=travel-.05+.79*max(0,1-frame/3)
        toe=centre+side*(.54-.225*grip)
        pipe((-.28+side*.4,.98,.46),(x,y,.46),.08,steel)
        pipe((x,y,.46),(toe,y-.185,.46),.076,yellow)
        box((toe,y-.185,.445),(.135,.14,.21),yellow)
        joint(x,y,.46,.104)


def roller():
    # Foreground lip: the carriage and load pass underneath this drum.
    pipe((-.71,.76,.35),(.15,.76,.35),.11,iron)
    for side in (-1,1):
        pipe((-.28+side*.25,.76,.35),(-.28+side*.36,.76,.35),.119,copper)
        joint(-.28+side*.39,.76,.345,.116)


def vent():
    drum(0,0,.04,.16,.365,iron,sides=10)
    for j in range(3):
        a=2*m.pi*j/3
        x,y=.159*m.cos(a),.159*m.sin(a)
        h=.31+.135*j
        drum(x,y,.13,h,.105,olive,top=.14)
        drum(x,y,h+.12,.08,.151,copper)
        drum(x,y,h+.194,.025,.104,black)
    hose([(.33,.05,.1),(.29,-.24,.15),(.01,-.31,.27),(-.17,-.16,.41)],.038,steel)


def save(role,size):
    s.camera.data.ortho_scale=size
    s.render.resolution_x=s.render.resolution_y=size*64
    b.ops.wm.save_as_mainfile(filepath=str(out/(role+'.blend')),compress=True)


for direction in range(16):
    start('cinch')
    cinch(direction)
    if not direction:save('cinch',3)
    render(f'cinch-{direction}',3)

for role in ('walk','haul','tired','spent','saddle','broken','wreck','feed','vent'):
    for frame in range(8 if role in ('walk','haul','tired','spent') else 1):
        start(role)
        if role=='vent':vent()
        elif role=='feed':
            for i in range(9):
                drum(-.22+.22*(i%3),-.22+.22*(i//3),0,.23+.08*m.cos(i*3),.122,feed,sides=7,top=.097)
        elif role in ('walk','haul','tired','spent'):tray(role,frame*m.pi/4)
        else:tack(role)
        if not frame:save(role,3)
        render(f'{role}-{frame}',3)

for role in ('nest','trough','loader','unloader'):
    size=5 if role=='nest' else 4
    for frame in range(1 if role=='unloader' else 17):
        start(role)
        q=m.sin(m.pi*max(0,frame-1)/15)**2
        if role in ('nest','trough'):contacts(1.24 if role=='nest' else .78)
        if role=='nest':shutter(q)
        if role=='trough':trough(q)
        if role=='loader':
            if frame:boom(.5-.5*m.cos(m.pi*(frame-1)/15))
            else:side_bay(-1)
        if role=='unloader':side_bay(1)
        if frame==(0 if role in ('loader','unloader') else 8):save(role,size)
        if role=='loader' and frame==8:save('hoist',size)
        render(f'{role}-{frame}',size)

start('roller')
roller()
render('roller',4)
for frame in range(28):
    start('pull')
    intake(frame)
    if frame==6:save('pull',4)
    render(f'pull-{frame}',4)

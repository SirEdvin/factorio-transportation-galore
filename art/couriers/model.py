"""blender -b -t 3 --python-exit-code 1 -P art/couriers/model.py -- OUT"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'brigade'))
from model import b, box, drum, pipe, start, render, worn, m, iron, black, steel, copper, yellow, red, green

jade = worn('Verdigris', (.035, .48, .39))
brass = worn('Key brass', (1, .61, .095))
cream = worn('Porcelain', (1, .96, .72))


def scarab(direction, walk=0, fold=0):
    start('Scarab')
    # Turn before the scene's oblique Y compensation.
    a = m.pi / 2 * direction
    c, s = m.cos(a), m.sin(a)
    def p(x, y, z):
        return x*c+y*s, y*c-x*s, z
    z = .17 - .13 * max(0, fold) + .023*m.sin(2*walk)
    for side in (-1, 1):
        for i in (-1, 0, 1):
            phase = walk + (i + (side == 1))*m.pi
            stretch = fold if i == 1 else max(0, fold)
            hip = p(.17*side, i*.17, z+.07)
            knee = p((.36-.16*stretch)*side, i*.28+.07*m.sin(phase), z+.16-.15*max(0, fold))
            foot = p((.48-.32*stretch)*side, i*(.4-.2*stretch)+.13*m.sin(phase), .03+.12*max(0,m.cos(phase)))
            pipe(hip,knee,.056,brass,8)
            pipe(knee,foot,.048,steel,8,top=.022)
            drum(*knee,.055,.06,iron,sides=8)
        pipe(p(side*.08,.32,z+.15),p(side*.26,.56,z+.28),.018,steel)
        drum(*p(side*.26,.56,z+.28),.04,.037,brass)
        drum(*p(side*.12,.34,z+.09),.13,.052,cream)
    drum(*p(0,.2,z),.18,.2,iron)
    drum(*p(0,.19,z+.16),.09,.17,jade,top=.1)
    for h, r, mat in ((0,.285,iron),(.09,.31,jade),(.17,.3,copper),(.2,.26,black)):
        drum(*p(0,-.12,z+h),.095,r,mat,sides=12)
    drum(*p(0,.15,z+.21),.25,.04,brass)
    for sign in (-1,1):
        for j in range(10):
            def ring(k):
                x = sign*(.116+.094*m.cos(k*m.tau/10))
                return p(x*m.cos(walk),.15+x*m.sin(walk),z+.53+.086*m.sin(k*m.tau/10))
            pipe(ring(j),ring(j+1),.027,brass,8)


for d in range(4):
    for j in range(8):
        scarab(d,walk=j*m.tau/8)
        render(f'walk{d}-{j}',2)
    for j, bend in enumerate((0,-.28,-.45,.12,.43,.78,.95,1)):
        scarab(d,fold=bend)
        render(f'fold{d}-{j}',2)

for role in ('arrow','junction','loader','unloader','burner','electric'):
    for j in range(8 if role in ('loader','unloader') else 1):
        start(role)
        h = (1-m.cos(j*m.pi/4))/2
        for i in (-1,1):
            box((.38*i,0,.03),(.17,.94,.06),iron)
            for k in (-1,1):
                drum(.4*i,.39*k,.06,.05,.052,steel,sides=6)
        if role in ('arrow','junction'):
            drum(0,0,.01,.04,.47,black,sides=8)
            if role == 'junction':
                for angle in (0,m.pi/2):
                    box((0,0,.06),(.17,.87,.02),yellow,angle)
                    box((0,0,.08),(.092,.86,.02),black,angle)
                drum(0,0,.1,.05,.15,steel,sides=8)
            else:
                for i in (-1,1):
                    box((i*.145,.085,.07),(.16,.55,.055),brass,i*.78)
                box((0,-.09,.07),(.16,.55,.055),brass)
        elif role in ('loader','unloader'):
            load = role=='loader'
            dx = (-1 if load else 1)*(.33-.24*h)
            z = .13+.38*h
            for i in (-1,1):
                pipe((-.37 if load else .37,.25*i,.08),(dx,.25*i,z+.05),.06,steel)
                box((dx,.25*i,z),(.32,.08,.23),jade if load else yellow)
            tray = box((dx,0,z),(.34,.55,.12),steel)
            tray.rotation_euler.y = h if load else -h
            for i in range(-2,3):
                box((dx+(.16 if load else -.16),i*.088,z+.05),(.12,.06,.045),brass)
        else:
            drum(-.32,0,.04,.3,.19,iron)
            if role=='burner':
                drum(-.32,.19,.28,.36,.105,copper)
                drum(-.32,.19,.64,.06,.127,black)
                for k in range(3): box((-.32,-.16,.22+k*.06),(.23,.2,.04),yellow)
            else:
                for k in range(6): drum(-.32,0,.24+.046*k,.032,.17,copper)
                for i in (-1,1): drum(-.32,.19*i,.23,.26,.056,cream)
            drum(.33,0,.05,.2,.21,jade)
        render(f'{role}-{j}',2)

for j in range(8):
    start('Flywheel and piston')
    angle = j*m.pi/4
    drum(.33,0,.23,.05,.216,black)
    for i in range(3): box((.33,0,.29),(.38,.045,.04),brass,angle+i*m.pi/3)
    pipe((.33+.13*m.cos(angle),.13*m.sin(angle),.33),(.33,-.36+.08*m.sin(angle),.31),.04,steel)
    render(f'wheel-{j}',2)
    start('Chuck')
    x=.39-.4*m.sin(j*m.pi/7)
    pipe((.41,.2,.24),(x,.05,.85),.055,steel)
    drum(x,.05,.6,.25,.115,yellow,sides=8)
    render(f'chuck-{j}',2)

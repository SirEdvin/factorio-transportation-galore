"""blender -b -t 2 --python-exit-code 1 -P art/brigade/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, render, brass, cream, slate, paint
from model import box, drum, pipe, start, m, iron, black, steel, copper, load, Vector


def pin(p, r):
    for w,scale,mat,n in ((.97,1,paint,24),(1.04,.76,black,24),(1.15,.62,steel,24),(1.27,.39,slate,6)):
        d=Vector((0,w*r,0))
        pipe(p-d,p+d,r*scale,mat,n)


def bucket(x):
    drum(x,0,.6,.83,.452,iron,sides=16,top=.642)
    drum(x,0,.624,.117,.49,black)
    drum(x,0,.812,.266,.543,paint,sides=16,top=.602)
    drum(x,0,1.342,.134,.69,steel,sides=24)
    drum(x,0,1.474,.018,.582,black,sides=24)
    for i in range(6):
        a=(i+.5)*m.pi/6
        pipe((x+.544*m.cos(a),-.544*m.sin(a),.967),(x+.61*m.cos(a),-.61*m.sin(a),.967),.039,iron,6)
    for i in range(3):
        box((x,0,1.552+.119*i),(.886,.625,.116),load,.084)
    for side in (-1,1):
        box((x+side*.25,side*.021,1.673),(.082,.674,.384),copper,.084)


def handoff():
    start('Mechanical bucket brigade | at the latch')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.19
    for side in (-1,1):
        x=side*1.336
        for z,h,r,mat in ((.035,.188,.46,black),(.195,.146,.49,slate),(.313,.092,.435,steel),
                          (.405,.178,.334,iron),(.563,.068,.36,copper)):
            drum(x,0,z,h,r,mat,sides=16)
        for i in range(8):
            a=i*m.pi/4
            drum(x+.39*m.cos(a),.39*m.sin(a),.394,.067,.051,black,sides=6)
        base=Vector((x,0,.758))
        elbow=Vector((side*1.586,0,2.62-.35*side))
        wrist=Vector((side*.206,0,2.46))
        pipe(base,elbow,.245,iron,8,.192)
        pipe(elbow,wrist,.196,paint,8,.148)
        pipe(elbow.lerp(wrist,.49),elbow.lerp(wrist,.69),.198,slate,8)
        for sign in (-1,1):
            lug=base+Vector((-.131*side,.214*sign,-.066))
            anchor=elbow.lerp(wrist,.35)+Vector((0,.125*sign,-.046))
            guide=lug.lerp(anchor,.57)
            pipe(lug,guide,.086,copper)
            pipe(guide,anchor,.056,cream)
            pipe(guide,lug.lerp(anchor,.52),.104,black)
        bend=elbow.lerp(wrist,.48)+Vector((0,0,.31))
        pipe(elbow,bend,.046,black)
        pipe(bend,wrist,.046,black)
        pin(base,.3)
        pin(elbow,.292)
        pin(wrist,.177)
        pipe(wrist,(0,0,2.46),.091,steel)
        lug=(side*.632,0,1.252)
        pipe(wrist,lug,.059,steel)
        pipe((side*.548,0,1.252),(side*.724,0,1.252),.108,brass,12)
    bucket(0)


def gear(x,z,teeth,mat,spokes):
    radius=.04*teeth

    def axle(y,end,r,metal,n=32):
        pipe((x,y,z),(x,end,z),r,metal,n)

    axle(.19,-.66,.19,iron)
    axle(-.36,-.616,radius-.078,mat,48)
    for i in range(teeth):
        a=i*m.tau/teeth
        tooth=box((x+(radius-.015)*m.cos(a),-.488,z+(radius-.015)*m.sin(a)),(.155,.235,.098),mat)
        tooth.rotation_euler.y=-a
    axle(-.61,-.632,radius-.128,black)
    for i in range(spokes):
        a=i*m.tau/spokes+.22
        spoke=box((x+.4*radius*m.cos(a),-.659,z+.4*radius*m.sin(a)),(radius*.84,.092,.102),mat)
        spoke.rotation_euler.y=-a
    axle(-.628,-.73,radius*.37,mat)
    axle(-.72,-.773,radius*.276,slate,6)
    axle(-.77,-.798,radius*.16,cream,12)


def high_speed_drive():
    start('High-speed bucket drives | exposed gear train')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.33
    x=-.788
    box((x,.17,.265),(1.44,1.15,.297),slate)
    pipe((x,.24,.384),(x,.24,1.976),.385,iron,8)
    for y,end,r,mat in ((-.287,1.15,.52,iron),(.032,.936,.566,copper),
                        (-.218,-.092,.599,steel),(.88,1.054,.612,paint)):
        pipe((x,y,.776),(x,end,.776),r,mat,24)
    for i in range(12):
        a=i*m.pi/6
        box((x+.563*m.cos(a),.426,.776+.563*m.sin(a)),(.086,.862,.086),slate)
    hub=Vector((x,0,1.976))
    wrist=Vector((1.116,0,2.46))
    pipe(hub,wrist,.294,paint,8,.183)
    pipe(hub.lerp(wrist,.49),hub.lerp(wrist,.69),.235,iron,8)
    bend=hub.lerp(wrist,.46)+Vector((0,0,.403))
    pipe(hub,bend,.049,black)
    pipe(bend,wrist,.049,black)
    anchor=hub.lerp(wrist,.651)-Vector((0,0,.102))
    pivot=Vector((-.424,0,.942))
    guide=pivot.lerp(anchor,.545)
    pipe(pivot,guide,.126,copper)
    pipe(guide,anchor,.084,steel)
    pipe(guide,pivot.lerp(anchor,.49),.145,black)
    pin(wrist,.238)
    gear(x,1.976,20,brass,5)
    gear(x,.776,10,steel,4)
    for side in (-1,1):
        pipe(wrist,(wrist.x+side*.632,0,1.252),.064,steel)
        pipe((wrist.x+side*.548,0,1.252),(wrist.x+side*.724,0,1.252),.108,brass,12)
    bucket(wrist.x)


handoff()
render('mechanical-bucket-brigade', 1.235, 1.605, 4.47)
high_speed_drive()
render('brigade-speed', 1.171, 1.413, 4.38)

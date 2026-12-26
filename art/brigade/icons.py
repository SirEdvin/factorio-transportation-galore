"""blender -b --python-exit-code 1 -P art/brigade/icons.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, render, paint, brass, cream
from model import worn, pedestal, Vector, box, pipe, drum, iron, black, steel, copper


def pin(p, r):
    for w, scale, material in ((1,1,paint),(1.1,.75,black),(1.22,.55,steel)):
        d = Vector((0,w*r,0))
        pipe(p-d, p+d, r*scale, material, 12 if material!=steel else 6)


def arm():
    pedestal('arm', 'e')
    model.root.scale.y = 1
    model.root.rotation_euler.z = -.21
    model.root.location.x = -1.11
    pivot = Vector((0,0,1.08))
    elbow = Vector((.9,0,3.54))
    tip = Vector((2.61,0,3.34))
    pipe(pivot, elbow, .326, iron, 8, .238)
    pipe(elbow, tip, .284, paint, 8, .226)
    pipe(elbow.lerp(tip,.57), elbow.lerp(tip,.72), .288, iron, 8)
    bend = elbow.lerp(tip,.42) + Vector((0,0,.409))
    pipe(elbow, bend, .061, black)
    pipe(bend, tip, .061, black)
    for side in (-1,1):
        lug = Vector((.28,.27*side,1))
        anchor = elbow.lerp(tip,.42) + Vector((0,.19*side,-.13))
        gland = lug.lerp(anchor,.58)
        pipe(lug,gland,.144,copper)
        pipe(gland,anchor,.084,cream)
        pipe(gland,lug.lerp(anchor,.51),.163,black)
    pin(pivot,.421)
    pin(elbow,.372)
    pin(tip,.27)
    x = tip.x
    for side in (-1,1):
        lug = Vector((x+side*.62,0,2.074))
        pipe(tip,lug,.077,steel)
        pipe(lug-Vector((.12,0,0)),lug+Vector((.12,0,0)),.141,brass)
    drum(x,0,1.369,.85,.477,iron,sides=12,top=.679)
    drum(x,0,1.381,.11,.512,black)
    drum(x,0,1.581,.277,.551,paint,sides=12,top=.631)
    drum(x,0,2.108,.158,.732,steel,sides=24)
    inside = worn('Bucket interior', (.016,.012,.008))
    shader = inside.node_tree.nodes['Principled BSDF']
    shader.inputs['Roughness'].default_value = 1
    shader.inputs['Specular IOR Level'].default_value = 0
    drum(x,0,2.26,.021,.573,inside,sides=24)


def station():
    pedestal('station', 'e')
    model.root.scale.y = 1
    model.root.rotation_euler.z = .47
    model.root.location.x = -.08
    # Flared mouth above the station grate.
    box((-1,0,1.01), (1.07,1.68,.12), black)
    for side in (-1,1):
        box((-1+side*.59,0,1.29), (.12,1.89,.83), copper).rotation_euler.y = side*.34
        box((-1,side*.88,1.29), (1.35,.13,.8), paint).rotation_euler.x = -side*.29
        box((-1+side*.73,0,1.69), (.15,2.13,.16), steel)
        box((-1,side,1.69), (1.42,.16,.16), cream)
        for y in (-.68,0,.68):
            box((-1+side*.67,y,1.28), (.09,.09,.75), iron).rotation_euler.y = side*.34
    pivot = Vector((0,0,1.08))
    elbow = Vector((1.06,0,2.87))
    tip = Vector((1.67,0,1.52))
    pipe(pivot,elbow,.31,iron,8,.246)
    pipe(elbow,tip,.29,paint,8,.209)
    pipe(elbow.lerp(tip,.6),elbow.lerp(tip,.78),.268,black,8)
    for side in (-1,1):
        lug = Vector((.45,.29*side,.86))
        anchor = elbow+Vector((0,.22*side,0))
        gland = lug.lerp(anchor,.56)
        pipe(lug,gland,.14,copper)
        pipe(gland,anchor,.084,cream)
    pin(pivot,.38)
    pin(elbow,.381)
    pin(tip,.22)
    x = tip.x
    for side in (-1,1):
        pipe(tip,(x+.46*side,0,.91),.069,steel)
    drum(x,0,.25,.71,.37,iron,sides=12,top=.54)
    drum(x,0,.51,.23,.46,paint,sides=12,top=.52)
    drum(x,0,.89,.12,.58,steel,sides=24)
    drum(x,0,1,.028,.44,black,sides=24)


def junction():
    pedestal('junction', 'e')
    model.root.scale.y = 1
    model.root.rotation_euler.z = -.16
    hub = Vector((0,0,1.83))
    drum(0,0,1,.84,.346,iron,sides=8,top=.29)
    drum(0,0,1.17,.16,.382,brass)
    for side, contact in ((-1,model.red),(1,model.green)):
        end = Vector((side*1.52,0,3.04))
        pipe(hub,end,.342,paint,8,.239)
        pipe(hub.lerp(end,.64),hub.lerp(end,.78),.302,iron,8)
        lug = Vector((side*.46,0,.71))
        gland = lug.lerp(end,.61)
        pipe(lug,gland,.153,copper)
        pipe(gland,end,.091,cream)
        pipe(gland,lug.lerp(end,.54),.18,black)
        pin(end,.347)
        # Open steel saddles at the two ends of the yoke.
        for edge in (-1,1):
            toe = end+Vector((edge*.35,0,.49))
            pipe(end,toe,.143,iron,8)
            pipe(toe,toe+Vector((0,0,.23)),.142,steel,8)
        x = side*.79
        drum(x,-.52,.88,.25,.16,black)
        drum(x,-.52,1.09,.21,.176,contact)
        drum(x,-.52,1.3,.09,.089,brass,sides=6)
    pin(hub,.48)


arm()
render('arm-icon', 1.116, 1.73, 5.32)
station()
render('station-icon', .92, 1.26, 4.65)
junction()
render('junction-icon', 1.075, 1.65, 4.68)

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


arm()
render('arm-icon', 1.116, 1.73, 5.32)

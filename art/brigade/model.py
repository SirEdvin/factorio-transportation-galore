"""blender -b -t 1 --python-exit-code 1 -P art/brigade/model.py -- OUT ewns"""
import math as m
import sys
from pathlib import Path

import bpy as b
from mathutils import Vector

args = sys.argv[sys.argv.index('--') + 1:]
out = Path(args[0]).resolve()
out.mkdir(exist_ok=True, parents=True)
b.ops.wm.read_factory_settings(use_empty=True)
s = b.context.scene
s.render.engine = 'CYCLES'
s.cycles.samples = 6
s.cycles.use_denoising = False
s.cycles.max_bounces = 2
s.render.film_transparent = True
s.render.resolution_percentage = 100
s.view_settings.view_transform = 'AgX'
s.view_settings.look = 'AgX - Medium High Contrast'
s.world = b.data.worlds.new('Overcast')
s.world.color = (.47, .54, .62)
b.ops.object.camera_add(location=(0, -50, 50), rotation=(m.pi/4, 0, 0))
s.camera = b.context.object
s.camera.data.type = 'ORTHO'
b.ops.object.light_add(type='SUN', rotation=(.76, 0, 2.25))
b.context.object.data.energy = 4.2
b.context.object.data.angle = .13


def worn(name, color):
    mat = b.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    shader = nodes['Principled BSDF']
    shader.inputs['Metallic'].default_value = .46
    shader.inputs['Roughness'].default_value = .48
    noise = nodes.new('ShaderNodeTexNoise')
    noise.inputs['Scale'].default_value = 10
    mix = nodes.new('ShaderNodeValToRGB')
    a, z = mix.color_ramp.elements
    a.position, z.position = .36, .51
    a.color = (.08, .036, .015, 1)
    z.color = (*color, 1)
    link = mat.node_tree.links.new
    link(noise.outputs['Fac'], mix.inputs[0])
    link(mix.outputs[0], shader.inputs['Base Color'])
    return mat


iron = worn('Cast iron', (.105, .13, .15))
black = worn('Hose', (.018, .021, .023))
steel = worn('Rubbed steel', (.55, .59, .63))
yellow = worn('Saffron enamel', (1, .47, .025))
copper = worn('Copper', (.58, .185, .046))
load = worn('Cargo', (.24, .81, .94))
red = worn('Red', (.96, .025, .02))
green = worn('Green', (.09, .82, .13))


def start(name):
    global root
    b.ops.object.empty_add()
    root = b.context.object
    root.name = name
    root.scale.y = m.sqrt(2)


def finish(mat, bevel=.018):
    obj = b.context.object
    obj.parent = root
    obj.data.materials.append(mat)
    if bevel:
        edge = obj.modifiers.new('Rolled edge', 'BEVEL')
        edge.width, edge.segments = bevel, 2
    return obj


def box(pos, size, mat, tilt=0):
    b.ops.mesh.primitive_cube_add(size=1, location=pos)
    obj = b.context.object
    obj.dimensions = size
    b.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler.z = tilt
    return finish(mat, min(.038, min(size)/4))


def pipe(a, z, radius, mat, sides=16, top=None):
    a, z = Vector(a), Vector(z)
    b.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius, radius2=top or radius,
                                  depth=(z-a).length, location=(a+z)/2)
    obj = finish(mat, min(radius/4, .024))
    obj.rotation_euler = (z-a).to_track_quat('Z', 'Y').to_euler()
    return obj


def drum(x, y, z, h, r, mat, **kw):
    return pipe((x, y, z), (x, y, z+h), r, mat, **kw)


def render(name, size, offset=(0, 0)):
    s.camera.data.ortho_scale = size
    s.render.resolution_x = s.render.resolution_y = 64*size
    s.camera.location = (offset[0], -50-offset[1]/m.sqrt(2), 50-offset[1]/m.sqrt(2))
    s.render.filepath = str(out / (name+'.png'))
    b.ops.render.render(write_still=True)
    for obj in [*root.children, root]:
        b.data.objects.remove(obj, do_unlink=True)


def pedestal(role, direction):
    start(role)
    a = 'enws'.index(direction)*m.pi/2
    c, s = m.cos(a), m.sin(a)

    def block(x, y, z, size, mat):
        box((x*c-y*s, x*s+y*c, z), size, mat, a)

    # Splayed anchors, a recessed slew bearing, and a fork to land the skip in.
    drum(0, 0, .03, .29, .83, black, sides=8)
    for side in (-1, 1):
        for end in (-1, 1):
            x, y = end*.69, side*.69
            box((x, y, .12), (.45, .46, .22), iron, end*side*.17)
            pipe((x, y, .18), (x*.47, y*.47, .54), .14, iron, 8)
            drum(x, y, .24, .12, .106, steel, sides=6)
        block(.68, side*.35, .39, (.83, .21, .28), yellow)
        block(1, side*.35, .5, (.17, .24, .24), steel)
        block(.82, side*.35, .54, (.18, .18, .07), black)
    drum(0, 0, .25, .19, .69, iron)
    if role == 'station':
        # Flared intake, open between two heavy rim plates.
        block(-.71, 0, .62, (.65, 1.64, .5), copper)
        block(-.72, 0, .86, (.62, 1.62, .08), black)
        for side in (-1, 1):
            block(-.71+side*.31, 0, .91, (.09, 1.8, .14), steel)
            block(-.71, side*.84, .89, (.67, .1, .17), yellow)
        for i in range(-2, 3):
            block(-.72, .29*i, .9, (.55, .045, .05), iron)
    elif role == 'junction':
        drum(0, 0, .4, .14, .82, copper)
        for i in range(16):
            angle = i*m.pi/8
            box((.8*m.cos(angle), .8*m.sin(angle), .53), (.22, .15, .16), iron, angle)
        for side, mat in ((-1, red), (1, green)):
            block(0, .78*side, .6, (.54, .38, .2), iron)
            block(0, .9*side, .71, (.42, .11, .13), steel)
            drum(side*.79, -.52, .23, .56, .095, black)
            drum(side*.79, -.52, .79, .16, .114, mat)
    else:
        block(-.65, 0, .5, (.48, .98, .5), iron)
        for i in range(-2, 3):
            block(-.68, i*.17, .72, (.45, .075, .18), copper)
    for z, h, r, mat in ((.42, .22, .55, black), (.64, .09, .54, steel),
                         (.73, .24, .44, iron), (.97, .08, .39, copper)):
        drum(0, 0, z, h, r, mat)
    for i in range(8):
        drum(.46*m.cos(i*m.pi/4), .46*m.sin(i*m.pi/4), .72, .08, .06, black, sides=6)
    save_scene(role+'-'+direction, 4)


def save_scene(key, size, offset=(0, 0)):
    if key in ('arm-e', 'junction-e', 'station-e', 'e18', 'long-e18'):
        s.camera.data.ortho_scale = size
        s.render.resolution_x = s.render.resolution_y = 64*size
        s.camera.location = (offset[0], -50-offset[1]/m.sqrt(2), 50-offset[1]/m.sqrt(2))
        b.ops.wm.save_as_mainfile(filepath=str(out/(key+'.blend')), compress=True, copy=True)
    render(key, size, offset)


def wrist(direction, frame, returning, span):
    start('Skip crane')
    angle = {'e':0, 'n':m.pi/2, 'w':m.pi, 's':-m.pi/2}[direction]
    # Fold to the same cradle on every bearing, including through a corner.
    t = .5-.5*m.cos(m.pi*frame/18)
    turn = min(frame/12, 1)
    a = angle * (.5-.5*m.cos(m.pi*turn))

    def point(x, y, z, bearing=a):
        return Vector((x*m.cos(bearing)-y*m.sin(bearing), x*m.sin(bearing)+y*m.cos(bearing), z))

    # Leave room between rims before centring the opposite rack.
    reach = (span/2-.85)*t + .85*max(0, (frame-14)/4)
    lane = .77*t
    slide = (0, .22, .5, .88, 1)[frame-14] if returning else 0
    pivot = point(0, 0, 1.07)
    sweep = .9*m.sin(m.pi*t) if direction == 'w' else 0
    elbow = point((span/4-.1)*t, .23*t, 3.08-.15*t, angle) + Vector((-.48*(1-t), 0, 0))
    tip = point(reach, lane, 2.46+.4*m.sin(m.pi*t)+.26*t, angle) + Vector((.78*(1-t), sweep, 0))
    swivel = max(slide, (frame-14)/4)
    pickup = tip-point(0, 2*lane*slide, 0)
    if swivel:
        # Side-mounted slides leave the opening visible during coupling.
        shoe = tip-point(.43, 0, 0)
        end = shoe-point(0, 2*lane*swivel, 0)
        pipe(shoe, end, .057, steel)
        pipe(end, end+point(.43, 0, 0), .073, iron)
    # Box section, external hydraulic ram and a dark service loop.
    pipe(pivot, elbow, .21, iron, 8, .15)
    pipe(elbow, tip, .174, yellow, 8, .142)
    pipe(elbow.lerp(tip, .48), elbow.lerp(tip, .72), .181, iron, 8)
    bend = elbow.lerp(tip, .48)+point(0, 0, .23)
    pipe(elbow, bend, .042, black)
    pipe(bend, tip, .042, black)
    for side in (-1, 1):
        lug = point(.24, side*.22, .96)
        anchor = elbow.lerp(tip, .24)+point(0, side*.16, -.09)
        gland = lug.lerp(anchor, .62)
        pipe(lug, gland, .094, copper)
        pipe(gland, anchor, .057, steel)
        pipe(elbow+point(0, side*.15, 0), tip+point(0, side*.12, 0), .055, yellow)
    for p, r in ((pivot, .32), (elbow, .235), (tip, .17)):
        for length, scale, mat in ((1.22, 1, yellow), (1.34, .77, black), (1.43, .48, steel)):
            delta = point(0, r*length, 0)
            pipe(p-delta, p+delta, r*scale, mat, 12 if mat != steel else 6)
    # A hanging bail, two trunnions and a tapered steel skip with a rolled lip.
    x, y, z = pickup+point(.09*m.sin(2*m.pi*t), 0, -.99)
    for side in (-1, 1):
        lug = Vector((x+side*.45, y, z-.12))
        pipe(pickup+Vector((side*.09, 0, 0)), lug, .053, steel)
        pipe(lug-Vector((.075, 0, 0)), lug+Vector((.075, 0, 0)), .092, copper)
    drum(x, y, z-.57, .54, .325, iron, sides=12, top=.466)
    drum(x, y, z-.53, .09, .355, black)
    drum(x, y, z-.32, .153, .445, yellow)
    drum(x, y, z-.085, .12, .493, steel)
    drum(x, y, z+.035, .012, .4, black)
    size = 10 if span == 12 else 7
    radius = span/4
    key = ('long-' if span == 12 else '')+('back-' if returning else '')+direction+str(frame)
    offset = (m.cos(angle)*radius + (.5 if direction == 'w' else 0), -m.sin(angle)*radius-1.25)
    save_scene(key, size, offset)
    start('Banded freight')
    for i in range(3):
        box((x+.015*i, y, z+.1+i*.155), (.655, .47, .149), load, .21)
    for side in (-1, 1):
        box((x+.03+side*.175, y+side*.037, z+.26), (.065, .5, .47), copper, .21)
    render('load-'+key, size, offset)


if __name__ == '__main__':
    for d in ''.join(args[1:]):
        for name in ('arm', 'station', 'junction'):
            pedestal(name, d)
        for span in (6, 12):
            for f in range(19):
                wrist(d, f, False, span)
                if f > 14:
                    wrist(d, f, True, span)

"""blender -b -t 3 --python-exit-code 1 -P art/brigade/model.py -- OUT ew [ns]"""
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


def pedestal(role):
    start(role)
    for x in (-.69, .69):
        for y in (-.67, .67):
            box((x, y, .12), (.48, .5, .24), iron)
            pipe((x, y, .23), (x*.44, y*.44, .65), .135, yellow, 8)
            drum(x, y, .23, .12, .09, steel, sides=6)
    drum(0, 0, .08, .28, .8, black, sides=10)
    drum(0, 0, .36, .17, .71, iron)
    if role == 'station':
        for r, h, mat in [(.64, .5, copper), (.79, .58, yellow), (.71, .59, black)]:
            drum(0, 0, .34, h, r*.73, mat, sides=8, top=r)
        for i in range(-3, 4):
            y = .2*i
            w = m.sqrt(.69**2-y*y)
            pipe((-w, y, .935), (w, y, .935), .026, steel)
    elif role == 'junction':
        drum(0, 0, .46, .22, .82, steel)
        for i in range(16):
            a = m.pi*i/8
            box((.79*m.cos(a), .79*m.sin(a), .62), (.19, .13, .2), iron, a)
        for x, mat in ((-.79, red), (.79, green)):
            drum(x, -.52, .23, .56, .075, black)
            drum(x, -.52, .79, .16, .092, mat)
    else:
        for i in range(5):
            pipe((-.58, -.35+i*.15, .55), (.58, -.35+i*.15, .55), .065, copper)
    drum(0, 0, .5, .57, .33, iron)
    drum(0, 0, 1.07, .08, .37, yellow)
    render(role, 4)


def wrist(direction, frame, returning):
    start('Counterbalanced arm')
    a = 'enws'.index(direction)*m.pi/2
    # Keep both hooks in separate lanes until they meet and trade buckets.
    t = .5-.5*m.cos(m.pi*min(frame/18, 1))
    reach = 3*t
    def point(x, y, z):
        return Vector((x*m.cos(a)-y*m.sin(a), x*m.sin(a)+y*m.cos(a), z))
    pivot = point(0, 0, 1.15)
    knuckle = point(reach*.52-.55*(1-t), .15*t, 3.08-.32*t)
    hook = point(reach, .41*t, 2.35+.32*m.sin(m.pi*t))
    swivel = min(1, max(0, (frame-14)/4))
    pickup = point(reach, (.41-.82*swivel if returning else .41)*t, hook.z)
    if swivel:
        pipe(hook, hook-point(0, .82*swivel, 0), .068, steel)
    for j in (-1, 1):
        off = point(0, j*.11, 0)
        pipe(pivot+off, knuckle+off, .105, iron, 8)
        pipe(knuckle+off, hook+off, .088, yellow, 8)
        pipe(pivot+off*1.6, pivot.lerp(knuckle, .62)+off*1.6, .07, copper)
        pipe(pivot.lerp(knuckle, .6)+off*1.6, knuckle+off*1.6, .04, steel)
        foot = pickup+point(.105*m.sin(t*m.pi*2), j*.28, -.58)
        pipe(pickup+off, foot, .036, steel)
        pipe(foot, foot+point(0, 0, .105), .052, yellow)
    for p in (pivot, knuckle, hook):
        delta = point(0, .22, 0)
        pipe(p-delta, p+delta, .16, yellow)
        pipe(p-delta*1.12, p+delta*1.12, .09, black)
        pipe(p-delta*1.2, p+delta*1.2, .058, steel, 6)
    x, y, z = pickup+point(.105*m.sin(t*m.pi*2), 0, -.62)
    drum(x, y, z-.44, .44, .24, iron, sides=10, top=.35)
    drum(x, y, z-.13, .06, .347, yellow)
    drum(x, y, z-.03, .065, .37, steel)
    drum(x, y, z+.035, .01, .31, black)
    if frame == 0 and direction == 'e':
        b.ops.wm.save_as_mainfile(filepath=str(out/'wrist.blend'))
    dx, dy, _ = point(1.125 if direction == 's' else 1.5, 0, 0)
    key = ('back-' if returning else '')+direction+str(frame)
    render(key, 6, (dx, -dy-1.25))
    start('Load')
    for i, j, h in ((-.12, .05, .24), (.12, .085, .31), (0, -.12, .19)):
        box((x+i, y+j, z+h/2), (.22, .21, h), load, .32+i)
    render('load-'+key, 6, (dx, -dy-1.25))


if 'e' in ''.join(args[1:]):
    for name in ('arm', 'station', 'junction'):
        pedestal(name)
for d in ''.join(args[1:]):
    for f in range(19):
        wrist(d, f, False)
        if f > 14:
            wrist(d, f, True)

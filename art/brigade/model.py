"""Shared Blender primitives for the brigade and its inventory icon."""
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
    block(-.65, 0, .5, (.48, .98, .5), iron)
    for i in range(-2, 3):
        block(-.68, i*.17, .72, (.45, .075, .18), copper)
    for z, h, r, mat in ((.42, .22, .55, black), (.64, .09, .54, steel),
                         (.73, .24, .44, iron), (.97, .08, .39, copper)):
        drum(0, 0, z, h, r, mat)
    for i in range(8):
        drum(.46*m.cos(i*m.pi/4), .46*m.sin(i*m.pi/4), .72, .08, .06, black, sides=6)

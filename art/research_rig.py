"""Shared Blender lighting, materials and camera for technology icons."""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent / 'brigade'))
import model
from model import b, worn, m, iron, black, steel, copper, out

# Warm castings, pale rubbed contact edges, small areas of surviving paint.
paint = worn('Chipped ochre', (.85,.36,.027))
brass = worn('Rubbing brass', (.96,.50,.078))
cream = worn('Nickel', (.91,.82,.65))
slate = worn('Parkerized steel', (.175,.165,.141))
scene = b.context.scene
scene.world.color = (.27,.30,.335)
sun = next(obj for obj in scene.objects if obj.type=='LIGHT')
sun.rotation_euler = (.93,0,.94)
sun.data.energy = 5.9
b.ops.object.light_add(type='AREA', location=(1.6,2.2,2.65))
rim=b.context.object
rim.rotation_euler=(-rim.location).to_track_quat('-Z','Y').to_euler()
rim.data.energy,rim.data.size=92,1.8
rim.data.color=(.80,.89,1)
for mat in (paint,brass,cream,slate,iron,steel,copper,black):
    nodes = mat.node_tree.nodes
    noise = nodes.get('Noise Texture')
    ramp = nodes.get('Color Ramp').color_ramp
    ramp.elements[0].position,ramp.elements[1].position = .31,.48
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


def render(name, angle, height, size):
    scene.camera.rotation_euler.x = angle
    scene.camera.location = (0, -50*m.sin(angle), height+50*m.cos(angle))
    scene.camera.data.ortho_scale = size
    scene.render.filepath = str(out/f'{name}.png')
    b.ops.wm.save_as_mainfile(filepath=str(out/f'{name}.blend'), compress=True)
    b.ops.render.render(write_still=True)
    for obj in [*model.root.children, model.root]:
        b.data.objects.remove(obj, do_unlink=True)


scene.render.resolution_x = scene.render.resolution_y = 640
scene.cycles.samples = 48
scene.render.image_settings.color_mode = 'RGBA'

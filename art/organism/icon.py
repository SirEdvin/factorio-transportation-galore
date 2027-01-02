"""Blender 4.0.2: blender -b art/organism/Tissue.blend -P art/organism/icon.py -- OUTPUT_DIRECTORY
python3 art/brigade/pack-icons.py transportation-galore/factory-organism/art OUTPUT_DIRECTORY/core-icon.png
"""
from pathlib import Path
import bpy as b, sys, math
out=Path(sys.argv[-1]);out.mkdir(exist_ok=True,parents=True)
s=b.context.scene
# A shorter, broad heart with the upper loop, front pistons and both clamps
# unobstructed. Small dangling roots read as noise in an inventory slot.
for o in b.data.collections['Ventricle'].objects:
    if o.type=='CURVE':
        radius=o.data.bevel_depth
        if abs(radius-.105)<.001 or abs(radius-.082)<.001 or radius<.035:o.hide_render=True
        elif radius>.11:o.data.bevel_depth*=1.24
    elif o.type=='MESH' and o.active_material.name=='Amber plasma': o.scale*=1.3
for name in ['Restraints','Ventricle']:
    o=b.data.objects[name+' origin'];o.scale.y=1.13;o.rotation_euler.z=-.26
v=b.data.objects['Ventricle origin'];v.scale.x=1.08;v.scale.z=1.07
for name in ['Cardiac wall','Root mantle','Blood vessel']:
    nd=b.data.materials[name].node_tree.nodes
    for node in nd:
        if node.type=='VALTORGB':
            for i,e in enumerate(node.color_ramp.elements):
                r,g,bl,a=e.color;e.color=(r*1.65,g*.75,bl*.75,a)
        if node.type=='BUMP':node.inputs['Strength'].default_value=.31
s.camera.rotation_euler.x=.87;s.camera.location=(0,-50*math.sin(.87),.65+50*math.cos(.87))
s.camera.data.ortho_scale=5
s.render.resolution_x=s.render.resolution_y=480;s.cycles.samples=24
s.view_settings.exposure=.58
b.ops.object.light_add(type='AREA',location=(1.9,1.9,3.8));lamp=b.context.object
lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler();lamp.data.energy=155;lamp.data.size=2;lamp.data.color=(.72,.87,1)
s.render.filepath=str(out/'core-icon.png')
b.ops.wm.save_as_mainfile(filepath=str(out/'Core-icon.blend'),compress=True)
b.ops.render.render(write_still=True)
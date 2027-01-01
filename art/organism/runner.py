"""Render just the reinforcing strand from Runner.blend. See germinate.py."""
from pathlib import Path
import sys

import bpy

scene = bpy.context.scene
out = Path(sys.argv[-1])
out.mkdir(parents=True, exist_ok=True)
for name in ('Seeker', 'Runner'):
    group = bpy.data.collections[name]
    group.hide_render = group.hide_viewport = name != 'Runner'
scene.camera.data.ortho_scale = 8
scene.render.resolution_x = 1024
scene.render.resolution_y = 256
scene.render.filepath = str(out / 'Runner.png')
bpy.ops.render.render(write_still=True)

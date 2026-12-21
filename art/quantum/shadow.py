import bpy as b
from pathlib import Path
s=b.context.scene
assert s.camera and len(b.data.objects['vault'].children)>100
for ob in s.objects:
    if ob.type=='MESH': ob.visible_camera=False
b.ops.mesh.primitive_plane_add(size=20)
b.context.object.is_shadow_catcher=True
s.render.filepath=str(Path(b.data.filepath).with_name('shadow.png'))
s.cycles.samples=16
b.ops.render.render(write_still=True)

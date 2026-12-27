import bpy as b
import math as m
s=b.context.scene
assert not [i for i in b.data.images if i.source=='FILE' and i.filepath]
for d in 'nesw':
    b.data.objects['Swivel'].rotation_euler.z='enws'.index(d)*m.pi/2
    s.render.filepath='//crane-'+d+'.png'
    b.ops.render.render(write_still=True)

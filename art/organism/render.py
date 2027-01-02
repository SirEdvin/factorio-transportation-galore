import bpy as b, sys, math
from pathlib import Path
s=b.context.scene;out=Path(sys.argv[-1]);out.mkdir(exist_ok=True)
assert s.camera and not [i for i in b.data.images if i.source=='FILE' and i.filepath and not i.packed_file]
names=['Fenestrated', 'Braid', 'Fan', 'Mycelium', 'Gall', 'Gills', 'Carapace', 'Lace', 'Corm']
def render(name):
    s.render.filepath=str(out/(name+'.png'));b.ops.render.render(write_still=True)
for n in names+['Restraints','Ventricle']:
    assert len(b.data.collections[n].objects)>25
    print('ROLE',n,len(b.data.collections[n].objects))
s.cycles.samples=10
act=b.data.objects['Ventricle origin']
for j in range(4):
    act.scale=(1+.012*j,(1+.006*j)*math.sqrt(2),1+.014*j)
    render('core0' if not j else 'beat'+str(j))
act.scale=(1,math.sqrt(2),1)
from mathutils import Matrix
for j in range(1,4):
    for r in ['Restraints','Ventricle']:
        for o in b.data.objects[r+' origin'].children:
            x,y,z=o.location;o.location=(y,-x,z)
            o.rotation_euler=(Matrix.Rotation(-math.pi/2,3,'Z')@o.rotation_euler.to_matrix()).to_euler()
    render('core'+str(j))
for name in ['Restraints','Ventricle']:b.data.collections[name].hide_render=True
s.camera.data.ortho_scale=10
s.render.resolution_x=960;s.render.resolution_y=576
s.cycles.samples=6
for i,name in enumerate(names):
    group=b.data.collections[name];group.hide_viewport=False;group.hide_render=False
    for state in ['rest','full']:
        active=state=='full'
        for mat,e in [('Muscular cord',.29),('Capillary lumen',.65),('Blood vessel',.56),('Cardiac wall',.39)]:
            m=b.data.materials[mat];bs=m.node_tree.nodes['Principled BSDF']
            bs.inputs['Emission Strength'].default_value=e if active else 0
        if active:
            for o in group.objects:
                if o.type=='CURVE':o.data.bevel_depth*=1.33 if o.data.bevel_depth>.059 else 1.13
                elif o.type=='MESH':o.scale.x*=1.09;o.scale.y*=1.16;o.scale.z*=1.27
        render(name+state)
    group.hide_render=True

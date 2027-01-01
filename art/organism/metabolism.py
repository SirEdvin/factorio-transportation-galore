"""Run each LEVEL (1, 2, 3) in a fresh Blender session:
blender -b art/organism/Tissue.blend -t 4 --python-exit-code 1 -P art/organism/metabolism.py -- LEVEL OUT
python3 art/pack-research.py transportation-galore/factory-organism/art OUT/metabolism-*.png
"""
import sys,math
from pathlib import Path
import bpy as b
from math import sin,cos,pi
out=Path(sys.argv[-1]);out.mkdir(exist_ok=True,parents=True)
s=b.context.scene
from mathutils import Vector
level=int(sys.argv[-2]);assert level in [1,2,3]
# Put the same living chamber on an exposed perfusion rack.
b.data.collections['Restraints'].hide_render=True
v=b.data.objects['Ventricle origin'];v.scale=(1.11,1.05,1.12);v.rotation_euler.z=-.29
v.location=(-.46 if level==1 else 0,.27 if level<3 else .57,.19 if level<3 else .43)
for o in b.data.collections['Ventricle'].objects:
    if o.type=='CURVE' and (abs(o.data.bevel_depth-.082)<.001 or abs(o.data.bevel_depth-.105)<.001):o.hide_render=True
for name in ['Cardiac wall','Root mantle','Blood vessel','Muscular cord','Capillary lumen']:
    for node in b.data.materials[name].node_tree.nodes:
        if node.type=='VALTORGB':
            for e in node.color_ramp.elements:
                red,green,blue,a=e.color;e.color=(red*1.52,green*.86,blue*.86,a)
        if node.type=='BUMP':node.inputs['Strength'].default_value=.43
steel,iron,dark,brass,rust,vein,cord,red,hide,spur=[b.data.materials[n] for n in ('Rubbed steel','Cast iron','Hose','Saffron enamel','Copper','Blood vessel','Muscular cord','Capillary lumen','Root mantle','Calcified sheath')]
coll=b.data.collections.new('Perfusion manifold');s.collection.children.link(coll)
b.context.view_layer.active_layer_collection=b.context.view_layer.layer_collection.children[coll.name]
def rope(points,r,mat,widths=None):
    cv=b.data.curves.new(mat.name,'CURVE');cv.dimensions='3D';cv.bevel_depth=r;cv.bevel_resolution=4;cv.resolution_u=8;cv.use_fill_caps=True
    line=cv.splines.new('BEZIER');line.bezier_points.add(len(points)-1)
    for j,(pt,p) in enumerate(zip(line.bezier_points,points)):
        pt.co=p;pt.handle_left_type=pt.handle_right_type='AUTO';pt.radius=widths[j] if widths else 1
    o=b.data.objects.new(mat.name,cv);coll.objects.link(o);cv.materials.append(mat)


teal=b.data.materials['Sea green enamel'];amber=b.data.materials['Amber plasma']

def cyl(p,q,r,mat,sides=36,edge=.016):
    p,q=Vector(p),Vector(q);d=q-p
    b.ops.mesh.primitive_cylinder_add(vertices=sides,radius=r,depth=d.length,location=(p+q)*.5)
    o=b.context.object;o.rotation_euler=d.to_track_quat('Z','Y').to_euler();o.data.materials.append(mat)
    m=o.modifiers.new('Turned lip','BEVEL');m.width=edge;m.segments=2

def drum(x,y,z,r,h,mat,sides=36):cyl((x,y,z-h/2),(x,y,z+h/2),r,mat,sides)

def pump(x,y,z,lean,size):
    axis=Vector((lean,.05,1)).normalized();side=Vector((axis.z,0,-axis.x)).normalized();p=Vector((x,y,z))
    def at(t,u=0,v=0):return p+size*(axis*t+side*u+Vector((0,v,0)))
    def disk(t,r,h,mat,n=36):cyl(at(t-h/2),at(t+h/2),r*size,mat,n)
    disk(.84,.34,1.56,iron);disk(.12,.47,.21,steel,12);disk(.26,.425,.15,teal)
    disk(.87,.339,.99,dark);disk(.39,.46,.115,steel);disk(1.37,.46,.12,steel)
    # Amber bellows between steel tie rods.
    for k in range(5):
        disk(.53+k*.175,.386,.144,amber);disk(.607+k*.175,.403,.043,rust)
    for j in range(4):
        u,v=.38*cos(pi/4+pi*j/2),.38*sin(pi/4+pi*j/2)
        cyl(at(.36,u,v),at(1.54,u,v),.048*size,steel,14)
        cyl(at(1.52,u,v),at(1.64,u,v),.075*size,iron,6)
    disk(1.48,.409,.15,teal);disk(1.62,.31,.16,steel);disk(1.72,.24,.14,dark,8)
    disk(1.78,.197,.125,rust,8)
    d=1 if x>0 else -1
    start=at(1.82);end=Vector((vheart.x+d*.56,vheart.y-.2,vheart.z+1.6))
    if lean==0: end=Vector((.21,-.19,1.37))
    mid=[at(2.16),start.lerp(end,.48)+Vector((0,.24,.64))]
    path=[start,*mid,end];rope(path,.151*size,vein,[.95,1.05,1.17,1.39])
    rope([p+Vector((-.058,-.1,.07)) for p in path],.038*size,red,[.04,1.1,1.4,.09])
    path=[at(.16),at(.16,.33*d,-.04),(x+.34*d,y-.36,z-.09),(x*.59,y-.69,z-.01),(vheart.x+d*.32,vheart.y-.58,vheart.z+.51)]
    if lean==0:path=[at(.08),(-.21,y-.18,z-.05),(-.52,y-.25,z+.02),(-.65,y+.09,z+.27),(-.36,-.16,.83)]
    rope(path,.135,hide);rope([Vector(p)+Vector((.035,-.08,.063)) for p in path],.07,cord)

vheart=v.location.copy()
for z,r,h,mat in [(.02,.85,.25,iron),(.14,1.14,.16,steel),(.28,1.05,.17,teal),(.39,1.11,.087,rust)]:
    drum(vheart.x,vheart.y,vheart.z+z,r,h,mat,16)
for k in range(9):
    ang=pi*k/8;x=vheart.x+1.04*cos(ang);y=vheart.y-1.04*sin(ang)
    drum(x,y,vheart.z+.37,.077,.15,steel,6)
if level==1:pump(1.02,-.64,.12,.19,1.19)
else:
    for d in [-1,1]:pump(d*1.12,-.35,.13,d*(.23 if level==2 else .38),1 if level==2 else .94)
    if level==3:pump(0,-1.13,-.14,0,.82)
s.camera.rotation_euler.x=.99;s.camera.location=(0,-50*sin(.99),.99+50*cos(.99));s.camera.data.ortho_scale=5.65
s.render.resolution_x=s.render.resolution_y=720;s.cycles.samples=18;s.view_settings.exposure=.49
b.ops.object.light_add(type='AREA',location=(1.5,2.9,3.8));lamp=b.context.object
lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler();lamp.data.energy=155;lamp.data.size=2;lamp.data.color=(.72,.87,1)
s.render.filepath=str(out/f'metabolism-{level}.png');b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(out/f'Metabolism-{level}.blend'),compress=True);b.ops.render.render(write_still=True)
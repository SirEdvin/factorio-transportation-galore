"""blender -b art/organism/Tissue.blend -t 4 --python-exit-code 1 -P art/organism/research.py -- OUT
python3 art/pack-research.py transportation-galore/factory-organism/art OUT/organism.png
"""
import sys,math
from pathlib import Path
import bpy as b
from math import sin,cos,pi
out=Path(sys.argv[-1]);out.mkdir(exist_ok=True,parents=True)
s=b.context.scene
# Set the incubation cage above a storage chest; an unbroken bundle curls down to grip the foot.
for name in ['Ventricle','Restraints']:
    g=b.data.objects[name+' origin'];g.scale.y=1.08;g.location=(-.61,.76,0);g.rotation_euler.z=.28
for o in b.data.collections['Ventricle'].objects:
    if o.type=='CURVE' and abs(o.data.bevel_depth-.082)<.001:o.hide_render=True
for name in ['Cardiac wall','Root mantle','Blood vessel','Muscular cord','Capillary lumen']:
    for node in b.data.materials[name].node_tree.nodes:
        if node.type=='VALTORGB':
            for e in node.color_ramp.elements:
                red,green,blue,a=e.color;e.color=(red*1.52,green*.86,blue*.86,a)
        if node.type=='BUMP':node.inputs['Strength'].default_value=.43
steel,iron,dark,brass,rust,vein,cord,red,hide,spur=[b.data.materials[n] for n in ('Rubbed steel','Cast iron','Hose','Saffron enamel','Copper','Blood vessel','Muscular cord','Capillary lumen','Root mantle','Calcified sheath')]
coll=b.data.collections.new('Storage graft');s.collection.children.link(coll)
b.context.view_layer.active_layer_collection=b.context.view_layer.layer_collection.children[coll.name]
b.ops.object.empty_add(location=(1.03,-1.23,0));chest=b.context.object;chest.name='Ribbed steel store';chest.rotation_euler.z=-.29

def box(x,y,z,w,d,h,mat,bevel=.032):
    b.ops.mesh.primitive_cube_add(size=1,location=(x,y,z));o=b.context.object;o.parent=chest;o.dimensions=(w,d,h)
    b.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mat)
    m=o.modifiers.new('Cast edge','BEVEL');m.width=bevel;m.segments=3

def rope(points,r,mat,widths=None,local=False):
    cv=b.data.curves.new(mat.name,'CURVE');cv.dimensions='3D';cv.bevel_depth=r;cv.bevel_resolution=4;cv.resolution_u=8;cv.use_fill_caps=True
    line=cv.splines.new('BEZIER');line.bezier_points.add(len(points)-1)
    for j,(pt,p) in enumerate(zip(line.bezier_points,points)):
        pt.co=p;pt.handle_left_type=pt.handle_right_type='AUTO';pt.radius=widths[j] if widths else 1
    o=b.data.objects.new(mat.name,cv);coll.objects.link(o);cv.materials.append(mat)
    if local:o.parent=chest

box(0,0,.52,1.56,1.21,.95,iron,.065)
for z,w,h,mat in [(.09,1.72,.17,dark),(.2,1.71,.12,steel),(.85,1.7,.1,dark),(.98,1.74,.19,steel),(1.08,1.59,.05,dark)]:box(0,0,z,w,1.34,h,mat)
for side in [-1,1]:
    for d in [-1,1]:box(.735*side,.56*d,.55,.175,.184,.75,steel)
    box(.795*side,0,.57,.12,.17,.59,iron)
    box(.68*side,0,1.15,.12,1.31,.15,steel)
for k in range(-2,3):
    x=.239*k;box(x,0,1.13,.185,1.21,.13,steel if k%2==0 else iron)
    box(x,-.615,.53,.083,.061,.55,dark)
box(0,-.689,.816,.39,.121,.32,iron);box(0,-.77,.825,.245,.09,.19,brass)
for x in [-.58,.58]:box(x,-.686,.987,.108,.07,.092,dark)
# Uneven sinews divide along the corners rather than crossing the chest lid.
path=[(-.88,-.03,.47),(-1.22,-.53,.39),(-1.71,-.91,.29),(-1.78,-1.46,.22),(-1.33,-1.9,.21),(-.74,-1.94,.18),(-.19,-1.69,.2),(.26,-1.57,.23)]
rope(path,.24,hide,[1.34,1,1.17,.89,1.29,.95,.97,.88])
for j in range(7):
    pts=[];widths=[]
    for k,(x,y,z) in enumerate(path):
        u=path[max(0,k-1)];v=path[min(len(path)-1,k+1)];ang=math.atan2(v[1]-u[1],v[0]-u[0])+pi/2
        theta=j*.51+.64*sin(k*2+j*.21);off=.245*cos(theta)
        pts.append((x+off*cos(ang),y+off*sin(ang),z+.21*sin(theta)))
        widths.append(.92+.26*sin(2*k+j*.44))
    rope(pts,.083 if j%2==0 else .061,[cord,vein,red,hide,vein,cord,red][j],widths)
for j in range(3):
    x=-1.5+j*.33
    rope([(x,-1.84,.2),(x-.05,-2.14,.19),(x+.09,-2.35-.13*j,.13),(x+.31,-2.48-.12*j,.06)],.09,cord,[1.5,1.15,.55,.04])
    rope([(x-.04,-2.11,.18),(x-.22,-2.29,.12),(x-.28,-2.49,.07)],.052,vein,[1.2,.65,.02])
for j,material in enumerate([vein,cord,hide,red]):
    z=.18+j*.078
    rope([(-1.24,-.56,.21),(-.99,-.67,z),(-.63,-.83,z+.09),(-.12,-.79,z+.014),(.51,-.75,z+.12),(.85,-.56,z+.22),(.94,-.11,z+.11)],.112-j*.012,material,[1.48,1.26,1,.97,.86,.54,.035],True)
for x,d in [(-.75,-1),(-.47,1),(.34,1),(.64,1)]:
    rope([(x,-.83,.29),(x+.09*d,-.82,.52),(x+.15*d,-.76,.75),(x+.28*d,-.71,1.06)],.073,vein,[1.5,1.06,.7,.04],True)
    rope([(x+.08*d,-.82,.54),(x-.03*d,-.76,.67),(x-.13*d,-.71,.78)],.04,red,[1.2,.67,.04],True)
rope([(-1.49,-1.69,.24),(-1.19,-1.3,.24),(-.62,-1.29,.29),(-.05,-1.51,.3),(.25,-1.38,.22)],.098,cord,[1.5,.9,1.1,.92,.17])
s.camera.rotation_euler.x=.79;s.camera.location=(0,-50*sin(.79),.39+50*cos(.79));s.camera.data.ortho_scale=5.75
s.render.resolution_x=s.render.resolution_y=720;s.cycles.samples=28;s.view_settings.exposure=.49
b.ops.object.light_add(type='AREA',location=(1.5,2.9,3.8));lamp=b.context.object
lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler();lamp.data.energy=155;lamp.data.size=2;lamp.data.color=(.72,.87,1)
s.render.filepath=str(out/'organism.png');b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(out/'Organism.blend'),compress=True);b.ops.render.render(write_still=True)
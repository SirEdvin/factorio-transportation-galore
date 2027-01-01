"""Run each LEVEL (1, 2) in a fresh Blender session:
blender -b art/organism/Tissue.blend -t 4 --python-exit-code 1 -P art/organism/growth.py -- LEVEL OUT
python3 art/pack-research.py transportation-galore/factory-organism/art OUT/growth-*.png
"""
import sys,math
from pathlib import Path
import bpy as b
from math import sin,cos,pi
out=Path(sys.argv[-1]);out.mkdir(exist_ok=True,parents=True)
s=b.context.scene
from mathutils import Vector
level=int(sys.argv[-2]);assert level in [1,2]
for name in ['Ventricle','Restraints']:b.data.collections[name].hide_render=True
for name in ['Cardiac wall','Root mantle','Blood vessel','Muscular cord','Capillary lumen']:
    for node in b.data.materials[name].node_tree.nodes:
        if node.type=='VALTORGB':
            for e in node.color_ramp.elements:
                red,green,blue,a=e.color;e.color=(red*1.52,green*.86,blue*.86,a)
        if node.type=='BUMP':node.inputs['Strength'].default_value=.43
steel,iron,dark,brass,rust,vein,cord,red,hide,spur=[b.data.materials[n] for n in ('Rubbed steel','Cast iron','Hose','Saffron enamel','Copper','Blood vessel','Muscular cord','Capillary lumen','Root mantle','Calcified sheath')]
coll=b.data.collections.new('Tendril accelerator');s.collection.children.link(coll)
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

# The upgrade drives a single tip; it never creates two independent branches.
import random
random.seed(81)
scar=b.data.materials['Graft margin']

def bulb(p,rad,material,tilt=0):
    b.ops.mesh.primitive_uv_sphere_add(segments=28,ring_count=20,location=p)
    o=b.context.object;o.scale=rad;o.rotation_euler.y=tilt;o.data.materials.append(material)
    for vert in o.data.vertices:
        x,y,z=vert.co;vert.co*=1+.044*sin(x*11+y*7-z*6)+.027*cos(y*21+z*13)
    for f in o.data.polygons:f.use_smooth=True

def bundle(path,size,widths):
    pts=list(map(Vector,path));rope(pts,size,hide,widths)
    for j in range(10):
        strand=[];taper=[]
        for k,p in enumerate(pts):
            v=(pts[min(k+1,len(pts)-1)]-pts[max(k-1,0)]).normalized()
            u=Vector((v.z,0,-v.x)).normalized();w=u.cross(v);a=2*pi*j/10+sin(1.34*k+j*.25)*.21
            strand.append(p+(.86+.12*cos(k*1.87+j))*size*widths[k]*(u*cos(a)+w*sin(a)))
            taper.append(widths[k]*(1+.17*sin(j+k*1.61)))
        rope(strand,size*(.31 if j%2 else .24),[vein,cord,red,scar,cord,vein,red,vein,cord,scar][j],taper)

def collar(center,axis,r,wide):
    axis=Vector(axis).normalized();p=Vector(center);u=Vector((axis.z,0,-axis.x)).normalized();w=u.cross(axis)
    def point(t,angle=0,dist=0):return p+r*(axis*t+(u*cos(angle)+w*sin(angle))*dist)
    def rim(t,h,d,mat,sides=36):cyl(point(t-h/2),point(t+h/2),r*d,mat,sides)
    rim(0,wide*2,1.08,iron);rim(0,wide*1.62,1.15,teal)
    for k in [-1,1]:
        rim(k*wide,.21,1.33,steel,12);rim(k*(wide+.14),.11,1.08,dark);rim(k*(wide+.21),.09,.92,rust)
    for i in range(8):
        a=i*pi/4+.17
        cyl(point(-wide-.18,a,1.13),point(wide+.18,a,1.13),r*.112,iron,6)
        cyl(point(-wide+.12,a,1.13),point(wide-.12,a,1.13),r*.14,brass if i%2==0 else steel,8)
    if level==2:
        for i in range(3):rim((i-1)*.31,.102,1.27,rust)

x=-1.24
for z,rad,height,mat in [(.02,.94,.18,iron),(.16,1.09,.19,steel),(.32,.89,.23,teal),(.47,.80,.13,rust),(.57,.74,.12,dark)]:
    drum(x,0,z,rad,height,mat,16)
for i in range(10):
    a=i*2*pi/10;drum(x+.951*cos(a),.951*sin(a),.28,.092,.13,iron,6)
for j in range(3):
    off=.3*j
    rope([(x-.5+off,-.27,.65),(x-.66+off,-.52,.47),(x-.46+off,-.88,.21),(x-.61+off,-1.23,.09),(x-.29+off,-1.5,.04)],.091,cord if j!=1 else vein,[1.6,1.25,1,.65,.02])
if level==1:
    path=[(x,0,.46),(-1.25,0,.93),(-1.15,0,1.46),(-.74,-.03,1.94),(-.09,-.07,2.1),(.48,-.12,2.05),(1.02,-.16,2.19),(1.37,-.21,2.53)]
    collar(path[2],(.42,0,1),.573,.37)
else:
    path=[(x,0,.4),(-1.16,0,.79),(-.88,-.02,1.12),(-.41,-.09,1.41),(.08,-.14,1.65),(.49,-.18,1.99),(.91,-.22,2.42),(1.19,-.24,2.79)]
    collar(path[2],(.98,-.1,.81),.557,.53);collar(path[5],(.84,-.07,.93),.484,.49)
    for i in range(2):
        rope([(-1.39+i*.18,.22,.46),(-1.45+i*.21,.19,1.64),(-1.03+i*.24,.1,2.18),(-.33,.12,2.27+i*.19),(.42,.06,2.25+i*.06)],.105 if i else .144,vein if i else cord,[1.4,1.01,.99,.92,1.37])
bundle(path,.443,[1.35,1.16,1.04,.98,1.01,.89,.72,.56])
# A hooked bud with fine branching feelers and a pale, mineralized leading edge.
p=Vector(path[-1]);axis=Vector((.56,-.1,.83)).normalized();side=Vector((axis.z,0,-axis.x))
bulb(p,(.311,.312,.519),vein,.62)
for j in range(-2,3):
    v=p+side*j*.134+Vector((0,-.17-.065*cos(j),0))
    rope([p-axis*.33,v,v+.25*axis,v+.54*axis+side*.095,v+.76*axis+side*.251],.097,spur if j%2==0 else red,[1.15,1.13,1,.47,.03])
for j in [-1,1]:
    q=p-axis*.22+side*j*.18
    pts=[q,q+side*j*.29+axis*.13,q+side*j*.56+axis*.32,q+side*j*.59+axis*.69,q+side*j*.47+axis*.84]
    rope(pts,.114,vein,[1.38,1,.75,.49,.01])
    rope([pts[2],pts[2]+side*j*.22+axis*.08,pts[2]+side*j*.27+axis*.32],.071,cord,[1,.71,.01])
for j in range(4):
    pos=Vector(path[3]).lerp(Vector(path[4]),j/3)+Vector((.04,-.405,.01))
    bulb(pos,(.118,.114,.149),amber if j==2 else vein,.51)
for j,k in enumerate([3,4,6]):
    p=Vector(path[k]);q=p+Vector((.19,-.33,-.28))
    rope([p,q,q+Vector((.22,-.1,-.28)),q+Vector((.18,-.2,-.55)),q+Vector((.31,-.23,-.71))],.098,cord,[1.6,1.2,.83,.49,.01])
    rope([q,q+Vector((.38,-.1,-.18)),q+Vector((.57,-.09,-.12))],.059,vein,[1.14,.67,.01])
s.camera.rotation_euler.x=.99;s.camera.location=(0,-50*sin(.99),1.44+50*cos(.99));s.camera.data.ortho_scale=5.95
s.render.resolution_x=s.render.resolution_y=720;s.cycles.samples=18;s.view_settings.exposure=.49
b.ops.object.light_add(type='AREA',location=(1.5,2.9,3.8));lamp=b.context.object
lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler();lamp.data.energy=155;lamp.data.size=2;lamp.data.color=(.72,.87,1)
s.render.filepath=str(out/f'growth-{level}.png');b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(out/f'Growth-{level}.blend'),compress=True);b.ops.render.render(write_still=True)
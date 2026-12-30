"""Render a base-game shell and a registered fracture. Keep both full canvases."""
from pathlib import Path
import sys
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'brigade'))
import model as kit
from model import b, s, m, out, finish

kit.start('Amber shell')
kit.root.scale.y=1
kit.root.rotation_mode='YXZ'
kit.root.rotation_euler=(-m.pi/4,.77,0)
s.cycles.samples=16
s.camera.data.ortho_scale=64
s.render.resolution_x=s.render.resolution_y=640

def material(name,color,light=0):
    mat=b.data.materials.new(name)
    mat.use_nodes=True
    shader=mat.node_tree.nodes['Principled BSDF']
    shader.inputs['Base Color'].default_value=(*color,1)
    shader.inputs['Roughness'].default_value=.32
    if light:
        shader.inputs['Emission Color'].default_value=(*color,1)
        shader.inputs['Emission Strength'].default_value=light
    return mat

wax=material('Honey amber',(.82,.273,.026))
edge=material('Raised lip',(1,.64,.206),.15)
seam=material('Recess',(.19,.035,.005))
# Swept, overlapping shell plates, narrowing towards the lower end.
profile=[(-25,0),(-24,5),(-22,8),(-20,10),(-19,11),(-18,10),
         (-17,12),(-14,14),(-10,15),(-9,15.5),(-8,14),(-7,16),
         (-3,17),(1,17.4),(2,17.8),(3,16),(4,17.6),(10,17),
         (13,16),(14,14),(15,15),(19,13.4),(22,10),(24,6),(25,0)]
verts=[];faces=[]
for j,(z,r) in enumerate(profile):
    for i in range(96):
        a=i*m.tau/96
        h=z+(.55*m.sin(4*a+j*.14)+.49*m.sin(7*a)+1.4*m.sin(a))*r/17
        radius=r*(1+.025*m.sin(8*a+.052*z))
        verts.append((radius*m.cos(a),radius*m.sin(a),h))
        if j:
            k=j*96+i;n=j*96+(i+1)%96
            faces.append((k-96,n-96,n,k))
mesh=b.data.meshes.new('Shell plates')
mesh.from_pydata(verts,[],faces)
shell=b.data.objects.new('Base game only',mesh)
s.collection.objects.link(shell)
shell.parent=kit.root
for mat in (wax,edge,seam): mesh.materials.append(mat)
for face in mesh.polygons:
    j=face.index//96
    face.material_index=1 if j in (3,8,13,17,20) else 2 if j in (4,9,14,18) else 0
    face.use_smooth=True
bevel=shell.modifiers.new('Soft lips','SUBSURF')
bevel.render_levels=2
# Separate foreground on the same 64-pixel grid as Factorio's item icon.
kit.start('Shell fracture')
kit.root.scale.y=1
kit.root.rotation_euler.x=-m.pi/4
chip=material('Chipped rim',(1,.75,.34),1.5)
dark=material('Open split',(.014,.002,.001))
for path in [[(19,22,.15),(27,27,1),(24,31,.85),(32,34,1),(31,39,.63),(38,42,.06)],
             [(32,34,.78),(36,29,.63),(39,30,.4),(43,25,.04)]]:
    for mat,width,offset,depth in [(chip,1.92,1.0,-26),(dark,1.72,0,-29)]:
        curve=b.data.curves.new(mat.name,'CURVE')
        curve.dimensions='3D';curve.bevel_depth=width;curve.bevel_resolution=3
        curve.materials.append(mat)
        obj=b.data.objects.new(mat.name,curve)
        s.collection.objects.link(obj);obj.parent=kit.root
        line=curve.splines.new('POLY');line.points.add(len(path)-1)
        for p,(x,y,r) in zip(line.points,path):
            p.co=(x-32+offset,depth,32-y-offset,1);p.radius=r

def render(name):
    s.render.filepath=str(out/(name+'.png'))
    b.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
    b.ops.render.render(write_still=True)

kit.root.hide_render=True
for obj in kit.root.children: obj.hide_render=True
render('egg-icon')
shell.hide_render=True
kit.root.hide_render=False
for obj in kit.root.children: obj.hide_render=False
render('egg-crack')

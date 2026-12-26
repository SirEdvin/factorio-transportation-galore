"""blender -b -t 3 --python-exit-code 1 -P art/brigade/reach.py -- frames"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from model import start, drum, pipe, box, render, b, m, iron, steel, black, yellow, copper, load, s, out
import model
s.cycles.samples=12

def save(key,size,offset=(0,0)):
    s.camera.data.ortho_scale=size
    s.render.resolution_x=s.render.resolution_y=64*size
    s.camera.location=(offset[0],-50-offset[1]/m.sqrt(2),50-offset[1]/m.sqrt(2))
    b.ops.wm.save_as_mainfile(filepath=str(out/(key+'.blend')),compress=True,copy=True)
    render(key,size,offset)

# Three-tile hydraulic section with a polished pushrod under the beam.
for inner in (True,False):
    start('Heel' if inner else 'Jib')
    box((0,0,0),(2.98,.38,.32),iron if inner else yellow)
    box((-.32,0,.175),(1.96,.29,.04),steel if inner else yellow)
    for x in (-1.24,.32,1.25):
        box((x,0,0),(.14,.435,.395),black if x>0 else copper)
    for side in (-1,1):
        pipe((-1.37,.19*side,.11),(-.98,.32*side,.14),.055,iron)
        pipe((-.98,.32*side,.14),(.98,.32*side,.14),.052,yellow if inner else steel)
        pipe((.98,.32*side,.14),(1.4,.15*side,.1),.055,iron)
    pipe((-1.34,-.13,-.09),(-1.07,-.41,-.09),.094,iron)
    pipe((-1.07,-.41,-.09),(.12,-.41,-.09),.125,copper)
    pipe((.04,-.41,-.09),(.19,-.41,-.09),.147,black)
    pipe((.19,-.41,-.09),(1.22,-.41,-.09),.077,steel)
    pipe((1.22,-.41,-.09),(1.4,-.14,-.09),.09,iron)
    save('heel' if inner else 'jib',4)

start('Capped knuckle')
for z,h,r,mat in ((-.23,.27,.325,black),(.04,.12,.30,yellow),(.16,.06,.215,iron),(.22,.06,.14,steel)):
    drum(0,0,z,h,r,mat,sides=8)
for i in range(6):
    a=i*m.pi/3
    drum(.249*m.cos(a),.249*m.sin(a),.154,.043,.036,steel,sides=6)
save('knuckle',2,(0,-.045))

start('Counterweighted bail')
for side in (-1,1):
    pipe((.1*side,0,.99),(.49*side,0,-.04),.059,steel)
    pipe((.49*side,0,-.04),(.49*side,0,.08),.09,black)
    pipe((.1*side,.03,1),(.38*side,.22,.52),.038,copper)
    pipe((.38*side,.22,.52),(.49*side,0,-.04),.038,copper)
save('bail',2)

# All ladles share one trunnion. The right edge is the narrow lip.
for j in range(4):
    start('Tilt '+str(j))
    drum(0,0,-.45,.64,.37,iron,sides=12,top=.51)
    drum(0,0,-.45,.08,.398,black)
    drum(0,0,-.27,.155,.458,yellow)
    drum(0,0,.115,.118,.549,steel)
    drum(0,0,.232,.02,.46,black)
    for side in (-1,1):
        pipe((.32,.29*side,.18),(.64,.095*side,.225),.06,steel)
    box((.49,0,.165),(.29,.25,.085),iron)
    for i in range(5):
        a=(i-2)*.52
        drum(.455*m.sin(a),-.455*m.cos(a),-.26,.11,.041,iron,sides=6)
    model.root.rotation_euler.y=j*.36
    save('ladle'+str(j),2)

start('Load')
for j in range(3):
    box((.015*j,0,.29+j*.142),(.735,.52,.139),load,.19)
for side in (-1,1):
    box((.032+side*.21,side*.039,.444),(.075,.553,.442),copper,.19)
save('bundle',2)

white=b.data.materials.new('Fluid highlights')
white.use_nodes=True
nodes=white.node_tree.nodes
emit=nodes.new('ShaderNodeEmission');emit.inputs[1].default_value=4
white.node_tree.links.new(emit.outputs[0],nodes['Material Output'].inputs[0])
start('Meniscus')
surface=b.data.materials.new('Reflected skylight')
surface.use_nodes=True
shader=surface.node_tree.nodes['Principled BSDF']
shader.inputs['Base Color'].default_value=(.82,.82,.82,1)
shader.inputs['Roughness'].default_value=.21
shader.inputs['Metallic'].default_value=.15
drum(0,0,.249,.018,.426,surface,sides=32)
for i in range(3):
    b.ops.mesh.primitive_torus_add(major_radius=.14+.112*i,minor_radius=.017,location=(.018,-.015,.264))
    model.finish(surface,0)
save('liquid',2)
start('Ripples')
for at,r,angle in ((-.32,.26,0),(.175,.18,.1)):
    for i in range(7):
        a=angle+i*.21
        pipe((r*m.sin(a)-.17,at+.08*(1-m.cos(a)),.28),(r*m.sin(a+.21)-.17,at+.08*(1-m.cos(a+.21)),.28),.018,white)
save('glint',2)
start('Falling jet')
for i in range(14):
    q=i/14
    pipe((q*1.52-.76,0,0),(q*1.52-.65,0,0),.108-.04*q,surface)
    if i>6: drum(q*1.52-.76,(-1)**i*(.1+.08*q),0,.036,.038,white)
save('jet',2)
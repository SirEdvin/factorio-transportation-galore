"""Blender 4.0: blender -b -P incubator.py -- OUTPUT_DIRECTORY"""
import sys, math, random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'brigade'))
import model as kit
from model import b, s, out, box, drum, pipe, steel, black, iron, copper, yellow, red, green, worn
from math import sin,cos,pi,sqrt
random.seed(930)
s.cycles.samples=10
s.camera.data.ortho_scale=5
s.render.resolution_x=s.render.resolution_y=480
s.render.image_settings.color_mode='RGBA'
s.render.image_settings.file_format='PNG'
s.world.color=(.32,.37,.45)
for o in s.objects:
    if o.type=='LIGHT':o.rotation_euler.z=-2.2;o.data.energy=5
b.ops.object.light_add(type='AREA',location=(-3,-4,6)); lamp=b.context.object;lamp.data.energy=180;lamp.data.shape='DISK';lamp.data.size=4
lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler()
def skin(name,c1,c2,scale=5,shine=.36,glow=0):
    mat=b.data.materials.new(name);mat.use_nodes=True
    nt=mat.node_tree;nd=nt.nodes;ln=nt.links.new
    bs=nd['Principled BSDF'];bs.inputs['Roughness'].default_value=.82
    bs.inputs['Specular IOR Level'].default_value=.16
    geo=nd.new('ShaderNodeTexCoord')
    def pore(freq,stretch):
        n=nd.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=freq;n.inputs['Detail'].default_value=4
        n.inputs['Roughness'].default_value=.64;n.inputs['Distortion'].default_value=.32
        v=nd.new('ShaderNodeVectorMath');v.operation='MULTIPLY';v.inputs[1].default_value=stretch
        ln(geo.outputs['Object'],v.inputs[0]);ln(v.outputs[0],n.inputs[0]);return n.outputs[0]
    n=pore(scale,(1,1.8,1.3));fib=pore(11,(.56,2,2.4))
    mix=nd.new('ShaderNodeMixRGB');mix.inputs[0].default_value=.38;ln(n,mix.inputs[1]);ln(fib,mix.inputs[2])
    ramp=nd.new('ShaderNodeValToRGB');a,z=ramp.color_ramp.elements;a.position=.412;z.position=.605;a.color=(*c1,1);z.color=(*c2,1)
    mid=ramp.color_ramp.elements.new(.508);mid.color=tuple(.70*x+.30*y for x,y in zip(c1,c2))+(1,)
    ln(mix.outputs[0],ramp.inputs[0]);ln(ramp.outputs[0],bs.inputs['Base Color'])
    bump=nd.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.63;bump.inputs['Distance'].default_value=.079
    ln(fib,bump.inputs['Height']);ln(bump.outputs[0],bs.inputs['Normal'])
    ln(ramp.outputs[0],bs.inputs['Emission Color']);bs.inputs['Emission Strength'].default_value=glow
    return mat
heart=skin('Cardiac wall',(.041,.009,.014),(.48,.108,.068),4.4)
root=skin('Root mantle',(.011,.005,.009),(.14,.046,.032),5)
vein=skin('Blood vessel',(.062,.009,.016),(.48,.15,.084),4)
spur=skin('Calcified sheath',(.054,.028,.02),(.54,.36,.19),6)
yolk=skin('Amber plasma',(.27,.044,.006),(.96,.43,.048),4,glow=.22)
patina=worn('Sea green enamel',(.07,.22,.21))
def group(name):
    coll=b.data.collections.new(name);s.collection.children.link(coll)
    b.context.view_layer.active_layer_collection=b.context.view_layer.layer_collection.children[name]
    kit.start(name+' origin')
def blob(p,size,mat,lean=0,rough=0):
    b.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=30,location=p)
    o=kit.finish(mat,0);o.scale=size;o.rotation_euler.y=lean
    for v in o.data.vertices:
        x,y,z=v.co;v.co*=1+rough*(sin(5*x+2*z)*.6+sin(7*y+z*2)*.4)+.036*sin(23*y-4*x+z*9)*sin(11*x+7*z)+.018*cos(47*z+5*x)*sin(24*x+y)
    for face in o.data.polygons:face.use_smooth=True
    return o
def vessel(points,r,mat,radii=None):
    cv=b.data.curves.new(mat.name,'CURVE');cv.dimensions='3D';cv.bevel_depth=r;cv.bevel_resolution=3;cv.resolution_u=9;cv.use_fill_caps=True
    line=cv.splines.new('BEZIER');line.bezier_points.add(len(points)-1)
    for i,(pt,p) in enumerate(zip(line.bezier_points,points)):
        pt.co=p;pt.handle_left_type=pt.handle_right_type='AUTO';pt.radius=radii[i] if radii else 1
    o=b.data.objects.new(mat.name,cv);b.context.collection.objects.link(o);o.parent=kit.root;cv.materials.append(mat)
    return o

group('Restraints')
for z,h,r,mat in [(0,.18,1.31,black),(.15,.16,1.25,iron),(.27,.095,1.23,steel),(.35,.15,1.13,black),(.45,.07,1.06,copper)]:drum(0,0,z,h,r,mat,sides=12)
for i in range(20):
    t=2*pi*i/20;drum(1.17*cos(t),1.17*sin(t),.34,.075,.05,steel,sides=6)
for side in [-1,1]:
    for end in [-1,1]:
        x,y=side*1.08,end*1.04
        box((x,y,.17),(.63,.56,.32),iron,-side*end*.22)
        box((x,y,.34),(.54,.44,.085),steel,-side*end*.22)
        for d in [-1,1]:drum(x+d*.18,y,.38,.07,.07,black,sides=6)
        pipe((x,y,.37),(side*.84,end*.63,.97),.17,patina,8)
        pipe((x,y,.38),(side*.99,end*.86,.64),.198,iron,8)
        pipe((side*.9,end*.72,.87),(side*.74,end*.51,1.13),.18,steel,8)
        pipe((side*.77,end*.53,1.08),(side*.65,end*.43,1.25),.168,yellow,8)
        pipe((side*.65,end*.43,1.25),(side*.51,end*.35,1.31),.13,black,8)
        drum(side*.91,end*.64,1,.1,.095,iron,sides=6)
    x=1.21*side
    box((x,0,.49),(.35,1.22,.42),patina)
    for i in range(5):box((x,-.44+i*.21,.727),(.36,.1,.074),iron)
    for d,cap in [(-1,red),(1,green)]:
        xx=x+d*.119
        for z,h,r,mat in [(.42,.56,.082,iron),(.98,.08,.102,steel),(1.06,.12,.08,cap),(1.18,.06,.063,steel)]:drum(xx,.88,z,h,r,mat)
        vessel([(xx,.88,1.12),(x+side*.21,.53,.9),(x+side*.19,.22,.51),(x,.08,.45)],.029,cap)
    vessel([(x,-.45,.55),(side*1.39,-.72,.44),(x,-1.23,.27),(side*.5,-1.19,.25)],.065,copper)
    vessel([(x,-.48,.46),(side*1.29,-.68,.22),(side*.92,-1.3,.225),(side*.2,-1.1,.19)],.071,black)
for i in range(3):
    x=-.43+.4*i
    drum(x,1.09,.12,.8+.11*i,.16,iron);drum(x,1.09,.76+.11*i,.17,.18,steel);drum(x,1.09,.93+.11*i,.035,.119,black)
    vessel([(x,1.09,.96+.11*i),(x,.88,1.31+.12*i),(x*.55,.36,1.05)],.089,copper)
box((0,-1.18,.32),(1.25,.32,.38),iron);box((-.02,-1.34,.34),(1.13,.08,.29),patina)
for i in range(8):box((-.48+i*.13,-1.392,.35),(.05,.04,.16),black)
for d in [-1,1]:drum(d*.54,-1.17,.515,.075,.074,steel,sides=6)
group('Ventricle')
blob((0,0,.89),(1.01,.92,.72),root,.12,.09)
blob((-.25,.02,1.22),(.64,.74,.98),heart,-.36,.095)
blob((.37,.04,1.09),(.51,.68,.81),heart,.44,.10)
blob((.01,-.39,1.01),(.49,.48,.75),vein,-.25,.14)
vessel([(-.58,.22,1.63),(-.58,.53,1.96),(-.27,.64,2.1),(.26,.45,1.87),(.58,.0,1.37)],.14,root)
vessel([(-.47,.15,1.92),(-.14,-.26,1.98),(.055,-.56,1.54),(.14,-.83,1.03),(.0,-.94,.37)],.095,root,[.7,.8,1,1.32,1.5])
for i in range(6):
    t=i/5
    blob((.055+t*.09,-.55-.33*t,1.7-.81*t),(.094+.025*sin(pi*t),.091,.108),yolk)
for d in [-1,1]:
    for i in range(4):
        z=1.68-i*.218; y=-.52-i*.083
        vessel([(.08,y,z),(.14+d*.18,y-.016,z+.02),(.12+d*.44,y+.07,z+.13),(.77*d,-.25,z+.08),(.81*d,.23,z-.24)],.046+i*.009,vein,[.83,1,.82,.65,.14])
        vessel([(.1+d*.3,y,z+.09),(.12+d*.51,y+.02,z+.23),(.65*d,-.28,z+.36)],.021,spur,[1,.79,.05])
    for i in range(5):
        a=-1.24+.56*i
        vessel([(d*.57,.28*a,.75),(d*.91,.62*a,.46),(d*1.34,.89*a,.17),(d*(1.55+random.random()*.24),1.04*a,.06)],.105,root,[1.34,1,.61,.03])
    for i in range(3):
        x=d*(.22+.24*i);vessel([(x,-.51,1.1),(x,-.87,.55),(x*1.13,-1.21,.23),(x*1.45,-1.56,.04)],.082,vein,[1.4,1,.63,.03])
# Six-tile study, oriented from the core at x=-3 to a foundation at x=3.
# Group by physical attachment, not cargo. Local coordinates in game tiles.
from math import atan2,hypot
names=['Fenestrated', 'Braid', 'Fan', 'Mycelium', 'Gall', 'Gills', 'Carapace', 'Lace', 'Corm']
cord=skin('Muscular cord',(.026,.006,.013),(.32,.08,.056),6)
channel=skin('Capillary lumen',(.092,.014,.008),(.61,.20,.10),6)
scar=skin('Graft margin',(.029,.011,.014),(.21,.072,.036),5)

def strand(points,r,mat=root,radii=None,height=.07):
    p=[(x,y,height+(z[0] if z else 0)) for x,y,*z in points]
    return vessel(p,r,mat,radii)
def branch(points,r=.051,mat=scar):
    n=len(points)
    return strand(points,r,mat,[1.15*(1-i/(n-1))**.81+.022 for i in range(n)],.055)
def rootlet(x,y,angle,length,r):
    # Split growth with irregular side spurs; no repeated markings along the trunk.
    a=angle;pts=[(x,y)]
    for i in range(4):
        a+=random.uniform(-.72,.72)
        x+=length*.25*cos(a);y+=length*.25*sin(a);pts.append((x,y))
    branch(pts,r)
    for i in (1,2):
        xx,yy=pts[i];u=a+(-1 if i==1 else 1)*random.uniform(.57,1.31)
        branch([(xx,yy),(xx+.19*length*cos(u),yy+.19*length*sin(u)),(xx+.35*length*cos(u+.36),yy+.35*length*sin(u+.36))],r*.54,cord)

def resample(points,count):
    from mathutils.geometry import interpolate_bezier
    from mathutils import Vector
    out=[];p=[Vector((x,y,0)) for x,y in points]
    for i,(a,z) in enumerate(zip(p,p[1:])):
        h1=a+(z-p[max(0,i-1)])/6;h2=z-(p[min(len(p)-1,i+2)]-a)/6
        out.extend([(v.x,v.y) for v in interpolate_bezier(a,h1,h2,z,count+1)[:-1]])
    return out+[points[-1]]

def trunk(points,r):
    path=resample(points,4);phase=random.uniform(0,7)
    widths=[.96+.18*sin(j*1.14+phase)+.12*cos(j*2.7)+random.uniform(-.1,.1) for j in range(len(path))]
    strand(path,r,root,widths,.081)
    # Flat, irregular bundles rather than concentric polished tubes.
    for k in range(-3,4):
        y0=k*.344;u=random.uniform(0,6);fib=[];coef=[]
        for j,(x,y) in enumerate(path):
            dz=y0+.17*sin(j*.64+u)+.09*cos(j*1.27+u)
            fib.append((x,y+r*dz*widths[j],r*(.94-.53*dz**2+.21*cos(j*.64+u))))
            coef.append((.87+.28*sin(.85*j+u)+.21*cos(j*2.72)) * widths[j])
        strand(fib,r*(.39 if k%2 else .28),[cord,scar,vein,channel,vein,root,cord][k+3],coef,.085)
    for j in range(3,len(path)-2,3):
        x,y=path[j];d=random.choice([-1,1]);h=r*widths[j]
        if abs(x)>1.78:continue
        rootlet(x,y+d*h,d*random.uniform(.76,2.47),random.uniform(.33,.79),r*.33)
        if h>.071:
            vessel([(x-.14,y-1.08*h,.12),(x-.04,y-.54*h,h+.109),(x+.012,y+.17*h,h*1.37+.079),(x+.14,y+1.23*h,.091)],.024,random.choice([scar,root,spur,cord]),[.22,1.1,.66,.1])
            if random.random()<.54:blob((x,y+d*h,.095),(h*.77,h*.71,h*.86),cord,.15,.25)

def lobe(x,y,rx,ry,z,mat,ang=0,h=None):
    o=blob((x,y,z),(rx,ry,h or .09),mat,.12,.19);o.rotation_euler.z=ang;return o

def grasp(u,size,kind):
    # Each root group grows its own hand, concentrated in the soil near the seam.
    for d in (-1,1):
        w=size+.09
        for k in range(4):
            v=k/3; x=u-.21+v*.49; y=d*(w-.2+.22*v)
            if kind==1:
                for j in range(3):rootlet(x,y,random.uniform(.27,2.66)*d,random.uniform(.28,.65),.036)
            elif kind==2:
                lobe(x,y,.21,.091,.111,spur if k==1 else scar,d*.84)
                rootlet(x,y,d*1.9,.45,.04)
            else:
                lobe(x,y,.124,.14,.08,cord,d*.32);rootlet(x,y,d*1.8,.38,.04)
def foot(size,variant):
    # A lip follows two chamfered corners, where fingers subdivide into a branching root mat.
    u=3-size
    for d in (-1,1):
        h=size*(.77+.09*(variant%3)+random.uniform(-.08,.12))
        path=[(u+.39,.05),(u-.13,d*h*.26),(u-.22,d*h*.62),(u-.12,d*h*.98),(u+.26,d*(size+.12)),(u+.67*size,d*(size+.13)),(u+1.12*size,d*(size+.035))]
        strand(path,.104,root,[1.4,1.4,1,.97,.72,.56,.05])
        strand([(x-.03,y+d*.038) for x,y in path],.04,vein,[1.55,1,.81,.72,.62,.37,.025],.144)
        for i in range(1,6):
            x,y=path[i]
            a=(pi-d*.42 if i<=2 else d*(2.15 if i==3 else .91))
            rootlet(x,y,a,random.uniform(.33,.75),.057)
            if i>=3:
                branch([(x,y),(x+.14,y+d*.105),(x+.43,y-d*.12),(x+.48,y-d*.33)],.042,cord)
            else:
                branch([(x,y),(x+.19,y+d*.22),(x+.48,y+d*.14)],.059,vein)
        for i in range(3):
            a=(.31+i*.25)*d
            t=[(u-.76,a*.23),(u-.44,a*.58),(u-.38,a*1.32),(u-.06,a*(size+.25)),(u+.33,a*size)]
            branch(t,.071 if i==0 else .043,cord)
            rootlet(t[2][0],t[2][1],d*1.9,.45,.041)
        for idx in [1,3]:
            x,y=path[idx];blob((x-.04,y,.11),(.133,.11,.08),vein,.1,.12)
    grasp(u,size,variant//3)
    if size<1:
        for d in (-1,1):
            branch([(u+.33,d*.62),(3.3,d*.7),(3.65,d*.39),(3.62,0),(3.46,-d*.23)],.083,cord)
            rootlet(3.43,d*.57,d*.62,.58,.051)

for i,name in enumerate(names):
    group(name);random.seed(526+i)
    if i==0:
        trunk([(-2.87,0),(-1.64,.01),(-1.24,.19),(-.8,.46),(-.22,.55),(.39,.29),(.94,.16),(1.54,.06),(2.09,0)],.136)
        trunk([(-1.85,.04),(-1.16,.11),(-.63,-.25),(-.02,-.34),(.66,-.16),(1.14,.19),(1.78,.07)],.087)
        branch([(-.95,.31),(-.68,.22),(-.44,-.13),(-.09,-.34)],.054)
        branch([(.68,-.18),(.37,-.10),(.24,.16),(-.17,.54)],.048)
    if i==1:
        trunk([(-2.74,0),(-1.53,.1),(-1.07,-.15),(-.69,-.49),(-.24,-.53),(.24,-.12),(.6,.4),(1.18,.43),(1.46,.17),(2.12,0)],.156)
        strand([(-1.63,.19),(-1.19,.25),(-.76,-.07),(-.58,-.52),(-.24,-.76),(.16,-.58),(.25,-.06),(.62,.59),(.98,.71),(1.6,.19)],.071,cord,[1,1.12,1,1,1,.89,.77,.86,.75,.03],.151)
        branch([(-.85,-.37),(-.53,-.23),(-.14,.2),(.26,.26),(.64,.42)],.076,vein)
    if i==2:
        trunk([(-2.81,0),(-1.65,-.04),(-1.11,.05),(-.71,.14),(-.06,.06),(.49,-.13),(.98,-.19),(1.6,-.04),(2.16,.09),(2.64,.05)],.127)
        for d in [-1,1]:
            trunk([(-1.41,.03),(-.84,d*.22),(-.43,d*.38),(.14,d*.31),(.68,d*.43),(1.36,d*.64),(1.91,d*.43),(2.47,d*.27)],.065 if d>0 else .082)
            branch([(.03,.07),(.34,d*.26),(.74,d*.39),(1,d*.13),(1.56,0)],.052,cord)
    if i==3: # Mycelium: capillaries splay and merge at uneven intervals.
        trunk([(-2.87,.02),(-1.51,.14),(-.83,.08),(-.37,.29),(.31,.1),(.72,.15),(1.72,-.08)],.076)
        for k in range(-3,4):
            v=k*.185;pts=[(-1.75,0),(-1.05,v*.48),(-.5,v+.15),(-.05,v*1.52),(.42,v+.04),(.8,v*1.36),(1.52,v*1.9)]
            pts=[(x,y+random.uniform(-.12,.12)) for x,y in pts]
            strand(pts,.05 if k%2 else .036,vein if k in (-2,1) else cord,[1.6,1.3,1,.65,1.12,.84,1.1])
            for k2 in range(2,6):
                x,y=pts[k2];rootlet(x,y,random.choice([1,-1])*random.uniform(.32,1.78),.52,.033)
    if i==4: # Galls: asymmetric storage knots gathered in the crooks.
        trunk([(-2.7,.06),(-1.6,-.13),(-1.0,-.32),(-.38,-.22),(.27,.24),(.89,.18),(1.71,-.1)],.108)
        for x,y,r in [(-1.06,-.34,.19),(-.61,-.39,.31),(.28,.26,.23),(.86,.06,.15)]:
            for j in range(7):
                a=2*pi*j/7;rad=r*random.uniform(.35,.68)
                lobe(x+r*cos(a),y+r*sin(a),rad*1.21,rad,.112,random.choice([heart,vein,cord]),a,rad)
            lobe(x,y,r*1.12,r*.86,.167,heart,.43,r*.78)
            branch([(x-.5,y-.08),(x-.25,y+r),(x+.12,y+r*1.4),(x+.45,y+.23)],.055,spur)
            rootlet(x,y+r,random.uniform(.38,2.4),.47,.05)
    if i==5: # Gills: low ruffled folds along a bowed spine.
        arc=[(-2.9,0),(-1.62,-.13),(-.76,-.38),(.08,-.28),(.86,.16),(1.62,.35),(2.58,0)]
        trunk(arc,.103)
        for j,(x,y) in enumerate(resample(arc,5)[5:-3]):
            d=.2+.37*(.5+.5*sin(j*.47));ang=.75+.31*cos(j*.24)
            for sign in (-1,1):
                lobe(x,y+d*.51*sign,d*.91,.091,.086,cord if j%2 else scar,sign*ang,.117)
                vessel([(x-.17,y,.11),(x-.05,y+d*.27*sign,.211),(x+.13,y+d*.71*sign,.158),(x+.31,y+d*sign,.04)],.045,vein,[.15,1,.54,.04])
    if i==6: # Carapace: ventral muscle under overlapping mineralized scales.
        arc=[(-2.88,-.08),(-1.61,.12),(-.68,.22),(.07,.12),(.75,-.29),(1.09,-.22),(1.72,0)]
        trunk(arc,.142)
        for j,(x,y) in enumerate(resample(arc,4)[4:-3]):
            if j%2==0:
                for d in (-1,1):
                    q=random.uniform(.21,.36)
                    lobe(x,y+q*.5*d,q,.164,.197,scar,d*.9,.135)
                    vessel([(x-.21,y,.17),(x-.074,y+.08*d,.323),(x+.07,y+q*d,.267),(x+.23,y+(q+.13)*d,.05)],.064,spur,[.19,1,.57,.03])
                    rootlet(x,y+d*q,d*.89,.48,.038)
    if i==7: # Lace: irregular spaces in a sheet of folded connective tissue.
        for row in [-1,0,1]:
            pts=[(-2.71,0),(-1.48,row*.17),(-1.05,row*.48),(-.78,row*.56+.15),(-.32,row*.43),(.05,row*.55-.17),(.57,row*.5-.18),(1.21,row*.4+.14),(1.73,row*.25)]
            if row==0:trunk(pts,.074)
            else:strand(pts,.081,cord,[1.6,1.4,1,.73,1.2,.92,.89,.98,.28])
            for k in range(2,8):
                x,y=pts[k]
                if row:
                    tarx=x+random.choice([-.44,.25,.51])
                    branch([(x,y),(x+.06,y-.19*row),(tarx-.05,y-.25*row),(tarx,y-.53*row)],.072,vein)
                    if k%2:rootlet(x,y,1.51*row,.45,.041)
    if i==8: # Corm: broaden into a split tuber then taper to scattered feeder roots.
        trunk([(-2.79,0),(-1.49,.07),(-.9,.05),(-.51,-.06),(.17,.08),(1.05,.14),(1.82,.08),(2.71,0)],.132)
        for x,y,r in [(-.72,.05,.22),(.32,.11,.44),(1.6,-.04,.28)]:
            lobe(x,y,r*1.47,r,.106,root,.07,.155)
            for j in range(-3,4):
                v=j*.26*r
                vessel([(x-1.6*r,y,.08),(x-.72*r,y+v,.2),(x,y+v*1.23,.29-abs(v)*.23),(x+.81*r,y+v,.24),(x+1.6*r,y,.12)],r*.25,vein if j%2 else cord,[.24,.62,1.04,.81,.19])
                if j:rootlet(x+.13,y+v,1.22 if j>0 else -1.31,r*1.32,.05)
    foot(.51 if i%3==2 else 1.47,i)
    coll=b.data.collections[name];coll.hide_render=True;coll.hide_viewport=True
b.ops.wm.save_as_mainfile(filepath=str(out/'Tissue.blend'),compress=True)

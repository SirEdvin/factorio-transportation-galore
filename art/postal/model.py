"""Twin-ram mail transfer. Render with Blender 4.0.2, then run pack.py."""
import json, sys
from pathlib import Path
from mathutils import Vector, geometry
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'brigade'))
import model as kit
from model import b, box, drum, pipe, start, render, worn, m, red, green

scene=kit.s
scene.cycles.samples=16
scene.world.color=(.28,.31,.38)
sun=next(o for o in scene.objects if o.type=='LIGHT')
sun.rotation_euler=(.88,0,1.88)
sun.data.energy=5.8
sun.data.color=(1,.90,.76)
b.ops.object.light_add(type='AREA',location=(-3,-3,6),rotation=(.53,-.42,0))
b.context.object.data.energy=134
b.context.object.data.size=3


def stock(name,color,gloss=.41,metallic=.62):
    mat=worn(name,color)
    nodes=mat.node_tree.nodes
    shader=nodes['Principled BSDF']
    shader.inputs['Roughness'].default_value=gloss
    shader.inputs['Metallic'].default_value=metallic
    noise=next(n for n in nodes if n.type=='TEX_NOISE')
    noise.inputs['Scale'].default_value=6 if metallic else 17
    noise.inputs['Detail'].default_value=6
    a,z=next(n for n in nodes if n.type=='VALTORGB').color_ramp.elements
    a.color=(*((.041,.021,.014) if metallic else tuple(.48*c for c in color)),1)
    a.position,z.position=.404,.505
    bump=nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value=.36
    bump.inputs['Distance'].default_value=.015
    link=mat.node_tree.links.new
    link(noise.outputs['Fac'],bump.inputs['Height'])
    link(bump.outputs['Normal'],shader.inputs['Normal'])
    return mat

iron=stock('Gunmetal',(.113,.105,.093))
rim=stock('Mill scale',(.043,.038,.033))
steel=stock('Piston rod',(.68,.62,.56),.27,.78)
tin=stock('Pewter',(.31,.28,.249),.37)
brass=stock('Bearing bronze',(.49,.27,.11),.33)
paint=stock('Oxide primer',(.347,.071,.032),.47,.38)
yellow=stock('Chipped ochre',(.89,.425,.034),.51,.29)
hose=stock('Rubber',(.012,.012,.014),.61,0)
cloth=stock('Flax sailcloth',(.90,.605,.281),.91,0)
seam=stock('Hemp cord',(.342,.157,.052),.87,0)
rope=stock('Red binding tape',(.68,.035,.01),.68,0)
paper=stock('Manila ticket',(.99,.88,.61),.83,0)


def cast(name,offset):
    b.context.view_layer.update()
    shapes=[]
    for obj in kit.root.children:
        pts=[]
        for v in obj.data.vertices:
            x,y,z=obj.matrix_world @ v.co
            pts.append(Vector((x+.74*z-offset[0],-y/m.sqrt(2)+.18*z-offset[1])))
        shapes.append([list(pts[i]) for i in geometry.convex_hull_2d(pts)])
    (kit.out/(name+'.json')).write_text(json.dumps(shapes))


def line(points,r,mat):
    for a,z in zip(points,points[1:]): pipe(a,z,r,mat,10)


def bar(a,z,width,depth,mat):
    a,z=Vector(a),Vector(z)
    beam=box((a+z)*.5,(width,depth,(z-a).length),mat)
    beam.rotation_euler=(z-a).to_track_quat('Z','Y').to_euler()


def bolt(x,y,z,r=.057):
    drum(x,y,z,.038,r*1.27,rim)
    drum(x,y,z+.036,.055,r,steel,sides=6)


# A sewn sack, modelled from the bottom seam through the gathered and tied mouth.
# Fold depth increases above the contents. The return rings form the dark opening.
start('Railway mail • pleated burlap, scarlet tie and waybill')
verts=[]
faces=[]
rings=[(0,.27,.018),(.055,.418,.026),(.14,.46,.026),(.27,.477,.03),(.4,.462,.035),
       (.54,.422,.04),(.67,.37,.047),(.77,.305,.061),(.86,.217,.053),(.94,.104,.016),
       (1.036,.123,.014),(1.116,.162,.04),(1.207,.207,.058),(1.186,.163,.049),(1.084,.07,.009)]
N=72
for k,(z,r,a) in enumerate(rings):
    for j in range(N):
        t=2*m.pi*j/N
        folds=.59*m.sin(7*t+2*z)+.27*m.cos(10*t-3*z)+.35*m.sin(5*t-4*z)
        q=r+a*folds-.02*m.cos(2*t+1)*m.sin(z*3.1)
        verts.append((q*m.cos(t)-.132*z*z,.78*q*m.sin(t)+.034*m.sin(z*6),
                      z+(.047 if k>=11 else .018)*m.sin(4*t+4*z)))
        if k:
            i=(k-1)*N+j
            n=(k-1)*N+(j+1)%N
            faces.append((i,n,n+N,i+N))
faces.extend([tuple(reversed(range(N))),tuple(range(len(verts)-N,len(verts)))])
mesh=b.data.meshes.new('Darted canvas shell')
mesh.from_pydata(verts,[],faces)
sack=b.data.objects.new('Gathered canvas',mesh)
scene.collection.objects.link(sack)
sack.parent=kit.root
mesh.materials.append(cloth)
mesh.materials.append(seam)
for face in mesh.polygons:
    face.use_smooth=True
    if face.index>=13*N: face.material_index=1
for j in (28,65): line([verts[k*N+j] for k in range(1,10)],.014,seam)
for z,r in [(.886,.162),(.943,.16),(.989,.155)]: drum(-.128,-.016,z,.062,r,rope)
line([(-.15,-.14,.942),(.06,-.195,.91),(.187,-.30,.761)],.034,rope)
label=box((.184,-.339,.67),(.226,.06,.33),paper,-.21)
label.rotation_euler.x=-.58
pipe((.154,-.307,.753),(.154,-.369,.79),.044,brass)
# The carrier lays this same sack against the back of a pocket. A spring
# band fits over the canvas so the sack doesn't look pasted to the roof.
stowed=[obj.copy() for obj in kit.root.children]
for obj in stowed: obj.parent=None
render('bag',2,(0,-.344))
start('Loaded pan • reclined sack under bowed spring strap')
from mathutils import Matrix
tilt=Matrix.Translation((.022,-.164,.04)) @ Matrix.Rotation(-.405,4,'X') @ Matrix.Diagonal((.902,.925,.78,1))
for obj in stowed:
    scene.collection.objects.link(obj)
    obj.parent=kit.root
    obj.matrix_basis=tilt @ obj.matrix_basis
points=[(-.459,-.1,.02),(-.406,-.261,.323),(-.276,-.387,.449),(0,-.424,.484),(.281,-.364,.426),(.417,-.225,.314),(.456,-.109,.043)]
for a,end in zip(points,points[1:]): bar(a,end,.081,.049,rim)
for i in [-1,1]:
    drum(.44*i,-.102,.045,.104,.073,brass,sides=8)
    bolt(.44*i,-.102,.13,.045)
render('stowed',2,(0,-.322))

# Four recessed cradles straddle the original freight ribs rather than covering
# them with a flat slab. Beaded pressings and hinges follow the carriage roof.
start('Steel mail pockets • stamped pans and hinged retaining bows')
for j in range(4):
    y=j-1.5
    drum(0,y,-.15,.146,.543,rim,sides=12,top=.505)
    drum(0,y,-.004,.047,.481,tin,sides=12,top=.45)
    drum(0,y,.041,.039,.41,rim,sides=12)
    for i in (-1,1):
        for delta in (.12,.25):
            x=i*delta
            pipe((x,y-.29,.062),(x,y+.29,.062),.034,iron)
        for side in (-1,1):
            pipe((.257*i,y+.35*side,.107),(.426*i,y+.194*side,.107),.044,steel)
        pipe((i*.425,y-.2,.105),(i*.425,y+.2,.105),.059,brass)
        pipe((i*.425,y-.123,.105),(i*.425,y+.123,.105),.068,iron)
for i in [-1,1]:
    pipe((i*.51,-2.14,-.045),(i*.51,2.14,-.045),.068,iron)
    pipe((i*.533,-2.06,.02),(i*.533,2.06,.02),.031,tin)
    for j in (-2,-1,0,1,2):
        box((i*.438,j,.018),(.273,.187,.178),iron)
        bolt(.454*i,j,.098,.047)
    for y,r,mat in [(1.995,.081,rim),(2.09,.098,brass),(2.165,.052,steel)]:
        pipe((-.449,i*y,.07),(.449,i*y,.07),r,mat)
    for x in (-.34,.34):
        box((x,2.105*i,.145),(.117,.215,.119),yellow)
for j in (-1,0,1):
    pipe((-.45,j,.096),(.45,j,.096),.064,tin)
    for x in (-.29,.19):pipe((x,j,.096),(x+.1,j,.096),.079,brass)
render('rack',5,(0,-.065))

start('Compressor bed • finned motor, accumulator and scuffed castings')
for i in (-1,1):
    for j in (-1,1):
        drum(i*.676,j*.653,.02,.213,.313,rim,sides=8)
        drum(i*.676,j*.653,.233,.154,.253,iron,sides=8,top=.175)
        bolt(i*.76,j*.735,.342,.084)
    box((.52*i,0,.319),(.509,1.56,.42),iron)
    for z,h,r,mat in [(.46,.22,.141,tin),(.68,.119,.117,brass),(.794,.083,.086,rim),(.87,.14,.088,red if i<0 else green)]:
        drum(.7*i,.27,z,h,r,mat)
    line([(.71*i,.25,.58),(.925*i,.24,.424),(.958*i,-.353,.292),(.842*i,-.698,.296),(.48*i,-.782,.453)],.072,hose)
    for y in (-.45,.51):pipe((.04*i,y,.48),(.82*i,y,.48),.148,tin)
for z,h,r,mat in [(.09,.32,.82,rim),(.41,.208,.717,iron),(.617,.13,.67,tin),(.749,.121,.574,rim)]:
    drum(0,0,z,h,r,mat,sides=16)
# Transverse flywheel, pressure reservoir and exhaust line.
for a,z,r,mat in [(-.72,.68,.193,iron),(-.49,-.13,.225,paint),(-.574,-.515,.274,tin),(-.665,-.57,.246,rim),(.44,.55,.26,brass)]:
    pipe((a,-.703,.533),(z,-.703,.533),r,mat)
for k in range(7):
    x=-.051+.068*k
    pipe((x,-.703,.533),(x+.031,-.703,.533),.256,tin)
for k in range(8):
    y=-.588+k*.099
    pipe((-.789,y,.681),(-.789,y+.089,.681),.198 if k%2 else .223,rim if k%2 else tin)
for x in (.676,.807):
    line([(x,.14,.513),(x,-.21,.86),(x,-.526,.89),(x,-.724,.749),(.52,-.729,.577)],.052,brass)
cast('base',(.5,0))
render('base',4)

start('Elevated service • riveted portal and winding drum')
for i in [-1,1]:
    for j in [-1,1]:
        bar((.65*i,.43*j,.42),(.51*i,.35*j,5.08),.18,.18,iron)
    for k in range(3):
        z=.86+k*1.36
        bar((.61*i,-.39,z),(-.55*i,-.39,z+1.36),.093,.071,tin)
        box((.59*i,-.45,z),(.27,.12,.27),paint)
        pipe((.59*i,-.49,z),(.59*i,-.56,z),.075,steel,6)
    pipe((.32*i,0,.6),(.32*i,0,4.92),.09,brass)
for j in range(4): box((0,0,.86+j*1.36),(1.45,.89,.103),rim)
for z,h,r,mat in [(4.91,.12,.79,iron),(5.03,.095,.64,tin),(5.12,.11,.49,paint)]: drum(0,0,z,h,r,mat)
cast('tower',(2,0))
render('tower',6,(0,-2))

for index,d in enumerate('nesw'):
    angle=-index*m.pi/2
    c,s=round(m.cos(angle)),round(m.sin(angle))
    def p(x,y,z): return Vector((x*c-y*s,x*s+y*c,z))
    for frame in range(34):
        receive,step=divmod(frame,17)
        if kit.out.name.startswith('pilot') and (step not in (0,8,16) or d not in 'ne'): continue
        start(('Bellmouth catcher ' if receive else 'Dispatch press ')+d)
        u=step/16
        reach=.48+2.39*u
        # The yoke rises off the stops before sliding over the carriage.
        z=(1.05+.24*u+.27*m.sin(u*m.pi))*m.sqrt(2)-.33
        head=reach-.36
        pipe(p(-.648,-.29,1.106),p(.648,-.29,1.106),.241,rim)
        for i in (-1,1):
            x=.363*i
            # Telescoping three-stage cylinders and worn gland collars.
            for a,end,r,mat in [(-.56,.104,.221,iron),(-.601,-.486,.232,tin),(-.444,-.14,.226,paint),
                              (-.112,-.023,.238,rim),(-.025,.074,.243,brass),(.074,.131,.217,steel),
                              (.09,head,.089,steel),(.106,.133+1.43*u,.139,iron),(.136+1.29*u,.206+1.38*u,.168,tin)]:
                def pt(y): return p(x,y,1.112+max(0,y+.56)*(z-1.112)/(head+.56))
                pipe(pt(a),pt(end),r,mat)
            # Round ribbed pressure hose loops down into the pump block.
            path=[p(x,-.56,1.09),p(x,-.699,1.03),p(.52*i,-.739,.926),p(.64*i,-.6,.805),p(.64*i,-.29,.783)]
            line(path,.106,rim)
            for a,end in zip(path,path[1:]):
                for f in (0,.5): pipe(a.lerp(end,f),a.lerp(end,f+.23),.119,brass if f==0 else iron)
            line([p(x,.01,1.18),p(x*1.49,.065,1.36),p(x*1.55,head*.57,1.44+.27*u),p(x*1.39,head,z+.023),p(x,head,z)],.037,hose)
        pipe(p(-.564,head,z),p(.564,head,z),.142,iron)
        if receive:
            # Wide split jaws with a sprung throat. Close around the neck on return.
            spread=.71+.216*m.sin(m.pi*u)-.114*u
            for i in (-1,1):
                pivot=p(.47*i,head,z)
                points=[pivot,p(spread*i,reach-.09,z+.116),p(spread*i,reach+.34,z+.23),p(.76*spread*i,reach+.58,z+.42)]
                for j,(a,end) in enumerate(zip(points,points[1:])):
                    bar(a,end,.167,.217,iron if j==0 else yellow)
                    pipe(a+p(0,0,.104),end+p(0,0,.104),.046,tin if j<2 else steel)
                for h,r,mat in [(-.09,.216,rim),(.057,.191,brass),(.151,.147,iron),(.21,.086,steel)]:
                    drum(*pivot.xy,z+h,.109,r,mat,sides=12 if r>.1 else 6)
                for j in range(4):
                    a=points[0].lerp(points[1],j*.25)
                    pipe(a,points[0].lerp(points[1],j*.25+.1),.14,tin)
                for j in range(3):
                    line([p(.367*i,head,z-.053),p(.19*i,reach+.18*j,z-.214),p(0,reach+.18*j,z-.274)],.025,rim)
        else:
            for i in (-1,1):
                x=i*.497
                bar(p(x,head,z-.154),p(x,reach+.356,z-.032),.152,.185,yellow)
                for k in (-.196,.024,.244):box(p(x,reach+k,z-.012+(k+.196)*.174),(.153,.098,.054),rim,angle-.35)
                for k in (head,reach+.32):
                    pipe(p(x,k,z-.132),p(x,k,z+.088),.099,iron)
                    drum(*p(x,k,0).xy,z+.085,.051,.059,steel,sides=6)
            for j in range(-2,3):
                y=reach+j*.137
                pipe(p(-.444,y,z-.111+.024*j),p(.444,y,z-.111+.024*j),.082,tin if j%2 else iron)
                pipe(p(-.419,y,z-.111+.024*j),p(-.322,y,z-.111+.024*j),.09,brass)
        name=d+str(frame)
        cast(name,(-s*1.35+1.58,-c*1.35+.39))
        render(name,6,(-s*1.35,-c*1.35-1.0))

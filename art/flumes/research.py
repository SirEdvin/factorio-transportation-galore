"""blender -b -t 2 --python-exit-code 1 -P art/flumes/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, scene, render, brass, cream, slate, paint
from model import b, box, drum, pipe, start, worn, m, iron, black, steel, copper, finish


wood = worn('Oak', (.67,.282,.058))
wood.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = .03
sheet = worn('Clean copper', (.95,.24,.065))
sheet.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color = (.358,.053,.013,1)
water = worn('Deep water', (.033,.355,.49))
water.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color = (.008,.124,.211,1)
foam = worn('Wake', (.69,.952,.97))
foam.node_tree.nodes['Color Ramp'].color_ramp.elements[0].color = (.148,.554,.674,1)


def bend(r,a,z):
    return r*m.sin(a),1.35-r*m.cos(a),z


def arc(name,profile,mat,lo=-1.05,hi=1.05):
    # Sweep the section around the bend, capping the cut faces.
    n=len(profile)
    verts,faces=[],[tuple(range(n))]
    for i in range(49):
        a=lo+(hi-lo)*i/48
        p=len(verts)
        verts.extend(bend(r,a,z) for r,z in profile)
        if p:
            for j in range(n):
                k=(j+1)%n
                faces.append((p-n+k,p-n+j,p+j,p+k))
    faces.append(tuple(reversed(range(p,p+n))))
    mesh=b.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    obj=b.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    b.context.view_layer.objects.active=obj
    finish(mat,.013)


def channel():
    arc('Trough',[(.61,-.312),(2.09,-.312),(2.09,-.197),(.61,-.197)],black)
    arc('Current',[(.68,-.207),(2.02,-.207),(2.02,.051),(.68,.051)],water)
    for r in (.64,2.06):
        arc('Sidewall',[(r-.063,-.284),(r+.063,-.284),(r+.063,.124),(r-.063,.124)],iron)
        arc('Rolled rim',[(r+.078*m.cos(i*m.pi/6),.115+.078*m.sin(i*m.pi/6)) for i in range(12)],steel)
        for a in (-.99,-.48,0,.48,.99):
            box(bend(r,a,-.023),(.14,.201,.48),slate,a)
            box(bend(r,a,.173),(.178,.222,.102),brass,a)
            drum(*bend(r,a,.216),.062,.056,iron,sides=6)
    for j in range(8):
        r=.787+.157*j
        for side in (-1,1):
            a=.57+.057*((j*7+side)%5)
            length=.141+.076*((j+side)%3)
            arc('Ripple',[(r-.024,.049),(r+.024,.049),(r,.079)],foam,side*a-length/2,side*a+length/2)
            drum(*bend(r+.021,side*(a-length/2-.047),.048),.023,.022,foam)
    for side in (-1,1):
        for j in range(9):
            a=side*(.35+.024*j)
            r=1.889-.053*j
            drum(*bend(r,a,.038),.047+.017*(j%3),.046+.015*(j%3),foam)


def shipment():
    box((0,0,.056),(1.205,.87,.213),iron)
    for sign in (-1,1):
        for j in range(3):
            z=.208+.149*j
            box((0,sign*.413,z),(1.182,.087,.142),wood)
            box((sign*.573,0,z),(.095,.809,.142),wood)
        for z in (.132,.621):
            box((0,sign*.425,z),(1.203,.107,.079),steel)
            box((sign*.584,0,z),(.096,.912,.079),steel)
        for end in (-1,1):
            x,y=sign*.552,end*.402
            box((x,y,.381),(.147,.164,.609),iron)
            box((x,y,.639),(.181,.181,.115),steel)
            drum(x,y,.693,.045,.054,black,sides=6)
        box((sign*.325,0,.382),(.086,.95,.566),slate)
        for z in (.233,.519):
            pipe((sign*.325,-.467,z),(sign*.325,-.498,z),.029,cream,sides=6)
    box((0,-.478,.466),(.258,.055,.186),iron)
    box((0,-.537,.421),(.253,.087,.077),brass)
    for sign in (-1,1):
        pipe((sign*.11,-.474,.548),(sign*.11,-.537,.421),.032,brass)
    for j in range(5):
        z=.433+.116*j
        box((0,0,z),(.894,.594,.091),sheet,.026*(j%3-1))
    for x in (-.265,.265):
        box((x,0,.962),(.072,.627,.041),slate)
        for side in (-1,1): box((x,side*.302,.805),(.072,.041,.318),slate)


def flume():
    start('Hydraulic flumes | loaded bend')
    model.root.scale.y=1
    model.root.rotation_euler.z=.84
    channel()
    shipment()


def steel_crate():
    start('Steel flume crates | loaded pontoons')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.62
    box((0,0,.098),(1.59,1.346,.186),iron)
    for i in range(-3,4):
        box((i*.193,0,.196),(.082,1.229,.09),steel)
    for side in (-1,1):
        y=side*.649
        box((0,y,.434),(1.61,.111,.622),iron)
        for z in (.14,.761):
            box((0,y,z),(1.62,.178,.128),steel)
        for i in range(-2,3):
            x=i*.309
            box((x,y,.456),(.113,.198,.565),steel)
            pipe((x,y,.631),(x,side*.769,.631),.044,black,sides=6)
        box((0,side*.76,.412),(.328,.053,.234),black)
        pipe((-.207,side*.823,.418),(.207,side*.823,.418),.047,brass)
        for sign in (-1,1):
            pipe((sign*.169,y,.429),(sign*.169,side*.824,.429),.042,brass)
        # Rolled flotation chambers with capped ends and two retaining bands.
        x=side*1.013
        box((side*.758,0,.438),(.143,1.263,.684),slate)
        pipe((x,-.699,.426),(x,.699,.426),.328,steel,sides=32)
        for end in (-1,1):
            def sleeve(lo,hi,r,mat,sides=28,top=None):
                pipe((x,end*lo,.426),(x,end*hi,.426),r,mat,sides,top)
            sleeve(.658,.713,.348,iron)
            sleeve(.704,.86,.325,steel,28,.211)
            sleeve(.845,.891,.188,black,16)
            sleeve(.878,.934,.146,brass,8)
            sleeve(.927,.941,.065,iron,6)
            sleeve(.23,.466,.371,iron)
            sleeve(.266,.429,.378,brass)
            box((side*.784,end*.638,.738),(.248,.215,.194),slate)
            drum(side*.784,end*.638,.825,.064,.076,cream,sides=6)
    for i in range(10):
        z=.283+i*.113
        box((0,0,z),(1.328,1.044,.089),sheet,.025*(i%3-1))
    for x in (-.404,.404):
        box((x,0,1.359),(.108,1.115,.057),iron)
        for end in (-1,1):
            box((x,end*.533,.996),(.108,.054,.737),iron)
            box((x,end*.534,1.108),(.158,.088,.109),steel)


def twin_pump():
    start('Flume pump engineering | opposed plungers')
    model.root.scale.y=1
    model.root.rotation_euler.z=.41
    box((0,.06,.139),(2.49,.89,.23),slate)
    pipe((-.782,-.55,.39),(.782,-.55,.39),.175,copper,24)
    pipe((0,.39,.2),(0,.12,1.96),.167,iron,8)
    pipe((0,-.52,.38),(0,-.27,1.96),.106,iron,8)
    for sign in (-1,1):
        x=sign*.745
        # Opposed strokes on a common walking beam.
        height=1.96+sign*.277
        for z,h,r,mat in ((.17,.241,.494,iron),(.38,.119,.476,steel),
                          (.49,.482,.389,slate),(.947,.128,.462,brass),
                          (1.07,.08,.381,iron),(1.14,.085,.272,steel),
                          (1.22,height-1.22,.159,cream)):
            drum(x,0,z,h,r,mat,sides=32)
        for i in range(6):
            a=i*m.pi/3+.26
            u,v=x+.408*m.cos(a),.408*m.sin(a)
            drum(u,v,.44,.53,.041,steel)
            drum(u,v,1.06,.08,.068,iron,sides=6)
        pipe((x,0,.39),(x,-.55,.39),.187,copper)
        drum(x,-.549,.214,.369,.202,iron,sides=8)
        drum(x,-.549,.565,.104,.158,brass,sides=8)
        drum(x,-.549,.664,.057,.091,steel,sides=6)
        box((x,0,height),(.432,.35,.254),paint)
        for side in (-1,1):
            y=side*.239
            bar=box((x/2,y,(height+1.96)/2),(.858,.136,.208),paint)
            bar.rotation_euler.y=-m.atan2(.277,.745)
            pipe((x,side*.156,height),(x,side*.34,height),.177,brass,24)
            pipe((x,side*.327,height),(x,side*.392,height),.105,slate,8)
            pipe((x,side*.386,height),(x,side*.412,height),.061,steel,6)
    pipe((0,.407,1.96),(0,-.368,1.96),.222,iron,24)
    pipe((0,-.356,1.96),(0,-.437,1.96),.163,steel,24)
    pipe((0,-.429,1.96),(0,-.493,1.96),.1,black,6)
    # Flanged discharge below the rocker.
    for y,end,r,mat in ((.47,.913,.257,iron),(.635,.716,.275,brass),
                        (.866,.995,.368,steel),(.977,1.019,.26,black)):
        pipe((0,-y,.39),(0,-end,.39),r,mat,32)
    for i in range(8):
        a=i*m.pi/4
        x,z=.313*m.cos(a),.39+.313*m.sin(a)
        pipe((x,-.98,z),(x,-1.043,z),.041,iron,6)
    # Sweep one continuous jet, with a broken white crest and a few stray drops.
    verts,faces=[],[]
    for i in range(17):
        t=i/16
        for j in range(24):
            a=j*m.pi/12
            r=.197+.034*t+.017*m.cos(5*a+2*t)
            z=r*m.sin(a)
            verts.append((r*m.cos(a),-.992-.517*t-z*t,.39-.39*t*t+z*(1-.39*t)+.06*t**5*m.sin(7*a)))
            if i:
                k=i*24+j
                h=i*24+(j+1)%24
                faces.append((k-24,h-24,h,k))
    mesh=b.data.meshes.new('Discharge')
    mesh.from_pydata(verts,[],faces)
    obj=b.data.objects.new('Discharge',mesh)
    scene.collection.objects.link(obj)
    b.context.view_layer.objects.active=obj
    finish(water,0)
    mesh.materials.append(foam)
    for f in mesh.polygons:
        f.use_smooth=True
        if f.index%24 in (3,8) and f.index//24 not in (6,7,15): f.material_index=1
    for x,y,z,r in ((-.27,-1.58,.084,.049),(.32,-1.57,.14,.065),(.26,-1.44,.282,.036),(-.143,-1.72,-.06,.039)):
        b.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=(x,y,z))
        finish(foam,0).scale.z=1.38


def lubricated_flumes():
    start('Lubricated flumes | priming the impeller')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.49
    # An open impeller housing with a tangential outlet.
    for z,h,r,mat in ((.02,.16,.91,black),(.168,.348,.975,iron),(.473,.147,1.05,steel),
                      (.605,.044,.814,black),(.64,.032,.748,slate)):
        drum(-.265,0,z,h,r,mat,sides=48)
    for i in range(12):
        a=(i+.5)*m.pi/6
        x,y=-.265+.928*m.cos(a),.928*m.sin(a)
        drum(x,y,.606,.059,.084,iron,sides=6)
        drum(x,y,.657,.025,.048,cream,sides=6)
    for i in range(6):
        a=i*m.pi/3+.26
        # Swept impeller vane with a raised leading edge.
        verts,faces=[],[]
        for j in range(13):
            t=j/12
            angle=a+.79*t*t
            for u,z in ((-.077,.665),(.077,.665),(.059,.77),(-.059,.847)):
                r=.154+.563*t
                verts.append((-.265+r*m.cos(angle)-u*m.sin(angle),r*m.sin(angle)+u*m.cos(angle),z))
                if j:
                    k=len(verts)-1
                    h=4*j+(k+1)%4
                    faces.append((k-4,h-4,h,k))
        faces.extend(((3,2,1,0),(48,49,50,51)))
        mesh=b.data.meshes.new('Vane')
        mesh.from_pydata(verts,[],faces)
        obj=b.data.objects.new('Vane',mesh)
        scene.collection.objects.link(obj)
        b.context.view_layer.objects.active=obj
        finish(brass,.012)
    drum(-.265,0,.672,.174,.245,copper,sides=24)
    drum(-.265,0,.841,.069,.151,steel,sides=6)
    drum(-.265,0,.904,.019,.071,black,sides=12)
    for x,end,r,mat in ((-.143,1.29,.306,iron),(.614,.91,.331,copper),
                        (.582,.656,.363,brass),(.877,.96,.369,brass),
                        (1.157,1.32,.448,steel),(1.314,1.336,.302,black)):
        pipe((x,.594,.356),(end,.594,.356),r,mat,32)
    for i in range(8):
        a=i*m.pi/4
        y,z=.594+.376*m.cos(a),.356+.376*m.sin(a)
        pipe((1.3,y,z),(1.367,y,z),.052,iron,6)
    oil=b.data.materials.new('Lubricant')
    oil.use_nodes=True
    shader=oil.node_tree.nodes['Principled BSDF']
    shader.inputs['Base Color'].default_value=(0,.009,0,1)
    shader.inputs['Specular IOR Level'].default_value=0
    shader.inputs['Emission Strength'].default_value=1
    tint=oil.node_tree.nodes.new('ShaderNodeVertexColor')
    tint.layer_name='Oil'
    oil.node_tree.links.new(tint.outputs[0],shader.inputs['Emission Color'])
    b.ops.mesh.primitive_uv_sphere_add(segments=96,ring_count=80,location=(-.238,.023,2.053))
    drop=finish(oil,0)
    colors=drop.data.color_attributes.new('Oil','FLOAT_COLOR','POINT')
    # Dark oil core, green rim and a wide soft reflection on the left.
    rotation=model.root.rotation_euler.to_matrix()
    for v in drop.data.vertices:
        x,y,z=rotation @ v.co
        u=x/m.sqrt(max(1-z*z,.00001))
        rim=max(0,1+.88*y-.42*z)
        green=.117+.51*max(0,-u)**1.85+.52*min(1,rim)**5+.026*z
        shine=.063*m.exp(-((u+.39)/.25)**8-((z-.2)/.535)**10)
        colors.data[v.index].color=(shine,green+shine*3,shine+.08*green**2,1)
        r=.34*(1-z)**.93+.156
        v.co.x=v.co.x*r+.012*z
        v.co.y*=r
        v.co.z=.895*z-.035*z**7
    for f in drop.data.polygons: f.use_smooth=True


flume()
render('hydraulic-flumes', .687, .337, 4.22)
steel_crate()
render('steel-flume-crates', .786, .695, 3.95)
twin_pump()
render('flume-pump-engineering', 1.073, 1.04, 3.92)
lubricated_flumes()
render('flume-lubricant', 1.043, 1.405, 4.16)

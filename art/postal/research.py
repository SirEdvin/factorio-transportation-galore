"""blender -b -t 2 --python-exit-code 1 -P art/postal/research.py -- OUT"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from research_rig import model, render, cream, brass, paint, slate
from model import start, box, pipe, worn, iron, black, steel, red

oxide = worn('Oxide primer', (.32,.067,.027))
canvas = worn('Waxed dispatch canvas', (.87,.39,.066))
hide = worn('Oiled bridle leather', (.107,.031,.011))
for mat in (hide,canvas):
    shader = mat.node_tree.nodes['Principled BSDF']
    shader.inputs['Metallic'].default_value = 0
    shader.inputs['Roughness'].default_value = .79


def wagon():
    start('Railway postal service | fitted freight wagon')
    model.root.scale.y=1
    model.root.rotation_euler.z=-.584
    box((0,0,.852),(4.83,1.83,.32),black)
    box((0,0,1.036),(4.94,1.98,.166),steel)
    box((0,0,1.772),(4.47,1.76,1.37),slate)
    for side in (-1,1):
        x=side*2.235
        box((x,0,1.741),(.096,1.809,1.185),iron)
        for z in (1.29,1.62,1.95,2.28):
            box((x,0,z),(.211,1.807,.114),slate)
        for y in (-.77,.77):
            box((x,y,1.8),(.24,.153,1.53),steel)
            pipe((x,y,.863),(side*2.594,y,.863),.125,slate)
            pipe((side*2.58,y,.863),(side*2.68,y,.863),.216,iron,24)
        box((side*2.52,0,.783),(.66,.256,.234),black)
        box((side*2.804,0,.783),(.262,.405,.262),slate)
        for dx in (-.459,.459):
            u=side*1.585+dx
            pipe((u,.91,.432),(u,-.91,.432),.116,iron)
            for k in (-1,1):
                for a,b,r,mat in ((.682,.84,.459,black),(.826,.986,.414,steel),
                                  (.964,1.009,.357,iron),(1,1.084,.178,slate),(1.073,1.139,.099,brass)):
                    pipe((u,k*a,.432),(u,k*b,.432),r,mat,32)
        for y in (-.91,.91):
            box((side*1.585,y,.714),(1.85,.203,.157),iron)
            for i in range(3):
                box((side*1.585,y,.364+i*.098),(.473+i*.12,.168,.072),slate)
    for x in (-2.12,-1.62,-1.12,-.56,0,.56,1.12,1.62,2.12):
        box((x,-.905,1.773),(.132,.165,1.348),iron)
        box((x,-.996,1.764),(.068,.045,1.224),steel)
    box((0,0,2.428),(4.72,1.93,.185),black)
    for side in (-1,1):
        box((0,side*.466,2.548),(4.542,.884,.143),slate).rotation_euler.x=-side*.186
        box((0,side*.93,2.483),(4.65,.093,.132),steel)
    box((0,0,2.664),(4.58,.103,.112),iron)
    for x in (-2.16,-1.44,-.72,0,.72,1.44,2.16):
        for side in (-1,1):
            box((x,side*.466,2.632),(.133,.965,.104),steel).rotation_euler.x=-side*.186


def dispatch():
    box((0,-1.028,2.204),(3.926,.246,.246),oxide)
    box((0,-1.151,2.279),(3.943,.088,.082),brass)
    for x in (-1.84,-.84,.84,1.84):
        pipe((x,-1.116,2.194),(x,-1.24,2.194),.081,steel,6)
    for x in (-1.27,.414):
        pipe((x-.198,-1.19,2.188),(x+.198,-1.19,2.188),.151,brass)
        path=[(-1.22,2.212),(-1.377,2.107),(-1.49,1.969),(-1.752,1.964),(-1.838,2.058),(-1.838,2.268)]
        for (y,z),(v,w) in zip(path,path[1:]):
            pipe((x,y,z),(x,v,w),.104,paint)
        pipe((x,-1.838,2.242),(x,-1.838,2.36),.111,steel,top=.063)
    # The steel bail passes over the hook; the flap faces the trackside catcher.
    x=.414
    for k in (-1,1):
        pipe((x+k*.275,-1.625,1.825),(x+k*.275,-1.625,2.111),.065,steel)
    pipe((x-.327,-1.625,2.111),(x+.327,-1.625,2.111),.068,steel)
    pouch=box((x,-1.625,1.186),(1.748,.631,1.342),canvas)
    pouch.modifiers[0].width,pouch.modifiers[0].segments=.208,5
    for y in (-1.786,-1.506):
        pipe((x+.827,y,.599),(x+.882,y,1.052),.037,hide)
        pipe((x+.882,y,1.052),(x+.828,y,1.818),.037,hide)
    for z in (.564,1.823):box((x,-1.628,z),(1.735,.556,.142),hide)
    box((x,-1.92,1.432),(1.669,.117,.742),cream)
    for k in (-1,1):
        pipe((x+k*.69,-1.99,1.718),(x,-1.99,1.284),.05,hide)
        u=x+k*.684
        box((u,-1.66,1.891),(.158,.74,.071),hide)
        box((u,-1.994,1.221),(.158,.122,1.387),hide)
        box((u,-2.066,1.073),(.241,.078,.232),brass)
        box((u,-2.111,1.073),(.121,.026,.097),black)
    pipe((x,-1.985,1.281),(x,-2.073,1.281),.165,red,12)


wagon()
dispatch()
render('railway-postal-service', 1.163, 1.27, 6.84)

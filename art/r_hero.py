import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from chars import *; import props; from props import *
reset(); props.mats()
T = {}
def put(n, x, y, r=0, z=0):
    if n not in T: T[n] = ALL[n](); o = T[n]
    else: o = T[n].copy(); bpy.context.scene.collection.objects.link(o)
    o.location = (x, y, z); o.rotation_euler.z = math.radians(r); return o
put('sala', 0, 0)
for x in (-6.35, 0, 6.35): put('janela', x, 14)
for x, y, r in ((5.6, 11.2, 90), (5.6, 7.6, 90), (-6.6, 11.6, -90)): put('mesa', x, y, r); put('cadeira', x+(.9 if r > 0 else -.9), y+.1, r+165)
put('planta', 3.3, 13.1); put('planta', -3.4, 13.0, 80); put('lixeira', 4.5, 12.3); put('arquivo', 9.4, 12.6, -90); put('arquivo', 9.4, 12.0, -90); put('bebedouro', 9.3, 10.9, -90); put('copiadora', 9.2, 7.8, -90); put('totem', 9.2, 5.6, -90)
for x in (-5, 0, 5):
    for y in (7.6, 11.4): put('luminaria', x, y, 0, 4.68)
def who(n, x, y, r, z=0, tilt=(0, 0), **p):
    a = build(n, **CAST[n]); a.location = (x, y, z); a.rotation_euler = (math.radians(tilt[0]), math.radians(tilt[1]), math.radians(r)); pose(a, **p)
who('chefe', -.75, 11.3, 128, 0, (8, 0), legR=(-88, 0, 0), shinR=(12, 0, 0), legL=(6, 0, 0), armL=(-35, -10, 0), foreL=(-50, 0, 0), armR=(40, 10, 0), foreR=(-50, 0, 0), head=(0, 0, -38), spine=(8, 0, -10))
who('cleber', .75, 13.7, -28, 1.15, (-32, 14), armL=(0, -75, 0), armR=(0, 62, 0), foreL=(0, -20, 0), foreR=(0, 25, 0), legL=(-55, 0, 10), shinL=(50, 0, 0), legR=(-15, 0, -14), shinR=(35, 0, 0), head=(12, 0, 0))
who('paula', 3.0, 11.0, -62, 0, armL=(0, 0, 0), foreL=(-20, -125, 0), armR=(0, 0, 0), foreR=(-20, 125, 0), head=(-4, 0, -14))
who('jorge', 3.9, 9.4, -58, 0, **dict(REST, head=(4, 0, -10)))
who('sandra', -3.6, 11.9, 20, 0, armL=(0, 40, 0), armR=(-20, -36, 0), foreR=(-75, 0, 30), head=(0, 0, 14))
rnd = random.Random(1)
for i in range(16):   # papéis voando
    rbox('papel', (.21, .29, .004), (rnd.uniform(-1.2, 2.2), rnd.uniform(11.6, 14.5), rnd.uniform(.5, 2.9)), M.paper, 0, 1, (rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(0, 3)))
for i in range(26):
    h = rnd.uniform(14, 40); c = rnd.choice(['#9fb4c9', '#c9b6a4', '#b0a4c4', '#d8a08c']); x = -60+i*5.5; y = rnd.uniform(60, 95)
    b = rbox('predio', (rnd.uniform(6, 10), 8, h), (x, y, h/2-20), mat('predio', c, .9), .1, 1)
    for k in range(int(h/2.4)): rbox('jp', (5, .1, 1), (x, y-4.02, h-22-k*2.4), mat('jp', shade(c, .6), .4), 0)
sc = bpy.context.scene
stage(target=(.55, 12.6, 1.25), dist=7.0, cam=(-.42, -1, .16), lens=30, size=(1440, 810), samples=20, floor=False, key=1)
for n in ('key', 'fill', 'rim'): bpy.data.objects.remove(bpy.data.objects[n])
def L(t, loc, tg, e, s, c):
    l = bpy.data.lights.new('l', t); l.energy = e; l.color = c
    if t == 'AREA': l.size = s
    else: l.angle = .04
    o = bpy.data.objects.new('l', l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = (Vector(tg)-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
L('SUN', (-7, 24, 12), (0, 12, 0), 4.5, 0, (1, .88, .7)); L('AREA', (-4, 6, 4.4), (0, 12, 1), 210, 4, (1, .94, .86)); L('AREA', (6, 8, 4.4), (2, 12, 1), 90, 3, (.9, .94, 1))
bg = sc.world.node_tree.nodes['Background']; bg.inputs[0].default_value = (.42, .68, 1, 1); bg.inputs[1].default_value = 1.0
sc.cycles.max_bounces = 5; sc.cycles.use_adaptive_sampling = True; sc.cycles.adaptive_threshold = .05
render('/tmp/cena.png')

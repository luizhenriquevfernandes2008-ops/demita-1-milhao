"""Peças da interface renderizadas em 3D: botões e painéis de 9 fatias, clipe, carimbo e poses dos personagens."""
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from props6 import *; from chars import build, pose, CAST, REST
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'ui'); what = sys.argv[-1]
reset(); mats(); sc = bpy.context.scene
def clear():
    for o in list(sc.collection.objects):
        if o.type in ('MESH', 'ARMATURE'): bpy.data.objects.remove(o)
first = [True]
def shot(name, W, H, px=100, cam=None):
    if first[0]:
        stage(target=(0, 0, 0), dist=12, cam=(0, -1, 0), lens=70, key=1.35, size=(int(W*px), int(H*px)), samples=24, floor=False); first[0] = False
        sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'
    sc.render.resolution_x, sc.render.resolution_y = int(W*px), int(H*px); camera((0, 0, 0), 12, (0, -1, 0), 70)
    sc.camera.data.type = 'ORTHO'; sc.camera.data.ortho_scale = max(W, H)
    if cam: sc.camera.data.type = 'PERSP'; camera(*cam)
    render(os.path.join(OUT, name+'.png')); clear()
if what == 'pecas':
    for n, c, d in (('amarelo', '#ffc02e', '#c07a10'), ('azul', '#4a7df0', '#2546a8'), ('vermelho', '#ec4038', '#96201f'), ('escuro', '#414b82', '#222849'), ('verde', '#3fc877', '#1f7d47')):
        rbox('base', (3.04, .5, .98), (0, .1, -.07), P6('bb'+n, d, .4, coat=.3), .24, 6); rbox('topo', (2.98, .6, .86), (0, -.05, .06), P6('bt'+n, c, .28, coat=.8), .26, 7); shot('btn_'+n, 3.2, 1.2)
    rbox('tabua', (6.0, .5, 5.0), (0, .3, 0), P6('tab', '#a9683a', .45, coat=.35), .22, 5); rbox('tab2', (5.72, .3, 4.72), (0, .12, 0), P6('tab2', '#8a5230', .6), .12, 3); rbox('folha2', (5.4, .06, 4.42), (.05, -.05, -.04), P6('f2', '#e4d9bf', .9), .025, 2); rbox('folha', (5.4, .06, 4.42), (0, -.12, 0), P6('f1', '#fff6e0', .9), .025, 2); shot('painel', 6.2, 5.2)
    me = P6('cl', '#c9d2e2', .22, metal=.75); rbox('b', (2.5, .3, .5), (0, .1, -.12), me, .12, 5); rbox('b2', (1.7, .4, .36), (0, 0, .16), me, .14, 5); tube('arg', [(math.cos(a)*.27, 0, .38+math.sin(a)*.27) for a in [i*math.pi/6 for i in range(13)]], .06, me, 10)
    for s in (1, -1): ball('par', (s*1.0, -.06, -.12), (.08, .05, .08), M.gold, 14, 8)
    shot('clipe', 2.7, 1.5)
    rbox('aro', (3.0, .3, 1.4), (0, .1, 0), P6('ca1', '#6f7fc4', .35, coat=.5), .14, 5); rbox('c', (2.9, .3, 1.3), (0, 0, 0), P6('ca2', '#1f2548', .4, coat=.5), .13, 5); shot('cartao', 3.1, 1.5)
    rbox('b', (2.0, .36, .36), (0, 0, 0), P6('ba', '#ffffff', .25, coat=.8), .18, 7); shot('barra', 2.04, .4)
    rbox('b', (2.0, .3, .36), (0, 0, 0), P6('bf', '#12162e', .5), .16, 6); shot('trilho', 2.04, .4)
    r = P6('car', '#d9252f', .9, emit=.35); t = [txt('DEMITIDO', .8, .02, r, .0, .012, 1)]; xf(t[0], (0, 0, 0), Q)
    for a, b, c in ((4.9, 1.35, .09), (4.6, 1.05, .035)): t += [rbox('q', (a, .03, c), (0, 0, s*b/2), r, 0) for s in (1, -1)]+[rbox('q', (c, .03, b+c), (s*a/2, 0, 0), r, 0) for s in (1, -1)]
    xf(join(t, 'car'), (0, 0, 0), 0, -.14); shot('carimbo', 5.4, 2.6, 80)
    for n, r_ in (('fita', '#e23b34'),):   # faixa de título
        rbox('p', (4.4, .1, .72), (0, .15, -.12), P6('fi2', '#9c1f22', .6), .04, 2); rbox('f', (3.8, .2, .8), (0, 0, .05), P6('fi1', r_, .4, coat=.4), .1, 4); shot('fita', 4.6, 1.1)
    def estrela(k, r0, r1, m, y, seed):   # explosão de quadrinho
        rn = random.Random(seed); q = [V(0, y, 0)]
        for i in range(k*2): a_ = math.pi*i/k; r = (r1*rn.uniform(.86, 1.12) if i % 2 else r0); q.append(V(math.cos(a_)*r*1.45, y, math.sin(a_)*r))
        obj('es', q, [(0, i, i % (2*k)+1) for i in range(1, 2*k+1)], m, False)
    def tinta(c): return mat('tinta', c, 1., emit=1.)
    estrela(13, .98, 1.42, tinta('#14162b'), .1, 4); estrela(13, .88, 1.27, tinta('#ffffff'), 0, 4); estrela(13, .66, .93, tinta('#fff0c2'), -.1, 4); shot('estouro', 4.6, 3.2)
    for e, m, y in ((.0, '#14162b', .1), (-.075, '#ffffff', 0)):
        k = 48; q = [V(math.copysign(abs(math.cos(2*math.pi*i/k))**.75, math.cos(2*math.pi*i/k))*(2.0+e), y, .25+math.copysign(abs(math.sin(2*math.pi*i/k))**.75, math.sin(2*math.pi*i/k))*(.62+e)) for i in range(k)]
        obj('bal', [V(0, y, .25)]+q, [(0, i+1, (i+1) % k+1) for i in range(k)], tinta(m), False); obj('rabo', [(-.32-e*1.5, y, -.2), (.12+e*1.5, y, -.2), (-.42-e*.9, y, -.82-e*2.2)], [(0, 1, 2)], tinta(m), False)
    shot('balao', 4.3, 1.9)
else:
    a = build('chefe', **CAST['chefe']); pose(a, armL=(0, 20, 0), foreL=(-10, 85, 0), armR=(-62, -30, 25), foreR=(-32, 0, 0), head=(4, 0, 6), spine=(0, 0, 6)); a.rotation_euler.z = .25
    shot('pose_chefe', 7.2, 9, 100, ((0, 0, .98), 6.6, (.05, -1, .04), 88))
    a = build('cleber', **CAST['cleber']); pose(a, armL=(-42, 18, 0), foreL=(-45, 0, -12), armR=(-42, -18, 0), foreR=(-45, 0, 12), head=(6, 0, -8))
    p = P6('pap', '#c79a63', .9); rbox('cx', (.5, .34, .3), (0, -.37, .83), p, .012, 2); rbox('cxd', (.46, .3, .02), (0, -.37, .981), P6('pap2', '#6b4a2a', .9), 0)
    for x, w in ((-.32, .5), (.32, -.5)): rbox('aba', (.16, .34, .012), (x, -.37, 1.0), p, 0, 1, (0, w, 0))
    ph = plant(); xf(ph, (.12, -.36, .93)); ph.data.transform(Matrix.Translation((.12, -.36, .93)) @ Matrix.Scale(.34, 4) @ Matrix.Translation((-.12, .36, -.93))); rbox('pt', (.2, .03, .24), (-.1, -.33, 1.06), M.gold, .01, 2, (.2, 0, .1)); rbox('pt2', (.15, .01, .19), (-.1, -.35, 1.062), M.screen, .004, 1, (.2, 0, .1))
    shot('pose_cleber', 7.2, 9, 100, ((0, 0, .92), 6.6, (-.1, -1, .05), 88))

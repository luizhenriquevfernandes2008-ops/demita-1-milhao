"""Decoração nova do escritório, ícones do menu e peças da interface."""
from props5 import *
from props4 import cyl
import props3
def P6(n, c, r=.5, **k): return mat(n, c, r, **k)
def face(o, y): return o
def ftxt(s, size, m, at, dep=.015):   # texto virado para -Y (frente do móvel)
    t = txt(s, size, dep, m, 0, .004, 1); t.data.transform(Matrix.Translation(at) @ Matrix.Rotation(Q, 4, 'X')); return t

def vending():
    b = P6('vend', '#d92f45', .3, coat=.5); o = [rbox('corpo', (1.05, .8, 1.95), (0, 0, .99), b, .05, 4), rbox('pe', (.95, .7, .1), (0, 0, .03), M.dark, .01), rbox('fundo', (.68, .06, 1.3), (-.12, -.385, 1.13), P6('vfundo', '#fff4d6', .6, emit=.55), .02, 2)]
    cs = ['#ffc42e', '#3f8fe0', '#4fc06a', '#ff7a3d', '#b06be0', '#f5f0e2']; rn = random.Random(3)
    for j in range(5):
        o.append(rbox('prat', (.66, .08, .02), (-.12, -.43, .55+j*.25), M.metal, .004, 1))
        for i in range(5):
            c = P6('lanche%d' % rn.randrange(6), cs[rn.randrange(6)], .4); x = -.38+i*.13
            o.append(cyl('lata', .042, .565+j*.25, .7+j*.25, c, (x, -.435, 0), 12, .01) if j % 2 else rbox('pac', (.1, .05, .15), (x, -.435, .645+j*.25), c, .02, 2))
    o += [rbox('mold', (.76, .05, .05), (-.12, -.43, 1.8), M.black, .01), rbox('mold', (.76, .05, .05), (-.12, -.43, .47), M.black, .01), rbox('mold', (.05, .05, 1.38), (-.48, -.43, 1.13), M.black, .01), rbox('mold', (.05, .05, 1.38), (.24, -.43, 1.13), M.black, .01)]
    o += [rbox('painel', (.2, .04, .55), (.385, -.41, 1.3), M.dark, .015), rbox('vis', (.15, .02, .09), (.385, -.435, 1.48), M.screen, .005, 1), rbox('saida', (.6, .05, .2), (-.12, -.4, .27), M.black, .02), rbox('topo', (1.0, .05, .17), (0, -.4, 1.88), P6('vtopo', '#ffe27a', .4, emit=.7), .02)]
    for i in range(9): o.append(rbox('tecla', (.036, .02, .036), (.335+(i % 3)*.05, -.435, 1.36-(i//3)*.05), M.white, .006, 1))
    o.append(ftxt('LANCHINHO', .13, M.red, (0, -.43, 1.88))); return join(o, 'maq_vendas')

def coffee():
    o = [rbox('balcao', (1.5, .62, .84), (0, 0, .44), P6('balc', '#2f5d73', .6), .03, 3), rbox('tampo', (1.6, .7, .06), (0, 0, .89), M.wood, .02, 3)]
    for x in (-.37, .37): o += [rbox('porta', (.68, .02, .68), (x, -.315, .44), P6('balc2', '#3b7690', .5), .02, 2), rbox('px', (.16, .03, .025), (x, -.335, .7), M.gold, .008)]
    o += [rbox('maq', (.5, .42, .52), (-.35, .02, 1.2), P6('caf', '#c9303f', .25, coat=.7), .06, 5), rbox('vao', (.36, .1, .25), (-.35, -.17, 1.1), M.black, .02), rbox('grade', (.38, .16, .03), (-.35, -.2, .945), M.metal, .01), rbox('visor', (.24, .02, .07), (-.35, -.2, 1.36), M.screen, .01, 1), cyl('bico', .025, 1.14, 1.22, M.metal, (-.35, -.18, 0), 10, .006), cyl('xic', .05, .96, 1.06, M.white, (-.35, -.2, 0), 16, .01), cyl('tampa', .14, 1.46, 1.56, P6('graos', '#4a2a18', .5), (-.35, .03, 0), 20, .02)]
    for i in range(3): o.append(cyl('copo', .05, .92+i*.05, 1.02+i*.05, M.white, (.12, -.08, 0), 14, .008))
    o += [cyl('pote', .1, .92, 1.16, P6('vidrop', '#d6f1ff', .1, alpha=.35), (.36, -.02, 0), 20, .02), cyl('biscoito', .08, .93, 1.08, P6('bisc', '#d99a4e', .8), (.36, -.02, 0), 16, .02), cyl('tampa', .104, 1.15, 1.19, M.red, (.36, -.02, 0), 20, .012)]
    o += [rbox('quadro', (.95, .04, .5), (.0, .3, 1.95), M.wood2, .02), rbox('lousa', (.87, .03, .42), (0, .28, 1.95), P6('lousa', '#22352f', .8), .01, 1), ftxt('CAFÉ: SÓ PRA QUEM FICA', .058, M.paper, (0, .262, 2.02), .004), ftxt('(ninguém fica)', .05, M.yellow, (0, .262, 1.89), .004)]
    return join(o, 'estacao_cafe')

def tv(kind=0):
    """Televisão de teto: origem no teto, tela para -Y."""
    o = [cyl('haste', .035, -.55, 0, M.metal, (0, .06, 0), 12, .004), rbox('sup', (.3, .2, .04), (0, .06, -.02), M.dark, .01), rbox('corpo', (1.7, .1, 1.0), (0, 0, -1.02), M.black, .03, 4), rbox('tela', (1.58, .02, .88), (0, -.052, -1.02), P6('tvf', '#17305e', .3, emit=.5), .004, 1)]
    lit = lambda c: P6('tv'+c, c, .4, emit=1.2); y = -.066
    if kind == 0:
        o.append(ftxt('DEMISSÕES', .14, lit('#ffd23f'), (-.3, y, -.7), .003))
        for i, hh in enumerate((.1, .16, .15, .26, .36, .52)): o.append(rbox('barra', (.14, .008, hh), (-.62+i*.2, y, -1.38+hh/2), lit('#4fe08a' if i < 5 else '#ff5a5f'), .004, 1))
        P_ = [V(-.62, y-.006, -1.2), V(-.22, y-.006, -1.16), V(.18, y-.006, -1.0), V(.5, y-.006, -.78)]; o.append(tube('linha', P_, .014, lit('#ffffff'), 6, 0)); o.append(ftxt('+999%', .13, lit('#ff5a5f'), (.56, y, -.68), .003))
    else:
        o.append(ftxt('FUNCIONÁRIO', .13, lit('#ffd23f'), (.24, y, -.72), .003)); o.append(ftxt('DO SEGUNDO', .13, lit('#ffd23f'), (.24, y, -.88), .003)); o.append(ftxt('(já demitido)', .1, lit('#ffffff'), (.24, y, -1.15), .003))
        o += [cyl_y('rosto', .15, lit('#f0b48c'), (-.53, y, -.93)), cyl_y('olho', .02, M.black, (-.58, y-.008, -.92)), cyl_y('olho', .02, M.black, (-.48, y-.008, -.92)), rbox('corpo2', (.36, .008, .2), (-.53, y, -1.24), lit('#5b9fe0'), .003, 1)]
    return join(o, 'tv%d' % kind)
def cyl_y(n, r, m, at): return xf(cyl(n, r, -.004, .004, m, (0, 0, 0), 20, .001), at, Q)

def shelf():
    rn = random.Random(8); o = [rbox('lat', (.05, .38, 2.0), (x, 0, 1.0), M.wood2, .01) for x in (-.62, .62)]+[rbox('fundo', (1.24, .03, 1.96), (0, .17, 1.0), M.wood2, .005, 1)]
    cs = ['#d94f4f', '#3f7fd0', '#3f9b6a', '#f2b134', '#8a5fc0', '#e8e2d2', '#2f3a55']
    for j in range(5):
        z = .06+j*.47; o.append(rbox('prat', (1.24, .36, .04), (0, 0, z), M.wood, .008))
        if j == 4: break
        x = -.55
        while x < .5:
            if rn.random() < .12 and x < .3: o += [cyl('vaso', .06, z+.02, z+.13, M.terra, (x+.08, -.02, 0), 14, .01), ball('pl', (x+.08, -.02, z+.2), (.09, .09, .1), M.leaf2, 10, 7)]; x += .2; continue
            w = rn.uniform(.045, .09); hh = rn.uniform(.28, .37); c = rn.randrange(7); o.append(rbox('pasta', (w-.006, .26, hh), (x+w/2, -.02, z+.02+hh/2), P6('pasta%d' % c, cs[c], .6), .008, 1)); o.append(rbox('et', (w*.55, .01, .07), (x+w/2, -.152, z+.24), M.paper, .002, 1)); x += w
    return join(o, 'estante')

def aquarium():
    o = [rbox('movel', (1.7, .6, .75), (0, 0, .39), M.wood2, .03, 3), rbox('tampo', (1.76, .64, .05), (0, 0, .78), M.dark, .01), rbox('fundo', (1.6, .5, .08), (0, 0, .85), P6('areia', '#f0d9a0', .9), .02), rbox('agua', (1.58, .5, .72), (0, 0, 1.22), P6('agua', '#5cc8f0', .05, alpha=.32), .01, 1), rbox('luz', (1.7, .58, .08), (0, 0, 1.63), M.dark, .02), rbox('luz2', (1.5, .4, .02), (0, 0, 1.585), P6('aql', '#d8f6ff', .4, emit=1.5), .004, 1)]
    rn = random.Random(2)
    for i in range(7):
        x = -.68+i*.22+rn.uniform(-.05, .05); hh = rn.uniform(.2, .45); o.append(loft('alga', [((x, .12, .87), .02, .008), ((x+.03, .12, .87+hh*.5), .03, .008), ((x-.01, .12, .87+hh), .004, .003)], M.leaf2 if i % 2 else M.leaf, n=8))
    for i, (x, z, c, s) in enumerate(((-.5, 1.3, '#ff7a2f', 1), (.1, 1.15, '#ffd23f', -1), (.5, 1.38, '#f0508a', 1), (-.1, 1.42, '#ff7a2f', -1), (.35, 1.02, '#8f6be0', 1))):
        m = P6('peixe%d' % i, c, .3, emit=.15); o += [ball('peixe', (x, -.05, z), (.085, .035, .055), m, 14, 9), loft('cauda', [((x-s*.06, -.05, z), .012, .012), ((x-s*.13, -.05, z), .01, .05)], m, n=8), ball('ol', (x+s*.05, -.08, z+.012), .012, M.white, 8, 6), ball('ol', (x+s*.053, -.091, z+.012), .006, M.black, 6, 4)]
    o += [ball('pedra', (.62, .05, .9), (.13, .1, .09), M.metal, 10, 7), ball('pedra', (-.7, .0, .89), (.09, .08, .07), M.dark, 10, 7)]; return join(o, 'aquario')

def arcade():
    b = P6('arc', '#5a34c8', .35, coat=.4); pr = [(-.42, .02), (-.42, .82), (-.52, .95), (-.3, 1.12), (-.22, 1.62), (-.4, 1.74), (-.4, 1.98), (.35, 1.98), (.4, .02)]; o = []
    for s in (1, -1):
        vs = [V(s*.37+q, y, z) for q in (-.03, .03) for y, z in pr]; k = len(pr); fs = [tuple(range(k)), tuple(range(2*k-1, k-1, -1))]+[(i, (i+1) % k, (i+1) % k+k, i+k) for i in range(k)]; o.append(fix_normals(obj('lat', vs, fs, P6('arc2', '#ffc42e', .35, coat=.4), smooth=False)))
    o += [rbox('corpo', (.7, .72, .84), (0, .02, .46), b, .01), rbox('fundo', (.7, .5, 1.1), (0, .12, 1.4), b, .01), rbox('tela', (.6, .02, .46), (0, -.17, 1.36), P6('arct', '#10204a', .2, emit=.5), .004, 1, (-.16, 0, 0)), rbox('mesa', (.7, .26, .05), (0, -.42, .97), M.dark, .01, 2, (.35, 0, 0)), rbox('topo', (.7, .1, .22), (0, -.36, 1.86), P6('arcm', '#ff5a8a', .4, emit=.9), .01), ftxt('CHUTA CHEFE', .095, M.white, (0, -.42, 1.86))]
    for i, c in enumerate(('#ff5a5f', '#4fe08a', '#ffd23f')): o.append(ball('bot', (.08+i*.09, -.45, 1.0), (.03, .03, .02), P6('ab%d' % i, c, .3, emit=.6), 10, 6))
    o += [cyl('man', .012, .98, 1.1, M.metal, (-.18, -.42, 0), 8, .002), ball('bola', (-.18, -.42, 1.12), .035, M.red, 12, 8)]
    for i in range(12): a, b_ = i % 6, i//6; o.append(rbox('inv', (.05, .006, .04), (-.2+a*.08, -.205+b_*.012, 1.46-b_*.08), P6('inv%d' % b_, ('#4fe08a', '#ff5a5f')[b_], .4, emit=1.4), .004, 1))
    o.append(rbox('nave', (.07, .006, .03), (0, -.145, 1.2), P6('nave', '#ffffff', .4, emit=1.4), .004, 1)); return join(o, 'fliperama')

def beanbag(c='#ff7a3d'):
    m = P6('puff', c, .9); return join([loft('puff', [((0, 0, .02), .3, .3), ((0, 0, .04), .46, .46), ((0, 0, .2), .52, .52), ((0, .05, .42), .42, .4), ((0, .13, .66), .27, .22), ((0, .17, .78), .1, .08), ((0, .17, .8), .03, .03)], m, n=18), ball('no', (0, .17, .82), .035, P6('puff2', '#c9502a', .9), 10, 6)], 'puff')

def monstera():
    rn = random.Random(6); o = [lathe('vaso', [(.001, 0), (.2, 0), (.24, .05), (.3, .4), (.31, .44), (.27, .44), (.25, .36), (.001, .36)], (0, 0, 0), P6('vasob', '#f4f1ea', .35, coat=.4), 28), lathe('aro', [(.283, .28), (.292, .28), (.297, .33), (.288, .33)], (0, 0, 0), M.gold, 28)]
    for i in range(13):
        a = i*2.4; t = i/12; hh = .75+1.05*t; r = .5-.22*t; e = V(math.cos(a)*r, math.sin(a)*r, hh); o.append(tube('caule', [(0, 0, .35), V(e.x*.4, e.y*.4, hh*.7), e], .012, M.leaf, 6)); u = V(math.cos(a), math.sin(a), -.25).normalized(); s = V(-math.sin(a), math.cos(a), 0); L = .3-.05*t
        vs = [e]; n = 18
        for k in range(n): b = -2.75+5.5*k/(n-1); rr = L*(.62+.42*math.cos(b*.5))*(1 if k % 3 else .68); vs.append(e+u*(math.cos(b)*rr+L*.35)+s*math.sin(b)*rr+V(0, 0, -.06*math.cos(b)**2-.05*abs(math.sin(b))))
        lf = obj('folha', vs, [(0, k, k+1) for k in range(1, n)], (M.leaf, M.leaf2, P6('folha3', '#2f7d4a', .5))[i % 3]); so = lf.modifiers.new('s', 'SOLIDIFY'); so.thickness = .012; apply_mods(lf); o.append(lf)
    return join(o, 'monstera')

def aircon(): return join([rbox('corpo', (1.15, .26, .36), (0, .0, 0), M.white, .05, 4), rbox('aba', (1.0, .1, .03), (0, -.12, -.15), M.metal, .01, 2, (.5, 0, 0)), rbox('fre', (1.0, .02, .05), (0, -.125, -.09), M.dark, .01), rbox('led', (.03, .01, .012), (.45, -.135, .05), M.green, .002, 1)]+[rbox('gr', (1.0, .015, .008), (0, -.128, .03+i*.03), M.metal, .002, 1) for i in range(4)], 'ar_cond')
def extinguisher(): return join([cyl('ext', .085, .0, .46, M.red, (0, 0, 0), 20, .03), cyl('gar', .035, .45, .53, M.metal, (0, 0, 0), 12, .005), rbox('al', (.05, .16, .025), (0, -.05, .55), M.black, .008), tube('mang', [(0, .02, .52), (.12, .0, .45), (.12, -.02, .2), (.1, -.03, .1)], .014, M.black, 8), rbox('rot', (.1, .012, .13), (0, -.083, .26), M.paper, .004, 1), rbox('placa', (.26, .015, .26), (0, .1, .95), M.red, .01, 1)], 'extintor')

def neon():
    """Letreiro de saída: seta que aponta para a janela."""
    pk, ye = P6('neonr', '#ff3f7a', .4, emit=3), P6('neona', '#ffe06a', .4, emit=2.6); o = [rbox('placa', (3.5, .06, .82), (0, 0, 0), P6('neonp', '#1a1838', .4, coat=.4), .05, 3)]
    for a, b in (((-1.66, .33), (1.66, .33)), ((1.66, .33), (1.66, -.33)), ((1.66, -.33), (-1.66, -.33)), ((-1.66, -.33), (-1.66, .33))): o.append(tube('tubo', [(a[0], -.05, a[1]), ((a[0]+b[0])/2, -.05, (a[1]+b[1])/2), (b[0], -.05, b[1])], .017, pk, 6, 0))
    t = ftxt('SAÍDA', .56, ye, (0, -.05, -.02), .012); o.append(t)
    for s in (1, -1):
        for d in (0, .24): o.append(tube('seta', [(s*(1.05+d)-.09, -.05, .12), (s*(1.05+d), -.05, -.12), (s*(1.05+d)+.09, -.05, .12)], .02, pk, 6, 0))
    return join(o, 'neon_saida')

def bunting():
    """Bandeirinhas de um lado ao outro do teto (18 m em X)."""
    o = []; f = lambda x: -.55*(1-(x/9)**2); cs = ['#e23b34', '#ffc42e', '#3f8fe0', '#4fc06a', '#ff7ab0']
    o.append(tube('fio', [(-9+i*.75, 0, f(-9+i*.75)) for i in range(25)], .012, M.white, 5, 0))
    for i in range(36):
        x = -8.75+i*.5; z = f(x); m = P6('band%d' % (i % 5), cs[i % 5], .8); b = obj('b', [(x-.17, 0, z), (x+.17, 0, z), (x, .02, z-.36)], [(0, 1, 2)], m, False); so = b.modifiers.new('s', 'SOLIDIFY'); so.thickness = .012; apply_mods(b); o.append(b)
    return join(o, 'bandeirinhas')

def whiteboard():
    o = [rbox('mold', (1.9, .05, 1.1), (0, 0, 1.45), M.metal, .02), rbox('q', (1.8, .03, 1.0), (0, -.02, 1.45), M.paper, .005, 1), rbox('ap', (1.2, .12, .03), (0, -.06, .9), M.metal, .01), ftxt('PLANO DE CARREIRA', .13, M.blue, (0, -.04, 1.8), .004)]
    for x in (-.8, .8): o += [rbox('pe', (.05, .05, 1.0), (x, .02, .5), M.metal, .01), rbox('pe2', (.05, .6, .05), (x, .02, .04), M.metal, .015)]
    o += [rbox('mesa', (.3, .01, .2), (-.6, -.04, 1.4), P6('pb', '#8fc1f0', .8), .01, 1), ftxt('você', .08, M.dark, (-.6, -.05, 1.4), .003), rbox('jan', (.3, .01, .34), (.6, -.04, 1.36), P6('pj', '#ffd98a', .8), .01, 1), ftxt('janela', .07, M.dark, (.6, -.05, 1.36), .003), tube('seta', [(-.38, -.05, 1.42), (0, -.05, 1.58), (.38, -.05, 1.42)], .014, M.red, 6), tube('p', [(.28, -.05, 1.5), (.39, -.05, 1.41), (.27, -.05, 1.38)], .014, M.red, 6, 0)]
    for i, c in enumerate((M.red, M.blue, M.leaf)): o.append(rbox('can', (.12, .02, .02), (-.3+i*.18, -.08, .93), c, .006, 1))
    return join(o, 'quadro_branco')

ALL6 = dict(maq_vendas=vending, estacao_cafe=coffee, tv0=tv, tv1=lambda: tv(1), estante=shelf, aquario=aquarium, fliperama=arcade, puff=beanbag, puff_b=lambda: beanbag('#38b6a0'), monstera=monstera, ar_cond=aircon, extintor=extinguisher, neon_saida=neon, bandeirinhas=bunting, quadro_branco=whiteboard)

# ---- ícones do menu
def gear():
    m = P6('eng', '#aeb8cc', .3, metal=.6); o = [loft('aro', [((0, 0, z), r, r) for r, z in ((.38, -.14), (.72, -.14), (.76, -.1), (.76, .1), (.72, .14), (.38, .14), (.38, -.14))], m, n=40, sub=0, caps=False)]
    for i in range(8): a = i*math.pi/4; o.append(rbox('d', (.32, .3, .26), (0, 0, 0), m, .05, 3)); xf(o[-1], (math.cos(a)*.82, math.sin(a)*.82, 0), 0, 0, a)
    return xf(join(o, 'g'), (0, 0, 0), Q)
def door(): return join([rbox('bat', (1.1, .16, 1.9), (0, .05, .95), M.wood2, .03), rbox('vao', (.9, .06, 1.75), (0, -.02, .9), M.dark, .01), xf(rbox('fol', (.86, .08, 1.7), (.43, 0, .88), P6('fol', '#e23b34', .4, coat=.4), .03), (-.43, -.06, 0), 0, 0, -.95), ball('mac', (.03, -.8, .9), .06, M.gold, 12, 8)], 'd')
def clapper():
    o = [rbox('c', (1.5, .12, .95), (0, 0, 0), P6('claq', '#2c3560', .4, coat=.3), .05)]
    for j, r in ((0, 0), (1, -.3)):
        b = [rbox('b', (1.5, .13, .22), (0, 0, 0), M.white, .03)]+[rbox('l', (.16, .14, .23), (-.55+i*.36, 0, 0), M.black, .01, 1, (0, .5, 0)) for i in range(4)]; g = join(b, 'x'); xf(g, (.75, 0, 0)); xf(g, (-.75, 0, .6+j*.23), 0, r); o.append(g)
    o.append(ball('pl', (0, -.07, -.02), .01, M.white, 6, 4)); t = obj('play', [(-.18, -.09, .22), (-.18, -.09, -.26), (.26, -.09, -.02)], [(0, 1, 2)], M.yellow, False); s = t.modifiers.new('s', 'SOLIDIFY'); s.thickness = .05; apply_mods(t); o.append(t); return join(o, 'c')
def friends():
    o = []
    for x, y, c, s, h_ in ((-.42, .15, '#5b9fe0', '#f0b48c', '#5a321c'), (.42, .15, '#f2b134', '#7d4a2d', '#2a1812'), (0, -.25, '#262b45', '#f2a98c', '#1d1a20')):
        o += [loft('corpo', [((x, y, 0), .36, .22), ((x, y, .3), .35, .21), ((x, y, .52), .16, .13)], P6('am'+c, c, .6), n=16), ball('cab', (x, y, .82), .28, P6('pe'+s, s, .5), 20, 14), ball('cab2', (x, y+.05, .93), (.29, .28, .23), P6('ca'+h_, h_, .5), 20, 14)]
        for k in (1, -1): o.append(ball('o', (x+k*.1, y-.26, .81), (.045, .03, .06), M.white, 10, 8)); o.append(ball('p', (x+k*.09, y-.288, .81), (.02, .012, .03), M.black, 8, 6))
    return join(o, 'a')
def note(): m = P6('nota', '#7a5cf0', .3, coat=.5); return join([ball('n', (-.4, 0, -.55), (.27, .14, .2), m, 18, 12), ball('n', (.4, 0, -.4), (.27, .14, .2), m, 18, 12), rbox('h', (.09, .1, 1.1), (-.18, 0, 0), m, .03), rbox('h', (.09, .1, 1.1), (.62, 0, .15), m, .03), rbox('b', (.9, .11, .24), (.22, 0, .6), m, .04, 3, (0, -.185, 0))], 'n')
def speaker():
    m = P6('alto', '#3f8fe0', .35, coat=.4); o = [rbox('c', (.4, .3, .5), (-.55, 0, 0), m, .06), xf(lathe('cone', [(.001, 0), (.22, 0), (.62, .5), (.62, .58), (.5, .58), (.001, .3)], (0, 0, 0), m, 32), (-.45, 0, 0), 0, Q)]
    for i, r in enumerate((.45, .75)): o.append(tube('onda', [(.25+math.cos(a)*r, 0, math.sin(a)*r) for a in [-.8+k*.2 for k in range(9)]], .06, M.yellow, 8))
    return join(o, 's')
def mouse(): return join([loft('m', [((0, -.75, 0), .1, .06), ((0, -.7, .02), .38, .16), ((0, -.2, .06), .47, .27), ((0, .35, .06), .47, .27), ((0, .72, .02), .3, .16), ((0, .77, 0), .1, .06)], M.white, n=22, up=(1, 0, 0)), rbox('l', (.03, .75, .06), (0, -.42, .28), M.dark, .01, 1, (.12, 0, 0)), rbox('r', (.12, .24, .12), (0, -.4, .28), M.red, .05), tube('f', [(0, .75, 0), (0, 1.0, .05), (.25, 1.15, 0)], .035, M.dark, 8)], 'm')
def monitor(): return join([rbox('m', (1.7, .12, 1.1), (0, 0, .2), M.dark, .06), rbox('t', (1.52, .04, .92), (0, -.06, .2), P6('tl', '#3f8fe0', .3, emit=.4), .02), rbox('p', (.16, .1, .4), (0, .04, -.5), M.metal, .03), rbox('b', (.7, .4, .07), (0, 0, -.7), M.metal, .03)]+[rbox('e', (.26, .03, .06), (s*.5, -.09, .2+q*.28), M.white, .01) for s in (1, -1) for q in (1, -1)]+[rbox('e', (.06, .03, .24), (s*.6, -.09, .2+q*.2), M.white, .01) for s in (1, -1) for q in (1, -1)], 'm')
def star(): 
    k = 10; pts = [V(math.sin(i*math.pi/5)*(1 if i % 2 == 0 else .48), 0, math.cos(i*math.pi/5)*(1 if i % 2 == 0 else .48)) for i in range(k)]; vs = [V(0, -.28, 0), V(0, .28, 0)]+pts; return fix_normals(subd(obj('e', vs, [(0, 2+i, 2+(i+1) % k) for i in range(k)]+[(1, 2+(i+1) % k, 2+i) for i in range(k)], P6('estr', '#ffc42e', .25, coat=.6), False), 0))
def plug(): return join([rbox('a', (.8, .4, .7), (-.55, 0, 0), P6('plg', '#38c172', .35, coat=.4), .12, 4), rbox('b', (.8, .4, .7), (.65, 0, 0), P6('plg2', '#ff7a3d', .35, coat=.4), .12, 4)]+[rbox('p', (.35, .1, .12), (0, 0, z), M.metal, .03) for z in (.17, -.17)]+[tube('f', [(-.9, 0, 0), (-1.2, 0, -.15), (-1.3, 0, -.6)], .06, M.dark, 8), tube('f', [(1.0, 0, 0), (1.3, 0, .15), (1.4, 0, .6)], .06, M.dark, 8)], 'p')
def redo(): m = P6('redo', '#ff7a3d', .35, coat=.5); o = [tube('a', [(math.cos(a)*.7, 0, math.sin(a)*.7) for a in [.6+i*.52 for i in range(10)]], .14, m, 12)]; c = V(math.cos(.6)*.7, 0, math.sin(.6)*.7); o.append(xf(lathe('s', [(.001, 0), (.36, 0), (.001, .5)], (0, 0, 0), m, 24), c, 0, 2.25)); return join(o, 'r')
MENU_ICONS = dict(m_opcoes=gear, m_sair=door, m_filme=clapper, m_amigos=friends, m_musica=note, m_som=speaker, m_mouse=mouse, m_tela=monitor, m_estrela=star, m_entrar=plug, m_zero=redo, tv=lambda: tv(0))

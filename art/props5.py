"""Uma sede e uma sala por nível da empresa. Frente (rua) em +Y; o andar do escritório fica entre z=0 e z=4.9."""
from props4 import *
import props3 as q3
pi = math.pi; X1 = 10.65; D = 28.3
BASE = (18, 25, 32, 39, 45)     # quantos metros de prédio existem abaixo do escritório em cada nível
def lado(narrow): return -10.35 if narrow else -50.75
def letreiro(s, size, m, at, back=None, depth=.5):
    """Letras viradas para a rua."""
    o = []
    for mm, dep, off, dy in ((m, depth, 0, 0), (back, .1, .1, -.4)):
        if mm is None: continue
        t = txt(s, size, dep, mm, .06, off, 2); t.data.transform(Matrix.Translation((at[0], at[1]+dy, at[2])) @ Matrix.Rotation(pi, 4, 'Z') @ Matrix.Rotation(Q, 4, 'X')); o.append(t)
    return o
def faces(x0, h, z0, colw, rowh, jw, jh, sides=True, d=D, x1=X1, y=0):
    W = x1-x0; cx = (x0+x1)/2; r = max(1, int(h/rowh)); f = [((cx, y+d/2, z0), (1, 0, 0), W-.8, h, (0, 1, 0), max(1, round(W/colw)), r, jw, jh), ((cx, y-d/2, z0), (1, 0, 0), W-.8, h, (0, -1, 0), max(1, round(W/colw)), r, jw, jh)]
    if sides: f += [((x1, y, z0), (0, 1, 0), d-.8, h, (1, 0, 0), max(1, round(d/colw)), r, jw, jh), ((x0, y, z0), (0, 1, 0), d-.8, h, (-1, 0, 0), max(1, round(d/colw)), r, jw, jh)]
    return f
def casca(x0, m, tr, roof=1.2):
    """Paredes laterais e de trás do andar do escritório, laje e teto."""
    W = X1-x0; cx = (x0+X1)/2
    return [rbox('pl', (.3, D, 5.1), (X1, 0, 2.4), m, 0), rbox('pl', (.3, D, 5.1), (x0, 0, 2.4), m, 0), rbox('pf', (W, .2, 5.1), (cx, -14.4, 2.4), m, 0), rbox('laje', (W+.6, D+.8, .5), (cx, 0, -.36), tr, .06, 1), rbox('teto', (W+.6, D+.8, .5), (cx, 0, 5.05), tr, .06, 1), rbox('plat', (W+.2, D+.4, roof), (cx, 0, 5.2+roof/2), m, 0), rbox('plat2', (W+.7, D+.9, .3), (cx, 0, 5.3+roof), tr, .05, 1)]

def _janela0(o, x, z, y, rn, M_, detalhe=True):
    """Janela em arco com moldura, peitoril, cortina e tralha do lado de fora."""
    cr, vid, lit, cor, fl, fe, ta = M_; w, hh = 2.0, 2.3; acesa = rn.random() < .4
    o += [rbox('mold', (w+.62, .34, hh+.1), (x, y+.1, z), cr, .05, 1), xf(cyl('arco', w/2+.31, 0, .34, cr, k=24, b=.04), (x, y+.27, z+hh/2), Q)]
    o += [rbox('vao', (w, .1, hh), (x, y+.26, z), lit if acesa else vid, 0), xf(cyl('vaoarco', w/2, 0, .1, lit if acesa else vid, k=24, b=.01), (x, y+.31, z+hh/2), Q)]
    for s in (1, -1): o.append(loft('cort', [((x+s*(w/2-.2), y+.33, z+hh/2+.55), .16, .05), ((x+s*(w/2-.3), y+.33, z+.5), .3, .06), ((x+s*(w/2-.16), y+.33, z-.35), .12, .05), ((x+s*(w/2-.2), y+.33, z-hh/2+.05), .2, .05)], cor[rn.randrange(len(cor))], n=8, sub=0))
    o += [rbox('mont', (.1, .1, hh+.9), (x, y+.38, z+.4), cr, .02, 1), rbox('trav', (w, .1, .1), (x, y+.38, z+hh/2), cr, .02, 1), rbox('trav', (w, .1, .1), (x, y+.38, z-.1), cr, .02, 1)]
    o += [rbox('peit', (w+1.0, .62, .2), (x, y+.3, z-hh/2-.12), cr, .05, 1), loft('chave', [((x, y+.34, z+hh/2+w/2-.02), .16, .16, 4), ((x, y+.4, z+hh/2+w/2+.5), .25, .22, 4)], cr, n=8, sub=0)]
    for s in (1, -1): o.append(loft('mao', [((x+s*1.1, y+.42, z-hh/2-.2), .12, .16, 4), ((x+s*1.1, y+.24, z-hh/2-.62), .08, .06, 4)], cr, n=8, sub=0))
    if not detalhe: return
    k = rn.random()
    if k < .45:      # floreira teimosa
        o.append(rbox('flor', (w+.3, .5, .42), (x, y+.68, z-hh/2+.12), ta, .06, 2))
        for i in range(7): o.append(ball('f', (x-1+i*.34, y+.7+rn.uniform(-.1, .1), z-hh/2+.42+rn.uniform(0, .1)), rn.uniform(.18, .27), fl[i % len(fl)], 8, 6))
        for i in range(4): o.append(tube('cai', [(x-.9+i*.6, y+.95, z-hh/2+.3), (x-.85+i*.6, y+1.02, z-hh/2-.1), (x-.9+i*.6, y+.98, z-hh/2-.35-rn.random()*.4)], .07, fl[1], 6, 0))
    elif k < .62:    # ar-condicionado com suporte
        a = P('arcond', '#e4dfcf', .6); o += [rbox('ar', (1.25, .85, .82), (x+.2, y+.75, z-hh/2+.42), a, .1, 3), xf(cyl('vent', .3, 0, .05, P('argr', '#6f6c60', .8), k=18), (x+.02, y+1.2, z-hh/2+.42), Q)]+[rbox('gr', (.22, .03, .04), (x+.6, y+1.19, z-hh/2+.22+i*.13), P('argr', '#6f6c60', .8), 0) for i in range(4)]
    elif k < .78:    # veneziana aberta, uma torta
        for s in (1, -1):
            v = rbox('ven', (.95, .1, hh), (0, 0, 0), fl[3], .03, 1); g = [v]+[rbox('vl', (.75, .06, .09), (0, .06, -hh/2+.25+i*.23), fl[4], .01, 1) for i in range(9)]; g = join(g, 'v'); xf(g, (x+s*1.72, y+.2, z-(.08 if s > 0 else 0)), 0, .09 if s > 0 else 0); o.append(g)

def hq0(narrow=True):
    """Sobradão velho de tijolo: descascado e remendado, mas com charme."""
    x0 = lado(narrow); W = X1-x0; cx = (x0+X1)/2; h = BASE[0]; rn = random.Random(11); y = D/2
    br = P('tij0', '#b4553c', .92); bt = [P('tij0%d' % i, c, .92) for i, c in enumerate(('#c96a4c', '#9c4632', '#d98462', '#8a3b2c'))]; cr = P('pedra0', '#ecd9b4', .8); cr2 = P('pedra0b', '#cdb188', .85); fe = P('ferro0', '#2f4a4e', .5); ta = P('tabua0', '#7d5232', .8)
    fl = [P('folha0', '#4b8f4a', .9), P('folha0b', '#6fae4f', .9), P('flor0', '#f0657f', .8), P('ven0', '#2f7f86', .6), P('ven0b', '#25666c', .6)]
    M_ = (cr, P('vid0', '#2c4a66', .12, metal=.25), P('lit0', '#ffc766', .4, emit=.75), [P('cort0', '#e9e0cc', .9), P('cort1', '#d9635a', .9), P('cort2', '#5fa39a', .9)], fl, fe, ta)
    o = [rbox('c', (W, D, h), (cx, 0, -h/2-.4), br, 0)]+casca(x0, br, cr, .7)
    F = faces(x0, h-5, -h+4.6, 4.2, 4.2, 2.0, 2.6); o.append(windows([(c, u, a, t, V(*nn)*2.4, k, r_, jw+.6, jh+.6) for c, u, a, t, nn, k, r_, jw, jh in F[1:]], [cr], 4)); o.append(windows([(c, u, a, t, V(*nn)*4, k, r_, jw, jh) for c, u, a, t, nn, k, r_, jw, jh in F[1:]], [M_[1], M_[1], M_[2]], 4, .3))
    n = max(4, round(W/4.2)); zs = [-3.55-4.5*j for j in range(3)]
    for i in range(int(W*11)):       # tijolos soltos em relevo, em fiadas
        r = rn.randrange(int((h-4.5)/.3)); x = x0+.5+(rn.randrange(int(W/.75)-1)+(.5 if r % 2 else 0))*.75
        o.append(rbox('tj', (.7, .1, .25), (x+.2, y+.02, -.9-r*.3), bt[rn.randrange(4)], 0))
    for i in range(int(W/5)):        # reboco antigo descascando, contorno irregular
        x = rn.uniform(x0+2, X1-2); z = rn.uniform(-h+6, -2); k = 11; R = [rn.uniform(.75, 1.25) for _ in range(k)]; sx = rn.uniform(.8, 1.7); vs = [V(x+math.cos(2*pi*t/k)*R[t]*sx, y+e, z+math.sin(2*pi*t/k)*R[t]*.8) for e in (0, .075) for t in range(k)]
        o.append(fix_normals(obj('reb', vs, [tuple(range(k, 2*k))]+[(t, (t+1) % k, (t+1) % k+k, t+k) for t in range(k)], P('reboco0', '#dcb38a', .95), False)))
    ex = x0+W*(1.5/n) if narrow else X1-W*(1.5/n)
    for j, z in enumerate(zs):
        o += [rbox('friso', (W+.3, .5, .22), (cx, y+.1, z-2.0), cr, .06, 1), rbox('friso2', (W+.2, .34, .14), (cx, y+.08, z-2.2), cr2, 0)]
        for i in range(n): x = x0+(i+.5)*W/n; _janela0(o, x, z, y, rn, M_, abs(x-ex) > W/n*.8)
    for s in (x0+.35, X1-.35):       # cunhais de pedra nas quinas
        for k in range(int((h-4)/.8)): o.append(rbox('cunh', (1.15 if k % 2 else .8, .5, .7), (s+(.17 if s < cx else -.17)*(k % 2), y+.06, -.95-k*.8), cr if k % 3 else cr2, .07, 1))
    # cornija trabalhada em cima das janelas do escritório
    for z, d, a, m in ((4.95, .75, .3, cr), (5.3, .5, .5, cr2), (5.95, 1.0, .3, cr), (6.25, 1.35, .26, cr)): o.append(rbox('corn', (W+d, d+.5, a), (cx, y+d/4, z), m, .07, 2))
    for i in range(int(W/.9)): o.append(rbox('dent', (.42, .4, .32), (x0+.5+i*.9, y+.55, 5.66), cr, .05, 1))
    for i in range(int(W/4.2)+1): x = x0+.6+i*(W-1.2)/int(W/4.2); o.append(loft('misu', [((x, y+.95, 5.9), .2, .28, 4), ((x, y+.8, 5.4), .19, .22, 4), ((x, y+.45, 4.9), .15, .1, 4)], cr, n=8, sub=1))
    # escada de incêndio com degraus e grade
    for j in range(3):
        z = zs[j]-1.72; o.append(rbox('pat', (4.7, 1.75, .1), (ex, y+1.15, z), fe, .02, 1))
        for a in (.95, .5): o.append(tube('gd', [(ex-2.35, y+.3, z+a), (ex-2.35, y+2.0, z+a), (ex+2.35, y+2.0, z+a), (ex+2.35, y+.3, z+a)], .045, fe, 6, 0))
        for i in range(12): o.append(rbox('gb', (.045, .045, .95), (ex-2.3+i*.418, y+2.0, z+.48), fe, 0))
        for s in (1, -1): o.append(tube('mf', [(ex+s*2.1, y+1.9, z-.05), (ex+s*2.1, y+.1, z-1.1)], .06, fe, 6, 0))
        if j < 2:
            a, b = V(ex+1.9, y+1.0, z), V(ex-1.7, y+1.0, z-4.5)
            for e in (.35, -.35): o.append(tube('es', [a+V(0, e, 0), b+V(0, e, 0)], .07, fe, 6, 0)); o.append(tube('co', [a+V(0, e, .9), b+V(0, e, .9)], .04, fe, 6, 0))
            for i in range(1, 12): o.append(rbox('dg', (.34, .7, .06), a.lerp(b, i/12), fe, 0))
    # hera subindo por um canto
    hx = X1-1.3 if narrow else x0+2
    for g in range(4):
        P_ = [V(hx+rn.uniform(-.3, .3)+g*.45*(-1 if narrow else 1), y+.12, -h+1+i*(h-2-g*2.2)/7) for i in range(8)]; o.append(tube('cipo', P_, .05, ta, 5, 0))
        for i in range(34): p = P_[rn.randrange(7)].lerp(P_[rn.randrange(1, 8)], rn.random()); o.append(ball('hera', p+V(rn.uniform(-.65, .65), rn.uniform(.05, .3), rn.uniform(-.4, .4)), (rn.uniform(.2, .42), .14, rn.uniform(.18, .36)), fl[rn.randrange(2)], 7, 5))
    cxs = x0+.95 if narrow else X1-1.2; o.append(tube('calha', [(cxs, y+.5, 5.7), (cxs, y+.45, 4.2), (cxs, y+.42, -h+.5)], .16, fe, 8, 0)); o += [rbox('abr', (.5, .4, .14), (cxs, y+.35, z), fe, .02, 1) for z in (3, -1.2, -5.5, -10, -14)]
    # térreo: lojinhas com toldo
    o += [rbox('loja', (W+.3, .5, 4.2), (cx, y+.1, -h+2.1), P('loja0', '#2f5d58', .7), .05, 1), rbox('tst', (W+.6, .9, .4), (cx, y+.3, -h+4.35), cr, .08, 2)]
    for i in range(max(2, int(W/6.5))):
        x = x0+3.5+i*6.5; c = (P('td0', '#d9483b', .8), P('td1', '#e8a93a', .8), P('td2', '#3f8f7f', .8))[i % 3]; o += [rbox('vit', (5.2, .1, 2.6), (x, y+.4, -h+1.7), M_[2], .02, 1), rbox('vb', (5.4, .2, .5), (x, y+.42, -h+.3), ta, .03, 1)]
        for k in range(8): o.append(loft('td', [((x-2.45+k*.7, y+.4, -h+3.9), .35, .05, 5), ((x-2.45+k*.7, y+1.5, -h+3.45), .35, .05, 5), ((x-2.45+k*.7, y+2.1, -h+3.0), .35, .05, 5), ((x-2.45+k*.7, y+2.14, -h+2.75), .3, .04, 3)], c if k % 2 else cr, n=8, sub=0, up=(1, 0, 0)))
    # letreiro de lata com lâmpadas, meio torto
    R = Matrix.Translation((.2, y+.55, 8.15)) @ Matrix.Rotation(.045, 4, 'Y'); verm = P('lata0', '#c93a30', .45, coat=.3); L = [rbox('pl', (12.4, .4, 2.9), (0, -.1, 0), P('lata0b', '#7f221d', .5), .3, 4), rbox('pl', (12.0, .4, 2.5), (0, .05, 0), verm, .26, 4), rbox('pl', (11.2, .4, 1.75), (0, .14, 0), P('lata0c', '#fff0cf', .6), .2, 4)]
    for s in (1, -1):
        for i in range(19): L.append(ball('lamp', (-5.76+i*.64, .32, s*1.06), .115, P('lamp0', '#ffe28a', .4, emit=2.4) if (i*7+s) % 6 else P('lampq', '#6b5b45', .5), 8, 6))
    for l_ in letreiro('TCHAU LTDA', 1.5, verm, (0, .4, 0), P('lata0d', '#6d1c18', .6), .07): L.append(l_)
    L.append(rbox('durex', (1.5, .05, .34), (3.1, .48, -.35), P('durex', '#e9cf8a', .6), 0, 1, (0, .5, 0)))
    L = join(L, 'letr'); L.data.transform(R); o.append(L)
    for s in (-4.6, 4.9): o += [tube('pes', [(s, y-.2, 5.9), (s, y+.2, 9)], .13, fe, 6, 0), tube('pes', [(s, y-2.4, 6), (s, y+.1, 8.8)], .09, fe, 6, 0)]
    wx = X1-4.6; o.append(lathe('caixa', [(.001, 9.0), (2.25, 9.0), (2.4, 10.8), (2.25, 12.7), (.001, 12.7)], (wx, -4, 0), ta, 20)); o.append(lathe('tampa', [(.001, 12.6), (2.75, 12.6), (2.7, 12.8), (.3, 14.4), (.001, 14.6)], (wx, -4, 0), verm, 20))
    for i in range(20): a = i*pi/10; o.append(rbox('rip', (.09, .09, 3.6), (wx+math.cos(a)*2.36, -4+math.sin(a)*2.36, 10.85), P('tabua0b', '#5e3b24', .85), 0))
    for z in (9.5, 10.8, 12.2): o.append(lathe('cinta', [(2.3, z), (2.46, z), (2.46, z+.14), (2.3, z+.14), (2.3, z)], (wx, -4, 0), fe, 20))
    for a in range(4): t = a*Q+.78; o.append(tube('pe', [(wx+math.cos(t)*2.0, -4+math.sin(t)*2.0, 5.9), (wx+math.cos(t)*1.6, -4+math.sin(t)*1.6, 9)], .15, fe, 6, 0))
    vy = 9.5; o.append(tube('varal', [(x0+2, vy, 9.0), (x0+4.5, vy, 8.65), (x0+7.5, vy, 9.0)], .04, M.dark, 4))   # varal no terraço
    for s in (2, 7.5): o.append(tube('vp', [(x0+s, vy, 5.8), (x0+s, vy, 9.1)], .09, fe, 6, 0))
    for i, c in enumerate(('#f3ead6', '#6ea2cf', '#e58a7a', '#f2c14e')): o.append(loft('roupa', [((x0+2.8+i*1.25, vy, 8.75), .45, .04, 4), ((x0+2.8+i*1.25, vy+.08, 8.2), .47, .06, 4), ((x0+2.83+i*1.25, vy-.03, 7.5), .5, .05, 4)], P('roupa0%d' % i, c, .95), n=8, sub=0))
    for x in (-3.4,): o.append(tube('antena', [(x, 0, 5.9), (x, 0, 11)], .06, M.metal, 5, 0)); o += [rbox('anv', (2.4-k*.4, .05, .05), (x, 0, 10.8-k*.45), M.metal, 0) for k in range(4)]
    return join(o, 'sede0' if narrow else 'sede0_larga')

def hq1(narrow=True):
    """Tijolinho caprichado, com toldos e floreiras."""
    x0 = lado(narrow); W = X1-x0; cx = (x0+X1)/2; h = BASE[1]; b = P('tijolo', '#c2553f', .9); w = P('caixilho', '#f7f0e0', .7); g = P('toldo', '#2f8f6b', .7); o = [rbox('c', (W, D, h), (cx, 0, -h/2-.4), b, 0)]+casca(x0, b, w, 1.6)
    G = [P('j1', '#4d7fa8', .15, metal=.1), P('j1b', '#79aacb', .15, metal=.1), P('j1l', '#ffe0a0', .4, emit=.4)]; F = faces(x0, h-6, -h+5.6, 4.1, 4.8, 2.0, 2.9); o.append(windows([(c, u, a, t, V(*nn)*4, k, r, jw+.5, jh+.5) for c, u, a, t, nn, k, r, jw, jh in F], [w], 1)); o[-1].data.transform(Matrix.Translation((0, 0, 0)))
    o.append(windows([(c, u, a, t, V(*nn)*7, k, r, jw, jh) for c, u, a, t, nn, k, r, jw, jh in F], G, 6))
    n = round(W/4.1); r = int((h-6)/4.8)
    for j in range(r):
        z = -h+5.6+(j+.5)*(h-6)/r
        for i in range(n):
            x = cx+((i+.5)/n-.5)*(W-.8); o.append(rbox('cx', (.12, .12, 2.9), (x, D/2+.46, z), w, 0)); o.append(rbox('cx', (2, .12, .12), (x, D/2+.46, z+.3), w, 0)); o.append(rbox('fl', (2.5, .6, .45), (x, D/2+.6, z-1.75), P('floreira', '#7a4a2c', .8), .04, 1))
            for k in range(4): o.append(ball('f', (x-.9+k*.6, D/2+.65, z-1.4), .32, (P('flor1', '#ff6f91', .8), P('folha', '#4fa35a', .9), P('flor2', '#ffd23f', .8), P('folha', '#4fa35a', .9))[(k+i) % 4], 7, 5))
            if j == r-1: o.append(rbox('arco', (3.0, .5, .4), (x, D/2+.3, z+1.85), w, .08, 1))
    for i in range(int(W/5)+1):
        x = x0+i*W/int(W/5); o.append(rbox('pil', (.7, .5, h-5), (x, D/2+.1, -(h-5)/2), P('tijolo2', '#a8442f', .9), 0))
    o.append(rbox('base', (W+.4, D+.4, 5), (cx, 0, -h+2.5), P('pedra1', '#d9cbb0', .85), 0)); o.append(rbox('vit', (W-2, .2, 3), (cx, D/2+.3, -h+2.1), P('vitrine', '#ffd9a0', .3, emit=.5), 0))
    for i in range(int(W/5)):        # toldos listrados
        x = x0+2.6+i*5
        for k in range(6): o.append(rbox('td', (.7, 2.0, .14), (x-1.75+k*.7, D/2+1.2, -h+4.3), g if k % 2 else w, 0, 1, (-.38, 0, 0)))
        o.append(rbox('col', (.3, .3, 3.4), (x+2.4, D/2+.35, -h+1.9), w, 0))
    for i in range(int(W/1.4)): o.append(rbox('dent', (.55, .5, .5), (x0+.9+i*1.4, D/2+.3, 6.3), w, 0))
    o.append(rbox('placa', (15, .5, 3), (0, D/2+.3, 8.6), g, .15, 2)); o.append(rbox('placa2', (14.4, .55, 2.5), (0, D/2+.33, 8.6), P('placaesc', '#1f6b4f', .6), .1, 2)); o += letreiro('TCHAU S.A.', 2.0, P('creme1', '#fff3d6', .5, emit=.4), (0, D/2+.75, 8.6), None, .15)
    for x in (cx-6, cx+6): o.append(rbox('chamine', (1.6, 1.6, 4), (x, -5, 8.6), b, 0)); o.append(rbox('ch2', (2, 2, .4), (x, -5, 10.6), w, 0))
    return join(o, 'sede1' if narrow else 'sede1_larga')

def hq2():
    """Moderno retrô: faixas de janela, concreto branco e laranja, letreiro redondo."""
    x0 = lado(False); W = X1-x0; cx = (x0+X1)/2; h = BASE[2]; c = P('conc70', '#efe6d2', .8); la = P('laranja70', '#ee7b30', .6, coat=.3); te = P('petroleo', '#1f7a80', .5, coat=.3); o = [rbox('c', (W-1.2, D-1.2, h), (cx, 0, -h/2-.4), P('nucleo70', '#33505e', .5), 0)]+casca(x0, c, la, 1.4)
    r = 6; dz = (h-6)/r; G = [P('j2', '#2f6f8f', .1, metal=.2), P('j2b', '#58a3bd', .1, metal=.2), P('j2l', '#ffe0a0', .4, emit=.45)]; o.append(windows([(f[0], f[1], f[2], f[3], V(*f[4])*-7, f[5], f[6], f[7], f[8]) for f in faces(x0, h-6, -h+6, 2.6, dz, 2.45, dz*.55)], G, 8, .16))
    for i in range(r+1): o.append(rbox('faixa', (W+1.4, D+1.4, dz*.42), (cx, 0, min(-h+6+i*dz, -dz*.21-.3)), (c, la, c, te, c, la, c)[i], .5, 3))
    for i in range(9): x = x0+2+i*(W-4)/8; o.append(loft('col', [((x, D/2+1.4, -h), .7, .7), ((x, D/2+1.4, -h+3.4), .45, .45), ((x, D/2+.6, -h+5.6), 1.5, 1.0)], c, n=12))
    o.append(rbox('terreo', (W-3, D-3, 5.4), (cx, 0, -h+2.7), P('vitrine', '#ffd9a0', .3, emit=.5), 0)); o.append(rbox('marq', (18, 7, .6), (0, D/2+3, -h+5.0), te, .25, 3)); 
    for s in (-7, 7): o.append(tube('mq', [(s, D/2+5.6, -h), (s, D/2+5.6, -h+5)], .22, la, 8, 0))
    o.append(rbox('torre', (9, 9, h+16), (x0+3.2, -3, (16-h)/2), te, .6, 3))   # torre dos elevadores
    for i in range(3): o.append(rbox('tf', (9.3, 9.3, .8), (x0+3.2, -3, 9+i*2.2), (la, c, P('amar70', '#f6bd3b', .6))[i], .3, 2))
    for k, (rr, m) in enumerate(((6.4, te), (5.6, c), (4.9, la))): o.append(xf(cyl('disco', rr, 0, .5+k*.18, m, k=48, b=.1), (0, D/2-1.2, 12.2), -Q, 0, 0))
    o += letreiro('TCHAU', 2.9, c, (0, D/2-.2, 12.5), None, .35); o += letreiro('S.A.', 1.2, c, (0, D/2-.2, 10.0), None, .3)
    for s in (-3, 3): o.append(tube('sup', [(s, D/2-1.6, 6), (s, D/2-1.4, 9)], .3, M.dark, 6, 0))
    for i, x in enumerate((-18, -26, -34)): o.append(lathe('domo', [(2.6, 6.4), (2.6, 7.0), (2.0, 8.4), (1.0, 9.1), (.001, 9.2)], (x, 0, 0), (la, te, la)[i], 24))
    return join(o, 'sede2')

def hq3():
    """Vidro e aço, com jardim na cobertura e heliponto."""
    x0 = lado(False); W = X1-x0; cx = (x0+X1)/2; h = BASE[3]; w = P('branco3', '#f4f7fa', .35, coat=.5); st = P('aco3', '#aebccb', .25, metal=.6); G = [P('v3a', '#2a7fc4', .06, metal=.35), P('v3b', '#48a6e0', .06, metal=.35), P('v3l', '#d9f3ff', .2, emit=.5)]
    o = [rbox('c', (W-.6, D-.6, h), (cx, 0, -h/2-.4), P('v3n', '#1d4f86', .1, metal=.3), 0)]+casca(x0, w, w, 1.2); o.append(windows(faces(x0, h-7, -h+7, 2.05, 3.2, 1.96, 3.08), G, 5, .1))
    for i in range(27): x = x0+.3+i*(W-.6)/26; o.append(rbox('br', (.16, .9, h-6), (x, D/2+.25, -(h-6)/2), w, 0))
    for i in range(3): o.append(rbox('an', (W+1.6, D+1.8, .7), (cx, 0, -h+7+i*(h-7)/2.0-.8), w, .25, 2))
    for s in (1, -1):                # duas lâminas curvas que passam do teto
        x = cx+s*(W/2+.5); o.append(loft('lam', [((x, -12, -h), 7, .5), ((x, -11, -h/2), 8, .5), ((x, -8, 6), 7, .5), ((x, -4, 17), 4, .4), ((x, -1, 22), 1.2, .3)], w, n=16, up=(0, 1, 0)))
    o.append(rbox('lobby', (W-6, D+2, 6.4), (cx, 0, -h+3.2), P('lobby3', '#bfe6ff', .1, metal=.2, emit=.25), .4, 2)); o.append(loft('marq', [((-14, D/2+1, -h+5), 3, .25), ((0, D/2+4, -h+6.6), 5, .3), ((14, D/2+1, -h+5), 3, .25)], w, n=14, up=(0, 1, 0)))
    for x in range(-46, 8, 9):       # jardim
        o.append(rbox('cant', (6, 5, .8), (x, -6, 6.9), w, .15, 2)); 
        for k in range(3): o.append(tube('tr', [(x-1.8+k*1.8, -6+k % 2, 7), (x-1.8+k*1.8, -6+k % 2, 9)], .14, M.wood, 6, 0)); o.append(ball('copa', (x-1.8+k*1.8, -6+k % 2, 10), (1.3, 1.3, 1.5), P('copa%d' % (k % 2), ('#4fb36a', '#7ccf6a')[k % 2], .9), 10, 7))
    hx = -34; o.append(tube('hp', [(hx, 3, 6), (hx, 3, 10)], .9, st, 12, 0)); o.append(cyl('heli', 7, 10, 10.6, w, (hx, 3, 0), 40, .1)); o.append(cyl('heli2', 5.6, 10.6, 10.66, P('heliv', '#2a7fc4', .5), (hx, 3, 0), 40, .01)); [o.append(rbox('H', sz, (hx+dx, 3, 10.72), w, 0)) for sz, dx in (((.7, 4.4, .1), -1.4), ((.7, 4.4, .1), 1.4), ((2.8, .7, .1), 0))]
    o += letreiro('TCHAU', 6.6, w, (-7, D/2-.8, 11), G[0], .9); [o.append(rbox('ls', (.3, .3, 3), (x, D/2-1, 7.4), st, 0)) for x in (-16, -10, -4, 2)]
    return join(o, 'sede3')

def _torre(o, cx, tiers, m, fins, tr, G, z):
    for k, (w, d, h) in enumerate(tiers):
        o.append(rbox('t', (w, d, h), (cx, 0, z+h/2), m, 0)); o.append(windows([(f[0], f[1], f[2], f[3], f[4], f[5], f[6], f[7], f[8]) for f in faces(cx-w/2, h-2, z+1, 2.6, 3.6, 1.3, 2.7, d=d, x1=cx+w/2)], G, 3+k, .4))
        for i in range(int(w/2.6)+1): o.append(rbox('fi', (.45, .8, h+1.6), (cx-w/2+i*w/int(w/2.6), d/2+.2, z+h/2+.8), fins, 0)); o.append(rbox('fi', (.45, .8, h+1.6), (cx-w/2+i*w/int(w/2.6), -d/2-.2, z+h/2+.8), fins, 0))
        for i in range(int(d/2.6)+1):
            for s in (1, -1): o.append(rbox('fl', (.8, .45, h+1.6), (cx+s*(w/2+.2), -d/2+i*d/int(d/2.6), z+h/2+.8), fins, 0))
        o.append(rbox('co', (w+1.4, d+1.4, .8), (cx, 0, z+h), tr, .15, 2)); z += h
    return z
def _ouro(o, m):
    o.data.materials.clear(); o.data.materials.append(m)
    for p in o.data.polygons: p.material_index = 0
    return o
def hq4():
    """Arranha-céu art déco, preto e dourado, com um sapato de ouro no topo."""
    x0 = lado(False); W = X1-x0; cx = (x0+X1)/2; h = BASE[4]; k = P('preto4', '#1d2233', .25, coat=.6); au = P('ouro4', '#f5b93a', .28, metal=.65); cr = P('marf4', '#f3e2bd', .5); G = [P('j4', '#33456e', .1, metal=.3), P('j4b', '#ffcf73', .4, emit=.9), P('j4l', '#ffe9b0', .4, emit=1.3)]
    o = [rbox('c', (W, D, h), (cx, 0, -h/2-.4), k, 0)]+casca(x0, k, au, 2.0); o.append(windows(faces(x0, h-8, -h+8, 2.9, 3.7, 1.5, 2.8), G, 9, .3))
    for i in range(23): x = x0+i*W/22; o.append(rbox('p', (.55 if i % 2 else .95, .9 if i % 2 else 1.5, h-7), (x, D/2+.2, -(h-7)/2-.4), au if i % 2 else cr, 0))
    for i in range(9):
        for s in (x0-.2, X1+.2): o.append(rbox('p', (.9, .6, h-7), (s, -D/2+i*D/8, -(h-7)/2-.4), au, 0))
    for z in (-h+8, -h+20.5, -13): o.append(rbox('f', (W+1.6, D+1.6, .7), (cx, 0, z), au, .1, 1))
    o.append(rbox('base', (W+2.4, D+2.4, 7.6), (cx, 0, -h+3.8), cr, .1, 1)); o.append(rbox('vit', (W-4, .3, 4.6), (cx, D/2+1.3, -h+3), P('vit4', '#ffe0a0', .3, emit=.9), 0))
    for i in range(12): o.append(rbox('cb', (.9, .8, 6.4), (x0+2+i*(W-4)/11, D/2+1.5, -h+3.6), au, .08, 1))
    for r in range(5): o.append(xf(lathe('leque', [(4.6-r*.95, 0), (5.1-r*.95, 0), (5.1-r*.95, .3+r*.12), (4.6-r*.95, .3+r*.12), (4.6-r*.95, 0)], (0, 0, 0), au if r % 2 == 0 else k, 40), (0, D/2+1.3, -h+5.2), -Q))
    top = _torre(o, cx, ((W*.78, D*.84, 13), (W*.52, D*.72, 15), (W*.32, D*.58, 15), (W*.2, D*.42, 9)), k, au, cr, G, 7.2)
    for s in (1, -1):
        for t in (1, -1): x, y = cx+s*(W/2-2), t*(D/2-2.4); o.append(lathe('ob', [(1.6, 7), (1.5, 8), (1.0, 8.4), (.7, 15), (.001, 18)], (x, y, 0), au, 8)); o.append(ball('obl', (x, y, 18.4), .7, P('j4l', '#ffe9b0', .4, emit=1.3), 12, 8))
    o.append(rbox('ped', (9.5, 9.5, 2), (cx, 0, top+1), cr, .3, 2)); o.append(rbox('ped2', (8, 8, 1.2), (cx, 0, top+2.6), au, .2, 2)); sh = _ouro(q3.shoe(), P('sapouro', '#ffc93c', .18, metal=.75)); sh.data.transform(Matrix.Translation((cx, 0, top+4.7)) @ Matrix.Rotation(pi+.5, 4, 'Z') @ Matrix.Scale(14, 4)); o.append(sh)
    o += [rbox('pn', (38, .8, 6.6), (cx, D/2-.4, 11.2), k, .2, 2), rbox('pn2', (39.2, .6, 7.8), (cx, D/2-.7, 11.2), au, .2, 2)]+letreiro('TCHAU S.A.', 5.4, P('neon4', '#ffe08a', .4, emit=1.6), (cx, D/2+.3, 11.2), None, .5)
    return join(o, 'sede4')

def hq5():
    """Base lunar: cápsulas brancas, painéis solares e pernas de pouso."""
    x0 = -70.95; W = X1-x0; cx = (x0+X1)/2; h = 38; w = P('casco5', '#f1f4f8', .35, coat=.5); g = P('cinza5', '#8d99ab', .5, metal=.3); la = P('lar5', '#ff7a2f', .5, coat=.3); dk = P('esc5', '#2a3246', .4, metal=.3); lz = P('luz5', '#7fe3ff', .3, emit=1.8); jl = P('jan5', '#ffdf9a', .3, emit=1.2)
    o = casca(x0, w, w, 1.0); o.append(rbox('nuc', (W-6, D-5, h), (cx, 0, -h/2-.4), dk, .5, 2))
    n = 8; r = W/n/2
    for i in range(n):               # silos em pé formando a fachada
        x = x0+r+i*2*r; o.append(loft('silo', [((x, 5, -h-1), 6, r*.5), ((x, 5, -h+1), 9, r*.98), ((x, 5, -1.6), 9, r*.98), ((x, 5, -.7), 8.4, r*.9)], w, n=20, up=(0, 1, 0)))
        for z in (-9, -20, -31): o.append(loft('cinta', [((x, 5, z-.4), 9.1, r), ((x, 5, z-.35), 9.25, r*1.03), ((x, 5, z+.35), 9.25, r*1.03), ((x, 5, z+.4), 9.1, r)], la if (i+int(z)) % 3 == 0 else g, n=20, up=(0, 1, 0)))
        for z in (-5, -14.5, -25.5): 
            o.append(xf(lathe('esc', [(1.5, -.2), (2.05, -.2), (2.05, .35), (1.5, .35), (1.5, -.2)], (0, 0, 0), g, 26), (x, 14.0, z), -Q)); o.append(xf(cyl('vid', 1.55, -.1, .2, jl if (i*3+int(z)) % 5 < 3 else P('vid5', '#2c5f8f', .1, metal=.3), k=26, b=.03), (x, 14.0, z), -Q))
        o.append(tube('cano', [(x+r, 13, -h+2), (x+r, 13, -2)], .35, g, 8, 0)); o.append(rbox('led', (.25, .25, 26), (x+r, 13.5, -19), lz, 0))
    for i in range(5):               # pernas com sapatas
        x = x0+6+i*(W-12)/4
        for s in (1, -1): o.append(tube('perna', [(x, s*9, -h+7), (x, s*19, -h-1), (x, s*21, -44)], .8, g, 10, 0)); o.append(tube('perna2', [(x, s*9, -h), (x, s*19.5, -h-2.5)], .45, la, 8, 0)); o.append(lathe('sap', [(.001, -45), (3.2, -45), (3.2, -44.4), (1.2, -43.6), (.001, -43.5)], (x, s*21, 0), dk, 20))
    for i in range(6): x = x0+8+i*(W-16)/5; o.append(lathe('bocal', [(1.6, -h), (2.0, -h-1.5), (3.0, -h-5), (2.8, -h-5), (1.6, -h-1.2)], (x, 0, 0), dk, 20))
    for x, rr in ((x0+10, 6), (cx+4, 8), (X1-16, 5)): o.append(lathe('cup', [(rr, 6.2), (rr, 7), (rr*.92, 6.8+rr*.36), (rr*.7, 6.8+rr*.7), (rr*.38, 6.8+rr*.92), (.001, 6.8+rr)], (x, 0, 0), P('cupula5', '#8fd4f5', .1, metal=.3, emit=.15), 28)); [o.append(tube('ner', [(x+math.cos(a)*rr*1.01, math.sin(a)*rr*1.01, 7), (x+math.cos(a)*rr*.72, math.sin(a)*rr*.72, 6.9+rr*.7), (x, 0, 6.9+rr)], .16, w, 5)) for a in [q*pi/4 for q in range(8)]]
    for x, s in ((x0-1, -1), (X1+1, 1)):   # asas solares
        o.append(tube('mastro', [(x-s*2, 0, 3), (x+s*30, 0, 9)], .5, g, 8, 0))
        for i in range(3): o.append(xf(rbox('sol', (8, 13, .3), (0, 0, 0), P('solar', '#1f4fa8', .2, metal=.4), .05, 1), (x+s*(8+i*9), 0, 4.8+i*1.8), .6, -s*.2)); [o.append(xf(rbox('sl', (8.1, .14, .36), (0, -5+k*2.5, 0), w, 0), (x+s*(8+i*9), 0, 4.8+i*1.8), .6, -s*.2)) for k in range(5)]
    dx = -30; o.append(tube('dm', [(dx, -4, 6), (dx, -4, 14)], .5, g, 8, 0)); o.append(xf(lathe('ant', [(.001, 0), (2, .3), (4.2, 1.5), (5.4, 3), (5.2, 3.1), (4, 1.8), (.001, .4)], (0, 0, 0), w, 32), (dx, -4, 14), -.8, .3)); o.append(tube('ap', [(dx, -4, 14), (dx+.9, -1.2, 17)], .14, la, 6, 0))
    o.append(rbox('pn', (30, .6, 4.6), (-4, D/2-.6, 9.6), dk, .3, 2)); o += letreiro('TCHAU LUA', 3.9, P('neon5', '#ffffff', .4, emit=1.6), (-4, D/2, 9.6), None, .3)
    return join(o, 'sede5')

def _cristal(p, r, h, m, tilt=(0, 0), k=6):
    c = lathe('cri', [(.001, 0), (r*.7, 0), (r, h*.35), (r*.75, h*.75), (.001, h)], (0, 0, 0), m, k)
    for f in c.data.polygons: f.use_smooth = False
    return xf(c, p, *tilt)
def hq6():
    """Matriz da galáxia: fortaleza flutuante de obsidiana, cristal e neon."""
    x0 = -70.95; W = X1-x0; cx = (x0+X1)/2; ob = P('obsid', '#1b1238', .2, coat=.7); vi = P('viol6', '#4a2a8f', .3, coat=.5); au = P('ouro6', '#ffc65a', .25, metal=.65); mg = P('mag6', '#ff4fd8', .3, emit=2.); cy = P('cia6', '#5ff2ff', .3, emit=2.); c1 = P('cri6a', '#b06bff', .1, emit=.7); c2 = P('cri6b', '#5fd0ff', .1, emit=.7)
    o = casca(x0, ob, au, 1.4); G = [P('j6', '#3a2470', .1, metal=.3), P('j6b', '#ff9de8', .4, emit=1.2), P('j6l', '#ffe3a8', .4, emit=1.4)]
    z = -.6; w, d = W, D
    for i, (nw, nd, h) in enumerate(((W, D, 11), (W*.86, D*.86, 10), (W*.68, D*.7, 10), (W*.46, D*.54, 9), (W*.24, D*.36, 9))):   # pirâmide de cabeça para baixo
        o.append(rbox('b', (nw, nd, h), (cx, 0, z-h/2), ob if i % 2 == 0 else vi, .4, 2)); o.append(windows(faces(cx-nw/2, h-2, z-h+1, 3.2, 4, 1.4, 2.8, d=nd, x1=cx+nw/2), G, 4+i, .3)); o.append(rbox('neon', (nw+.5, nd+.5, .4), (cx, 0, z-h+.3), (mg, cy)[i % 2], 0)); o.append(rbox('orl', (nw+1.2, nd+1.2, .7), (cx, 0, z-.2), au, .1, 1)); z -= h
    o.append(xf(_cristal((0, 0, 0), 7, 30, c1), (cx, 0, z+1), pi)); rn = random.Random(2)
    for i in range(9): a = i*pi*2/9; o.append(_cristal((cx+math.cos(a)*W*.16, math.sin(a)*6, z+6), 2.4, rn.uniform(9, 17), (c2, c1)[i % 2], (pi+math.sin(a)*.45, math.cos(a)*.45)))
    for i in range(12): x = x0+2+i*(W-4)/11; o.append(rbox('col', (1.0, 1.4, 10.6), (x, D/2+.3, -5.9), au, .1, 1))
    for i, (x, y, r, h, a) in enumerate(((cx, -2, 8, 44, 0), (cx-13, 1, 5.5, 30, -.14), (cx+13, 1, 5.5, 31, .14), (cx-25, -2, 4.4, 21, -.24), (cx+25, -2, 4.4, 22, .24), (cx-34, 2, 3.2, 14, -.34), (cx+34, 2, 3.2, 13, .34), (cx-6, 7, 3, 17, -.1), (cx+7, 7, 3, 15, .12))): o.append(_cristal((x, y, 6.4), r, h, (c1, c2, c2, c1, c1, c2, c2, mg, cy)[i], (0, a)))
    for rr, zz, t, m in ((56, -8, .16, au), (62, -8, .16, cy), (66, -8, .16, au)):
        g = loft('anel', [((0, 0, z_), q_, q_) for q_, z_ in ((rr-1.2, -.5), (rr+1.2, -.5), (rr+1.2, .5), (rr-1.2, .5), (rr-1.2, -.5))], m, n=72, sub=0, caps=False); o.append(xf(g, (cx, 0, zz), .1, t))
    o.append(rbox('pn', (40, .8, 5), (cx+8, D/2+1.4, 8.8), ob, .3, 2)); o.append(rbox('pn2', (41, .6, 5.8), (cx+8, D/2+1.1, 8.8), au, .3, 2)); o += letreiro('TCHAU UNIVERSO', 3.3, mg, (cx+8, D/2+2, 8.8), None, .3)
    return join(o, 'sede6')

def motores():
    """Propulsores que aparecem embaixo do prédio na decolagem."""
    dk = P('esc5', '#2a3246', .4, metal=.3); r = M.red; o = []
    for i in range(6): 
        x = -46+i*10.4; o.append(rbox('viga', (7, 24, 1.6), (x, 0, -45.6), dk, .3, 2)); o.append(lathe('tq', [(.001, -46), (2.6, -46), (2.9, -47), (2.9, -50), (2.2, -51), (.001, -51)], (x, 5, 0), M.white, 24)); o.append(lathe('fx', [(2.88, -48.8), (2.98, -48.8), (2.98, -47.6), (2.88, -47.6)], (x, 5, 0), r, 24)); o.append(lathe('boc', [(1.5, -51), (2.1, -52), (3.6, -56), (3.3, -56), (1.4, -51.4)], (x, 5, 0), dk, 24))
    o.append(rbox('viga2', (60, 3, 1.8), (-20, 8, -45.4), M.yellow, .3, 2)); return join(o, 'motores')

# ---- salas: (piso das 3 alas, parede, lambri, rodapé, teto, enfeite)
SALAS = [
    ((('#6f7a62', '#5f6a55'), ('#84705a', '#75624e'), ('#6d7a78', '#5e6b6a')), '#b3a878', '#6e6a48', '#4a4632', '#b9b395'),
    ((('#5b78a8', '#536e9c'), ('#b59a7c', '#a98f72'), ('#8fa7a4', '#839b98')), '#ece5d3', '#b98f5e', '#8a6238', '#f2eee2'),
    ((('#e08a3f', '#8a4a2a'), ('#2f8a8c', '#1f6668'), ('#d9b23f', '#a8812a')), '#f6ead0', '#1f7a80', '#7a4222', '#fbf4e2'),
    ((('#b67a45', '#9d6536'), ('#8a5a3a', '#774a2d'), ('#c99a62', '#b78850')), '#24406e', '#f1f4f8', '#cfd8e4', '#f7f9fc'),
    ((('#f4ecda', '#23232e'), ('#f4ecda', '#7a1f2b'), ('#f4ecda', '#1f4a3c')), '#7a1c2a', '#2a1a1e', '#f0b437', '#f8ecd0'),
    ((('#c9d2de', '#b4bfce'), ('#dfe5ec', '#ff9a5c'), ('#b9d3e2', '#a5c2d4')), '#eef2f7', '#5f6d84', '#ff7a2f', '#dfe6ee'),
    ((('#241a4a', '#2f2160'), ('#1a2a58', '#22356e'), ('#3a1a52', '#4a2268')), '#2a1c5a', '#1a1238', '#ffc65a', '#1e1542')]
def sala(n, kind):
    cor, cw, cp, cb, ct = SALAS[n]; sides = ((1,), (), (-1,))[kind]; a = cor[kind]; o = room(sides, a[0], a[1], cw, cp, cb); rn = random.Random(n*7+kind); H = 4.7
    for i, m in enumerate(o.data.materials):   # teto e pilares no tom do estilo
        if m.name.startswith('teto_'): o.data.materials[i] = P('tetos%d' % n, ct, .9)
        if m.name.startswith('grade_'): o.data.materials[i] = P('grades%d' % n, ('#8a8568', '#cfcab8', '#e8d8b0', '#dfe6ee', '#f0b437', '#aab6c6', '#7a4fe0')[n], .6)
        if m.name.startswith('pilar_'): o.data.materials[i] = P('pils%d' % n, ('#9a9168', '#e3d5ba', '#ee7b30', '#ffffff', '#f3e2bd', '#ffffff', '#3a2878')[n], .5)
    e = []; S = [s*9.88 for s in sides]
    back = lambda x, z, w, h, m, t=None: e.append(rbox('b', (w, t or .02+rn.random()*.04, h), (x, -13.97, z), m, 0))
    lat = lambda y, z, w, h, m, t=None: [e.append(rbox('l', (t or .02+rn.random()*.04, w, h), (math.copysign(9.97, s), y, z), m, 0)) for s in S]
    if n == 0:
        mo = P('mofo', '#5f6e3f', 1.); mb = P('mofo2', '#7d7a45', 1.); bu = P('buraco', '#1f1d18', 1.)
        for i in range(16): back(rn.choice((-1, 1))*rn.uniform(2.2, 9), rn.uniform(3, 4.5), rn.uniform(.4, 1.6), rn.uniform(.3, 1.5), rn.choice((mo, mb))); lat(rn.uniform(-13, 13), rn.uniform(2.6, 4.5), rn.uniform(.5, 2), rn.uniform(.4, 1.6), rn.choice((mo, mb)))
        for i in range(9):
            x, y = -10+1.25*(rn.randrange(15)+.5), -14+1.273*(rn.randrange(21)+.5); e.append(rbox('f', (1.2, 1.22, .02), (x, y, H-.012), bu if i % 2 else P('mancha', '#8a7a4a', 1.), 0))
            if i % 2: e.append(tube('fio', [(x, y, H), (x+.1, y, H-.4), (x-.05, y+.1, H-.8-rn.random()*.5)], .015, M.black, 4)); e.append(rbox('tl', (1.15, 1.1, .04), (x+.4, y, H-.55), P('tetos0', ct, .9), 0, 1, (0, .8, 0)))
        for z, r in ((4.25, .09), (4.0, .06)): e.append(tube('cano', [(-10, -13.8, z), (10, -13.8, z)], r, P('ferrugem', '#7a4226', .8), 8, 0))
        for i in range(12): e.append(rbox('jornal', (.42, .3, .008), (rn.uniform(-7, 7), rn.uniform(-12, 12), .006), P('jornal', '#cfc8ae', 1.), 0, 1, (0, 0, rn.random()*3)))
        for x, y in ((-6.5, 4.5), (6.8, -9.5)): e.append(lathe('balde', [(.001, .01), (.17, .01), (.22, .34), (.2, .34), (.16, .05)], (x, y, 0), P('balde', '#4f86b8', .5), 16)); e.append(cyl('agua', .19, .24, .27, P('agua', '#8fb8c0', .1), (x, y, 0), 16, .005)); e.append(cyl('poca', .5, .003, .01, P('poca', '#56645a', .1), (x+.2, y+.1, 0), 18, .002))
    elif n == 1:
        for x in (-6.6, 6.6): back(x, 3.2, 2.6, 1.5, P('cortica', '#c08a52', .95), .06); [e.append(rbox('p', (.3, .02, .38), (x-1+rn.random()*2, -13.92, 2.75+rn.random()*.9), P('nota%d' % (i % 3), ('#fff3b0', '#ffc2d1', '#bfe3ff')[i % 3], .9), 0, 1, (0, rn.uniform(-.2, .2), 0))) for i in range(7)]
        back(0, 4.45, 20, .1, P('caix1', '#8a6238', .6), .08)
    elif n == 2:
        cs = [P('fx%d' % i, c, .7) for i, c in enumerate(('#7a4222', '#ee7b30', '#f6bd3b', '#1f7a80'))]
        for i, m in enumerate(cs): z = 1.75+i*.3; [back(s*6, z, 7.6, .28, m) for s in (1, -1)]; lat(0, z, 27.8, .28, m)
        for x in (-6.4, 6.4):
            for r, m in ((.95, cs[1]), (.68, cs[2]), (.4, cs[3])): e.append(xf(cyl('c', r, 0, .05+(1-r)*.06, m, k=30, b=.01), (x, -13.95, 3.45), -Q))
        for s in S: [e.append(xf(cyl('c', .34, 0, .06, cs[1+i % 3], k=24, b=.01), (math.copysign(9.96, s), -12+i*4.7, 3.6), 0, -math.copysign(Q, s))) for i in range(6)]
    elif n == 3:
        w = P('moldura3', '#f1f4f8', .5); la = P('latao', '#d9b56a', .3, metal=.6)
        for i in range(14): e.append(rbox('jun', (.02, 28, .004), (-10+i*1.43+.7, 0, .003), P('junta', '#7a4c28', .8), 0))
        for i in range(5): y = -11+i*5.5; e.append(rbox('viga', (20, .5, .3), (0, y, H-.16), w, .04, 1))
        for x in (-6.6, 6.6): e.append(rbox('viga', (.5, 28, .28), (x, 0, H-.15), w, .04, 1))
        for x in (-6.4, 6.4): back(x, 2.9, 2.5, 1.7, la, .08); back(x, 2.9, 2.3, 1.5, P('tela3', '#e9eef5', .8), .1); [e.append(rbox('q', (rn.uniform(.3, .9), .03, rn.uniform(.3, .9)), (x-.7+rn.random()*1.4, -13.9, 2.5+rn.random()*.8), P('art%d' % (i % 4), ('#e8553f', '#2a7fc4', '#f2b92e', '#1d2233')[i % 4], .8), 0)) for i in range(5)]
        for s in S: [lat(-11.7+i*4.7, 2.8, .12, 3.2, la) for i in range(6)]
    elif n == 4:
        au = P('ouro4', '#f5b93a', .28, metal=.65); lz = P('luz4', '#ffe9b0', .4, emit=1.4)
        for x in (-8.6, -6.9, -5.2, -3.5, 3.5, 5.2, 6.9, 8.6): back(x, 2.7, .12, 3.3, au, .08)
        for i in range(12): lat(-12.8+i*2.33, 2.7, .12, 3.3, au, .08)
        for i in range(7): e.append(rbox('v', (20, .35, .22), (0, -12+i*4, H-.12), au, .04, 1))
        for x in (-8, -4, 4, 8): e.append(rbox('v', (.3, 28, .2), (x, 0, H-.11), au, .04, 1))
        for sx in (-6, 6):
            for k in range(7): a = -1.2+k*.4; e.append(rbox('raio', (.1, .05, 1.0), (sx+math.sin(a)*.75, -13.93, 2.7+math.cos(a)*.75), au, 0, 1, (0, a, 0)))
            e.append(ball('sol', (sx, -13.93, 2.7), (.32, .08, .32), lz, 18, 10))
        for sx in (3.18, -3.18): e.append(rbox('cap', (.8, .8, .3), (sx, 13.98, 3.55), au, .06, 2)); e.append(rbox('ba', (.8, .8, .35), (sx, 13.98, .17), au, .06, 2))
    elif n == 5:
        lz = P('luz5', '#7fe3ff', .3, emit=1.8); g = P('cinza5', '#8d99ab', .5, metal=.3); la = P('lar5', '#ff7a2f', .5, coat=.3)
        for x in (-8.4, -4.4, 4.4, 8.4): e.append(xf(lathe('esc', [(.62, 0), (.85, 0), (.85, .16), (.62, .16), (.62, 0)], (0, 0, 0), g, 26), (x, -13.98, 2.9), -Q)); e.append(xf(cyl('vid', .63, 0, .06, P('estr', '#0d1530', .1), k=26, b=.01), (x, -13.98, 2.9), -Q)); [e.append(ball('st', (x+rn.uniform(-.4, .4), -13.9, 2.9+rn.uniform(-.4, .4)), .025, M.white, 6, 4)) for _ in range(5)]
        for i in range(8): y = -12.2+i*3.5; e.append(rbox('cost', (20, .3, .34), (0, y, H-.17), g, .05, 1)); e.append(rbox('fita', (19, .1, .05), (0, y, H-.36), lz, 0))
        for i in range(8): lat(-12.2+i*3.5, 2.9, .3, 3.6, g, .16); lat(-12.2+i*3.5, 2.9, .08, 3.2, lz, .2)
        back(0, 1.12, 20, .1, lz, .1); lat(0, 1.12, 28, .1, lz, .1)
        for i in range(10): e.append(rbox('zeb', (1.0, .5, .006), (-9+i*2, 13.2, .004), la if i % 2 else M.white, 0))
    else:
        mg = P('mag6', '#ff4fd8', .3, emit=2.); cy = P('cia6', '#5ff2ff', .3, emit=2.); c1 = P('cri6a', '#b06bff', .1, emit=.7); c2 = P('cri6b', '#5fd0ff', .1, emit=.7); au = P('ouro6', '#ffc65a', .25, metal=.65)
        for i in range(1, 10): e.append(rbox('gx', (.05, 28, .006), (-10+i*2, 0, .004), mg, 0))
        for i in range(1, 14): e.append(rbox('gy', (20, .05, .006), (0, -14+i*2, .004), cy if kind == 1 else mg, 0))
        for i in range(46): x = rn.choice((-1, 1))*rn.uniform(2, 9.7); e.append(ball('st', (x, -13.95, rn.uniform(1.3, 4.5)), rn.uniform(.02, .06), rn.choice((M.white, cy, au)), 6, 4)); [e.append(ball('st', (math.copysign(9.94, s), rn.uniform(-13, 13), rn.uniform(1.3, 4.5)), rn.uniform(.02, .06), rn.choice((M.white, cy, au)), 6, 4)) for s in S]
        for i in range(70): e.append(ball('st', (rn.uniform(-9.7, 9.7), rn.uniform(-13.5, 13.5), H-.02), rn.uniform(.02, .06), rn.choice((M.white, cy, c1)), 5, 3))
        for sx in (-9.3, 9.3):
            if sx*(sides[0] if sides else 0) < 0 or not sides: continue
            for k in range(4): e.append(_cristal((sx+rn.uniform(-.3, .3), 11.8+rn.uniform(-.6, .6), 0), .22+.06*k, 1.0+k*.45, (c1, c2)[k % 2], (rn.uniform(-.25, .25), rn.uniform(-.25, .25))))
        for z in (1.12, 4.5): back(0, z, 20, .07, cy, .1); lat(0, z, 28, .07, cy, .1)
    return join([o]+e, 'sala%d_%d' % (n, kind))

def fachada(n):
    """Ala ainda fechada, no estilo do prédio."""
    c, tr, g = ((P('tijvelho', '#8f5a44', .95), P('concvelho', '#8d8672', .95), '#2c333b'), (P('tijolo', '#c2553f', .9), P('caixilho', '#f7f0e0', .7), '#4d7fa8'), (P('conc70', '#efe6d2', .8), P('laranja70', '#ee7b30', .6, coat=.3), '#2f6f8f'), (P('branco3', '#f4f7fa', .35, coat=.5), P('aco3', '#aebccb', .25, metal=.6), '#2a7fc4'), (P('preto4', '#1d2233', .25, coat=.6), P('ouro4', '#f5b93a', .28, metal=.65), '#33456e'))[n]
    o = [rbox('p', (20.2, .3, 5.1), (0, 0, 2.4), c, 0), windows([((0, .15, .3), (1, 0, 0), 20, 4.2, (0, 1, 0), 7, 1, 2.1, 2.9)], [P('fv%d' % n, g, .15, metal=.1), P('fv%d' % n, g, .15, metal=.1), P('fvl', '#ffe0a0', .4, emit=.4)], 3)]
    for i in range(8): o.append(rbox('n', (.5, .5, 5.1), (-10.1+i*20.2/7, .1, 2.4), tr, 0))
    return join(o, 'fachada%d' % n)
def montanha():
    rn = random.Random(4); n = 30; vs = []; fs = []
    for r in range(7):
        for i in range(n): a = i*2*pi/n; q = r/6; vs.append((math.cos(a)*(1-q)*(1+rn.uniform(-.13, .13)), math.sin(a)*(1-q)*(1+rn.uniform(-.13, .13)), (q**1.35)*.62*(1+rn.uniform(-.12, .12))))
    for r in range(6): fs += [(r*n+i, r*n+(i+1) % n, (r+1)*n+(i+1) % n, (r+1)*n+i) for i in range(n)]
    o = obj('montanha', vs, fs, P('mato1', '#5f9a5a', .95), smooth=False)
    for m in (P('mato2', '#7fb069', .95), P('rocha', '#8d8aa0', .95), P('neve', '#f4f7ff', .8)): o.data.materials.append(m)
    for p in o.data.polygons: z = p.center.z; p.material_index = 3 if z > .43 else (2 if z > .27 else (1 if rn.random() < .4 else 0))
    return o

ALL5 = dict(montanha=montanha, sede0=hq0, sede0_larga=lambda: hq0(False), sede1=hq1, sede1_larga=lambda: hq1(False), sede2=hq2, sede3=hq3, sede4=hq4, sede5=hq5, sede6=hq6, motores=motores)
for _n in range(5): ALL5['fachada%d' % _n] = (lambda n=_n: fachada(n))
for _n in range(7):
    for _k in range(3): ALL5['sala%d_%d' % (_n, _k)] = (lambda n=_n, k=_k: sala(n, k))

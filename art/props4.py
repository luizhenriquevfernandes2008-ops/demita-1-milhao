"""Pernas do chefe, bugigangas dos totens pequenos e cenário da Lua."""
from props3 import *
P = lambda n, c, r=.5, **k: mat(n, c, r, **k)
def cyl(n, r, z0, z1, m, pos=(0, 0, 0), k=24, b=.012): return lathe(n, [(.001, z0), (r-b, z0), (r, z0+b), (r, z1-b), (r-b, z1), (.001, z1)], pos, m, k)
def along(o, y0=0): return o   # legibilidade

# ---- pernas: origem no quadril, chute para -Y (mesmo encaixe de props.leg)
def _calca(m, r=1.): return loft('perna', [((0, .1, .02), .1*r, .1*r), ((0, 0, .02), .125*r, .13*r), ((0, -.3, .02), .105*r, .115*r), ((0, -.48, .015), .09*r, .1*r), ((0, -.72, .0), .08*r, .09*r), ((0, -.74, 0), .05, .05)], m, n=18, up=(1, 0, 0))
def _pe(m, s=1., y=-.985, comp=1.):
    return loft('pe', [((0, y, -.13*s), .045*s, .045*s, 2.6), ((0, y, -.11*s), .075*s, .075*s, 2.6), ((0, y, 0), .083*s, .085*s, 2.6), ((0, y, .1*s), .086*s, .075*s, 2.6), ((0, y-.01*s, .2*s*comp), .092*s, .062*s, 2.6), ((0, y-.012*s, .26*s*comp), .075*s, .045*s, 2.5), ((0, y-.014*s, .285*s*comp), .03*s, .02*s)], m, n=18, up=(1, 0, 0))
def leg_boot():
    c = P('calca', '#262b45', .85); b = P('bota', '#8a5a2b', .55); st = P('aco', '#c9d2de', .18, metal=1.); k = M.black
    o = [_calca(c), loft('cano', [((0, -.6, 0), .1, .11), ((0, -.61, 0), .118, .128), ((0, -.66, 0), .12, .13), ((0, -.68, 0), .11, .12), ((0, -.86, 0), .105, .113), ((0, -.95, 0), .1, .11), ((0, -.97, 0), .06, .06)], b, n=18, up=(1, 0, 0)), _pe(b, 1.12)]
    o.append(loft('bico', [((0, -1.0, .13), .098, .082, 2.6), ((0, -1.0, .14), .106, .088, 2.6), ((0, -1.0, .24), .104, .074, 2.6), ((0, -1.0, .3), .08, .05, 2.5), ((0, -1.0, .325), .03, .02)], st, n=18, up=(1, 0, 0)))
    o.append(rbox('sola', (.2, .05, .44), (0, -1.09, .09), k, .02, 3))
    for i in range(6): o.append(rbox('trava', (.21, .035, .04), (0, -1.12, -.09+i*.075), k, .008, 2))
    for i in range(5): o.append(tube('cad', [(-.05, -.7-i*.05, .1), (0, -.705-i*.05, .128), (.05, -.7-i*.05, .1)], .009, M.yellow, 6))
    for s in (1, -1): o.append(xf(cyl('reb', .02, 0, .02, st, k=12, b=.004), (s*.1, -1.0, .1), 0, s*Q))
    return join(o, 'perna_bota')
def leg_robot():
    st = P('aco', '#c9d2de', .18, metal=1.); dk = P('robesc', '#2b3348', .4, metal=.4); r = P('robver', '#e23b34', .3, coat=.5); gl = P('robluz', '#4fe3ff', .3, emit=4)
    o = [_calca(P('calca', '#262b45', .85), .9), loft('coxa', [((0, -.12, .02), .1, .11), ((0, -.13, .02), .135, .145, 3), ((0, -.4, .02), .12, .13, 3), ((0, -.42, .02), .08, .09)], r, n=18, up=(1, 0, 0))]
    o.append(xf(cyl('joelho', .095, -.11, .11, dk, k=28), (0, -.49, .02), 0, Q)); o.append(xf(cyl('joelho2', .055, -.125, .125, gl, k=24), (0, -.49, .02), 0, Q))
    for s in (1, -1):
        o.append(tube('pistao', [(s*.075, -.54, -.03), (s*.075, -.92, -.03)], .022, st, 10)); o.append(tube('pistao2', [(s*.075, -.5, -.03), (s*.075, -.72, -.03)], .034, dk, 10))
    o.append(loft('canela', [((0, -.55, .02), .05, .06), ((0, -.57, .02), .085, .095, 3), ((0, -.84, .01), .07, .08, 3), ((0, -.86, 0), .04, .05)], st, n=18, up=(1, 0, 0)))
    o.append(rbox('faixa', (.03, .22, .02), (0, -.7, .11), gl, .008)); o.append(xf(cyl('torno', .06, -.09, .09, dk), (0, -.92, 0), 0, Q)); o.append(_pe(st, 1.18, -1.0)); o.append(rbox('sola', (.2, .04, .46), (0, -1.1, .09), dk, .015, 3))
    for x in (-.055, 0, .055): o.append(rbox('dedo', (.045, .07, .1), (x, -1.03, .34), r, .015, 3))
    o.append(rbox('luzpe', (.12, .02, .06), (0, -.915, .14), gl, .008)); return join(o, 'perna_robo')
def leg_giant():
    """Pezão descalço, com unha encravada."""
    sk = P('pele', '#f2a98c', .5); sk2 = P('pele2', '#e58270', .5); u = P('unha', '#ffe6d2', .3); j = P('jeans', '#3d62a8', .85)
    o = [loft('perna', [((0, .1, .02), .15, .15), ((0, 0, .02), .2, .21), ((0, -.35, .02), .2, .21), ((0, -.42, .02), .215, .225), ((0, -.45, .02), .215, .225), ((0, -.44, .02), .14, .15)], j, n=20, up=(1, 0, 0)),
         loft('canela', [((0, -.38, .02), .14, .15), ((0, -.6, .0), .15, .17), ((0, -.8, -.01), .125, .14), ((0, -.92, -.02), .13, .15), ((0, -.94, -.02), .06, .07)], sk, n=20, up=(1, 0, 0))]
    o.append(loft('pe', [((0, -1.0, -.24), .06, .06), ((0, -1.0, -.21), .13, .13, 2.4), ((0, -.99, -.05), .155, .16, 2.4), ((0, -1.01, .15), .18, .14, 2.4), ((0, -1.03, .32), .215, .11, 2.4), ((0, -1.04, .42), .2, .085, 2.4), ((0, -1.045, .45), .1, .04)], sk, n=22, up=(1, 0, 0)))
    for i, (x, r_, z) in enumerate(((.135, .088, .49), (.035, .062, .52), (-.045, .056, .505), (-.115, .05, .475), (-.175, .045, .43))):
        o.append(ball('dedao', (x, -1.04, z), (r_, r_*.95, r_*1.3), sk, 16, 12)); o.append(ball('unha', (x, -1.04+r_*.62, z+r_*.62), (r_*.62, r_*.4, r_*.55), u, 12, 8))
    for i in range(7): a = i*.9; o.append(tube('pelo', [(math.cos(a)*.14, -.6-i*.035, math.sin(a)*.16), (math.cos(a)*.19, -.64-i*.035, math.sin(a)*.2)], .004, M.black, 5, 0))
    o.append(ball('calo', (.2, -1.02, .3), (.035, .04, .05), sk2, 12, 8)); return join(o, 'perna_gigante')
def leg_nuke():
    ye = P('nucam', '#ffc42e', .35, coat=.6); k = P('nucp', '#23262f', .4); gr = P('nucg', '#7dff5a', .3, emit=5); st = P('aco', '#c9d2de', .18, metal=1.)
    o = [_calca(P('traje', '#4b5468', .6), 1.05), loft('corpo', [((0, -.3, .02), .1, .1), ((0, -.33, .02), .17, .17), ((0, -.78, .02), .17, .17), ((0, -.84, .02), .13, .13), ((0, -.86, .02), .08, .08)], ye, n=26, up=(1, 0, 0))]
    for y in (-.4, -.72): o.append(xf(lathe('aro', [(.165, -.03), (.185, -.028), (.185, .028), (.165, .03)], (0, 0, 0), k, 30), (0, y, .02), Q))
    for i in range(3):   # trevo de radiação
        a = i*2*math.pi/3+math.pi/2; vs = [V(0, 0, 0)]
        for q in range(8): b = a-.5+q/7; vs.append(V(math.cos(b)*.1, math.sin(b)*.1, 0))
        t = obj('trevo', vs+[v+V(0, 0, .012) for v in vs], [tuple(range(9)), tuple(range(17, 8, -1))]+[(n_, (n_+1) % 9, (n_+1) % 9+9, n_+9) for n_ in range(9)], k, False); fix_normals(t); xf(t, (0, -.56, .185)); o.append(t)
    o.append(xf(cyl('nuc', .025, 0, .02, k, k=14, b=.004), (0, -.56, .185)))
    for s in (1, -1):
        o.append(tube('tanque', [(s*.2, -.4, -.05), (s*.2, -.7, -.05)], .05, gr, 14)); o.append(tube('mang', [(s*.2, -.7, -.05), (s*.24, -.85, -.02), (s*.12, -.95, 0)], .02, k, 8))
        o.append(loft('turbo', [((s*.12, -.9, -.2), .05, .05), ((s*.12, -.9, -.27), .07, .07), ((s*.12, -.9, -.28), .05, .05)], st, n=16))
    o.append(_pe(k, 1.45, -1.02)); o.append(rbox('sola', (.27, .05, .54), (0, -1.16, .1), ye, .02, 3)); o.append(loft('ogiva', [((0, -1.03, .28), .12, .1), ((0, -1.03, .36), .11, .09), ((0, -1.03, .46), .06, .05), ((0, -1.03, .5), .01, .01)], P('nucv', '#e23b34', .3, coat=.6), n=20, up=(1, 0, 0)))
    o.append(rbox('luz', (.28, .02, .03), (0, -1.0, .1), gr, .006)); return join(o, 'perna_nuclear')

# ---- bugigangas (cabem num cubo de ~0,5 m, base em z=0)
def mug():
    w = P('louca', '#f7f3ea', .25, coat=.6); o = [lathe('c', [(.001, 0), (.15, 0), (.17, .02), (.18, .36), (.165, .37), (.155, .33), (.001, .31)], (0, 0, 0), w, 32), lathe('cf', [(.001, .325), (.158, .325), (.158, .33), (.001, .332)], (0, 0, 0), P('cafe', '#4a2613', .2), 28)]
    o.append(tube('asa', [(.165, 0, .3), (.27, 0, .3), (.29, 0, .19), (.25, 0, .09), (.165, 0, .08)], .025, w, 12)); t = txt('ÓDIO', .14, .01, M.red, .003); o.append(xf(t, (0, -.182, .18), Q))
    for i in range(3): o.append(ball('v', (-.05+i*.05, .02*i, .45+.05*i), (.035, .035, .05), P('vapor', '#e9eef7', .9), 10, 8))
    return join(o, 'cafe')
def stapler():
    r = M.red; o = [rbox('b', (.13, .5, .04), (0, 0, .03), M.dark, .015, 3), xf(rbox('t', (.12, .5, .09), (0, 0, 0), r, .035, 4), (0, .0, .19), -.2), xf(rbox('g', (.09, .46, .05), (0, 0, 0), M.metal, .01), (0, .0, .11), -.12), xf(cyl('e', .04, -.075, .075, M.metal, k=16), (0, .2, .1), 0, Q)]; return join(o, 'grampeador')
def clip_():
    pts = [(-.06, 0, .1), (-.06, 0, .36), (0, 0, .43), (.06, 0, .36), (.06, 0, .08), (0, 0, .0), (-.11, 0, .06), (-.11, 0, .4), (0, 0, .53), (.11, 0, .4), (.11, 0, .14)]; o = [tube('c', pts, .017, P('clipe', '#4f8fd8', .15, metal=.8), 10, 2)]
    for s in (1, -1): o.append(ball('o', (s*.045, -.03, .4), (.045, .03, .055), M.paper, 14, 10)); o.append(ball('p', (s*.04, -.058, .4), .018, M.black, 10, 8))
    return join(o, 'clipe')
def roll():
    w = P('rolo', '#fbfaf5', .95); o = [xf(lathe('r', [(.06, -.14), (.19, -.14), (.2, -.13), (.2, .13), (.19, .14), (.06, .14), (.055, 0)], (0, 0, 0), w, 36), (0, 0, .24), 0, Q), xf(lathe('t', [(.05, -.142), (.062, -.142), (.062, .142), (.05, .142)], (0, 0, 0), P('papelao', '#b98a5a', .9), 24), (0, 0, .24), 0, Q)]
    o.append(rbox('f', (.27, .012, .24), (0, -.2, .13), w, .004)); o.append(rbox('p', (.16, .02, .09), (0, -.21, .12), M.yellow, .01)); t = txt('R$ 5', .07, .008, M.red, .001); o.append(xf(t, (0, -.224, .12), Q)); return join(o, 'rolo')
def envelope():
    o = [rbox('e', (.52, .03, .34), (0, 0, .22), M.paper, .01, 2)]; li = P('env', '#c8bfae', .8)
    o.append(tube('l', [(-.25, -.018, .37), (0, -.022, .2), (.25, -.018, .37)], .008, li, 6, 0)); o.append(xf(cyl('s', .05, 0, .02, M.red, k=20, b=.004), (0, -.018, .2), Q))
    for i in range(3): o.append(rbox('c', (.5, .02, .32), (.03*(i+1), .035*(i+1), .24+.02*(i+1)), P('env2', '#e9dfca', .85), .008))
    return join(o, 'envelope')
def oilcan():
    y = P('lata', '#3c8f63', .3, coat=.5); o = [cyl('l', .16, 0, .26, y), lathe('c', [(.16, .25), (.13, .3), (.04, .38), (.03, .4), (.001, .4)], (0, 0, 0), M.metal, 24), tube('b', [(0, 0, .39), (.05, 0, .46), (.24, 0, .56)], .015, M.metal, 10), tube('a', [(-.15, 0, .23), (-.27, 0, .2), (-.27, 0, .08), (-.15, 0, .05)], .02, M.dark, 10), ball('g', (.27, 0, .51), (.025, .025, .04), P('oleo', '#c9861d', .1), 10, 8)]
    o.append(rbox('r', (.2, .01, .1), (0, -.158, .13), M.yellow, .004)); return join(o, 'graxa')
def battery():
    o = []
    for x, z in ((-.13, 0), (.13, 0)): o += [cyl('p', .115, 0, .3, P('pil', '#23262f', .3, coat=.6), (x, 0, 0)), cyl('q', .116, .3, .42, P('pilc', '#e89a3a', .2, metal=.8), (x, 0, 0)), cyl('t', .04, .42, .455, M.metal, (x, 0, 0), 16, .006)]; o.append(xf(txt('+', .16, .01, M.yellow, .001), (x, -.118, .18), Q))
    return join(o, 'pilha')
def postit():
    o = []
    for i, c in enumerate(('#ffe14d', '#ff8fbd', '#7ddcff', '#a7e86b')): o.append(xf(rbox('p', (.4, .4, .035), (0, 0, 0), P('post%d' % i, c, .9), .004), (0, .02*i, .02+.036*i), 0, 0, .12*i-.2))
    f = xf(rbox('f', (.36, .008, .36), (0, 0, 0), P('post0', '#ffe14d', .9), .002), (0, -.02, .35), .15); o.append(f); t = txt('SORRIA', .085, .004, M.black, .001); o.append(xf(t, (0, -.05, .36), Q+.15)); return join(o, 'postit')
def tubes():
    o = [rbox('b', (.5, .16, .04), (0, 0, .02), M.wood2, .01), rbox('m', (.5, .16, .03), (0, 0, .24), M.wood2, .01)]
    for s in (1, -1): o.append(rbox('s', (.03, .16, .26), (s*.235, 0, .13), M.wood2, .008))
    for i, c in enumerate(('#ff5fa2', '#5affa0', '#5ab8ff')): x = -.14+i*.14; o.append(lathe('t', [(.001, .05), (.03, .06), (.042, .09), (.042, .3+.03*i), (.001, .3+.03*i)], (x, 0, 0), P('liq%d' % i, c, .2, emit=1.5), 18)); o.append(lathe('v', [(.044, .3), (.048, .3), (.048, .46), (.055, .47), (.044, .47)], (x, 0, 0), P('vidrot', '#dff3ff', .1), 18))
    return join(o, 'tubos')
def magnet():
    r = M.red; w = M.metal; pts = [(-.17, 0, .2), (-.17, 0, .3), (-.12, 0, .42), (0, 0, .48), (.12, 0, .42), (.17, 0, .3), (.17, 0, .2)]; o = [loft('i', [(p, .062, .062, 4) for p in pts], r, n=16, sub=2)]
    for s in (1, -1): o.append(rbox('p', (.13, .13, .12), (s*.17, 0, .13), w, .012, 3)); o.append(tube('raio', [(s*.17, 0, .05), (s*.13, 0, .02), (s*.19, 0, 0), (s*.16, 0, -.04)], .008, M.yellow, 6, 0))
    return join(o, 'ima')
def cheese():
    y = P('queijo', '#ffc94d', .6); d = P('queijo2', '#d99a26', .7); vs = [(-.28, -.2, 0), (.28, -.2, 0), (0, .3, 0), (-.28, -.2, .28), (.28, -.2, .28), (0, .3, .28)]
    q = fix_normals(obj('q', vs, [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], y, False)); b = q.modifiers.new('b', 'BEVEL'); b.width = .02; b.segments = 3; apply_mods(q); o = [q]
    for x, z, r in ((-.15, .1, .05), (.05, .18, .06), (.18, .08, .04), (-.03, .06, .03), (-.2, .21, .03)): o.append(ball('f', (x, -.195, z), (r, .012, r), d, 14, 8))
    for x, y_, r in ((-.1, -.08, .05), (.08, .02, .04), (0, .15, .035)): o.append(ball('f', (x, y_, .278), (r, r, .01), d, 14, 8))
    return join(o, 'queijo')
def helmet():
    w = P('traje_b', '#f3f4f7', .4, coat=.4); o = [ball('c', (0, .02, .26), (.23, .23, .24), w, 28, 18), ball('v', (0, -.06, .26), (.19, .18, .16), P('viseira', '#e9a52b', .08, metal=.9, coat=1.), 26, 16), lathe('g', [(.17, 0), (.2, 0), (.2, .06), (.17, .07)], (0, .02, 0), M.metal, 30)]
    for s in (1, -1): o.append(xf(cyl('o', .06, 0, .05, M.red, k=20), (s*.21, .02, .26), 0, s*Q))
    return join(o, 'capacete')
def flag():
    o = [cyl('b', .1, 0, .03, M.dark, k=20), tube('m', [(0, 0, 0), (0, 0, .95)], .015, M.metal, 8, 0)]; r = P('bandeira', '#d8432f', .8)
    for i in range(6): o.append(rbox('f', (.09, .015, .32), (.055+i*.08, .025*math.sin(i*1.2), .75), r, .005))
    t = txt('TCHAU', .12, .01, M.paper, .001); o.append(xf(t, (.26, -.05, .75), Q)); return join(o, 'bandeira')
def rock(seed=3, big=1.):
    rnd = random.Random(seed); b = ball('p', (0, 0, .2), (.3, .26, .22), P('pedra', '#a9adba', .95), 14, 9)
    for v in b.data.vertices: v.co *= 1+rnd.uniform(-.13, .13)
    for p in b.data.polygons: p.use_smooth = False
    b.data.transform(Matrix.Scale(big, 4)); b.name = 'pedra_lua'; return b
def rover():
    w = P('traje_b', '#f3f4f7', .4, coat=.4); k = M.black; o = [rbox('ch', (1.1, 2.4, .2), (0, 0, .75), M.metal, .05, 3), rbox('nariz', (1.0, .7, .3), (0, -.95, .95), w, .1, 4), rbox('b1', (.45, .5, .12), (.28, .1, .95), M.red, .05, 3), rbox('b2', (.45, .12, .6), (.28, .35, 1.2), M.red, .05, 3), rbox('b3', (.45, .5, .12), (-.28, .1, .95), M.red, .05, 3), rbox('b4', (.45, .12, .6), (-.28, .35, 1.2), M.red, .05, 3), rbox('cx', (1.0, .6, .45), (0, .85, 1.05), M.yellow, .05, 3)]
    for x in (-.72, .72):
        for y in (-.85, .85): o.append(xf(lathe('rd', [(.2, -.16), (.4, -.17), (.44, -.12), (.44, .12), (.4, .17), (.2, .16)], (0, 0, 0), k, 24), (x, y, .44), 0, Q)); o.append(xf(cyl('cb', .2, -.14, .14, M.metal, k=18), (x, y, .44), 0, Q))
    o.append(tube('at', [(-.4, 1.0, 1.2), (-.4, 1.0, 2.1)], .02, M.metal, 6, 0)); o.append(xf(lathe('pr', [(.001, 0), (.2, .04), (.36, .16), (.34, .16), (.001, .03)], (0, 0, 0), w, 26), (-.4, 1.0, 2.1), .9)); return join(o, 'jipe_lua')
def dome():
    w = P('traje_b', '#f3f4f7', .4, coat=.4); G = P('domov', '#5d86b0', .12, metal=.2); lit = P('domol', '#ffd98a', .4, emit=2); o = [lathe('b', [(.001, 0), (6.2, 0), (6.2, 1.4), (5.9, 1.6), (.001, 1.6)], (0, 0, 0), w, 48), ball('v', (0, 0, 1.5), (5.7, 5.7, 4.8), G, 40, 20)]
    for i in range(8): a = i*math.pi/8; o.append(tube('n', [(math.cos(a)*5.75*math.cos(e), math.sin(a)*5.75*math.cos(e), 1.5+4.85*math.sin(e)) for e in [j*math.pi/12 for j in range(13)]], .12, w, 6, 0))
    for i in range(12): a = i*math.pi/6; o.append(xf(rbox('j', (.9, .1, .6), (0, 0, 0), lit, .04), (math.cos(a)*6.2, math.sin(a)*6.2, .75), 0, 0, a+Q))
    o.append(rbox('p', (2.0, 2.4, 2.0), (0, -6.6, 1.0), w, .2, 3)); o.append(rbox('pp', (1.2, .1, 1.5), (0, -7.82, .85), M.dark, .05)); return join(o, 'domo')
def crater():
    c = P('cratera', '#8f93a3', .98); c2 = P('cratera2', '#6d7184', .98); return join([lathe('b', [(.001, -.1), (3.0, -.08), (4.1, .5), (4.6, .75), (5.2, .5), (6.6, 0), (6.7, -.3)], (0, 0, 0), c, 40), lathe('f', [(.001, .02), (3.3, .06)], (0, 0, 0), c2, 40)], 'cratera')
# ---- máquinas novas
def pedestal():
    n = P('pedn', '#2b57c9', .35, coat=.5); o = [rbox('b', (.8, .6, .1), (0, 0, .05), M.dark, .03, 3), loft('c', [((0, 0, .1), .33, .24, 5), ((0, 0, .5), .27, .2, 5), ((0, 0, .92), .32, .24, 5), ((0, 0, .96), .3, .22, 5)], n, n=24, sub=1), lathe('t', [(.001, .95), (.3, .95), (.31, .97), (.3, 1.0), (.001, 1.0)], (0, 0, 0), M.gold, 36)]
    o.append(xf(rbox('pl', (.56, .04, .5), (0, 0, 0), M.dark, .02, 3), (0, -.27, .58), -.08)); return join(o, 'pedestal')
def laser():
    w = P('traje_b', '#f3f4f7', .4, coat=.4); gl = P('laserl', '#ff3b5c', .3, emit=5); o = [cyl('b', .7, 0, .3, M.dark), cyl('b2', .5, .3, .5, w), loft('h', [((0, 0, .5), .2, .2), ((0, 0, 1.6), .15, .15)], M.metal, n=16)]
    o.append(ball('cab', (0, 0, 1.95), (.5, .5, .45), w, 28, 18)); o.append(ball('olho', (0, -.38, 1.95), (.2, .16, .2), gl, 22, 14)); o.append(xf(lathe('aro', [(.2, 0), (.27, 0), (.27, .12), (.2, .12)], (0, 0, 0), M.dark, 28), (0, -.38, 1.95), Q))
    for s in (1, -1): o.append(tube('ant', [(s*.25, .1, 2.3), (s*.4, .15, 2.7)], .025, M.metal, 8, 0)); o.append(ball('ba', (s*.4, .15, 2.72), .06, gl, 12, 8))
    return join(o, 'laser')
def antigrav():
    gl = P('antil', '#b36bff', .3, emit=4); o = [lathe('b', [(.001, 0), (1.9, 0), (2.0, .06), (1.9, .14), (.001, .14)], (0, 0, 0), M.dark, 56)]
    for r in (.5, 1.0, 1.55): o.append(lathe('a', [(r-.07, .13), (r-.07, .17), (r+.07, .17), (r+.07, .13)], (0, 0, 0), gl, 48))
    for i in range(6): a = i*math.pi/3; o.append(xf(rbox('p', (.3, .5, .3), (0, 0, 0), P('traje_b', '#f3f4f7', .4, coat=.4), .06, 3), (math.cos(a)*1.85, math.sin(a)*1.85, .2), 0, 0, a+Q))
    return join(o, 'antigravidade')
def tiny():
    """Pessoa de longe, para as pilhas (deitada em X, ~1,8 m, branca: a cor vem da instância)."""
    w = P('gente', '#ffffff', .9); o = [loft('t', [((-.2, 0, 0), .2, .15), ((.42, 0, 0), .27, .16)], w, n=5, sub=0), loft('l', [((-.2, .1, 0), .1, .1), ((-.9, .22, .05), .08, .08)], w, n=3, sub=0), loft('l', [((-.2, -.1, 0), .1, .1), ((-.88, -.25, -.05), .08, .08)], w, n=3, sub=0), loft('a', [((.35, .2, 0), .08, .08), ((.6, .65, .1), .06, .06)], w, n=3, sub=0), loft('a', [((.35, -.2, 0), .08, .08), ((.1, -.65, .1), .06, .06)], w, n=3, sub=0), ball('c', (.68, 0, 0), .24, w, 6, 4)]
    return join(o, 'gentinha')

def drone():
    """Drone de carga com quatro hélices e garra (no lugar do antigo disco voador)."""
    dk = P('dresc', '#2b3348', .4, metal=.3); ye = P('dram', '#ffc42e', .35, coat=.6); gl = P('drluz', '#4fe3ff', .3, emit=3)
    o = [rbox('casco', (1.9, 2.3, .62), (0, 0, .2), ye, .22, 5), rbox('topo', (1.3, 1.6, .3), (0, .05, .58), dk, .12, 4), rbox('faixa', (1.93, .3, .2), (0, 0, .2), M.black, .05, 3), rbox('visor', (.9, .1, .26), (0, -1.15, .26), M.black, .05, 4)]
    for s in (1, -1): o.append(ball('olho', (s*.22, -1.2, .27), (.09, .05, .09), gl, 16, 10))
    for sx in (1, -1):
        for sy in (1, -1):
            c = (sx*2.0, sy*1.8, .55); o.append(tube('braco', [(sx*.8, sy*.8, .25), (sx*1.5, sy*1.4, .42), c], .11, dk, 12)); o.append(cyl('motor', .2, .35, .85, dk, (c[0], c[1], 0)))
            o.append(lathe('guarda', [(.98, .72), (1.07, .72), (1.07, .9), (.98, .9), (.98, .72)], (c[0], c[1], 0), M.red, 40))
            for q in range(3): a = q*2*math.pi/3+sx*.4; o.append(xf(rbox('pa', (.9, .15, .025), (0, 0, 0), M.paper, .01, 2), (c[0]+math.cos(a)*.47, c[1]+math.sin(a)*.47, .88), 0, 0, a))
    o.append(cyl('bocal', .42, -.42, -.08, dk)); o.append(lathe('emissor', [(.001, -.46), (.34, -.45), (.36, -.4), (.001, -.4)], (0, 0, 0), gl, 30))
    for i in range(4): a = i*Q+Q/2; o.append(tube('garra', [(math.cos(a)*.35, math.sin(a)*.35, -.2), (math.cos(a)*.72, math.sin(a)*.72, -.5), (math.cos(a)*.5, math.sin(a)*.5, -.85)], .06, M.metal, 10))
    return join(o, 'drone')

ALL4 = dict(drone=drone, perna_bota=leg_boot, perna_robo=leg_robot, perna_gigante=leg_giant, perna_nuclear=leg_nuke, cafe=mug, grampeador=stapler, clipe=clip_, rolo=roll, envelope=envelope, graxa=oilcan, pilha=battery, postit=postit, tubos=tubes, ima=magnet,
    queijo=cheese, capacete=helmet, bandeira=flag, pedra_lua=rock, jipe_lua=rover, domo=dome, cratera=crater, pedestal=pedestal, laser=laser, antigravidade=antigrav, gentinha=tiny)
def _planet():
    o = [ball('p', (0, 0, 0), .5, P('plan', '#e8935a', .7), 32, 20), lathe('a', [(.62, -.01), (.9, -.01), (.9, .01), (.62, .01)], (0, 0, 0), P('anel', '#ffdf9e', .6), 56)]
    for z, r in ((.2, .465), (-.12, .492), (-.3, .405)): o.append(lathe('f', [(r, z-.04), (r+.012, z), (r-.004, z+.05)], (0, 0, 0), P('plan2', '#c9683a', .7), 40))
    j = join(o, 'planeta'); j.data.transform(Matrix.Rotation(.45, 4, 'X') @ Matrix.Rotation(.3, 4, 'Y')); return j
def _hole():
    o = [ball('p', (0, 0, 0), .36, P('bn', '#08060f', .3), 30, 18)]
    for i, c in enumerate(('#fff0b8', '#ffb347', '#ff6b4a', '#a03bff')): r = .45+i*.12; o.append(lathe('a', [(r, -.012), (r+.09, -.012), (r+.09, .012), (r, .012)], (0, 0, 0), P('bna%d' % i, c, .5, emit=2.5-.5*i), 48))
    j = join(o, 'bn'); j.data.transform(Matrix.Rotation(.5, 4, 'X')); return j
import props as _p, props3 as _q
_b = dict(_p.ALL)
NEW_ICONS = dict(ufo=drone, perna0=lambda: _q.shoe(), perna1=leg_boot, perna2=leg_robot, perna3=leg_giant, perna4=leg_nuke, clone=lambda: build_icon_pair(), rent=dome, laser=laser, antigrav=antigrav, moedas=lambda: _q.trophy(), planet=_planet, hole=_hole, franquia=rover,
    cafe=mug, grampo=stapler, clipe=clip_, banheiro=roll, cadeira=lambda: _b['cadeira'](), ponto=lambda: _b['relogio'](), agua=lambda: _b['bebedouro'](), email=envelope, xerox=lambda: _b['copiadora'](), arquivo=lambda: _b['arquivo'](), planta=lambda: _b['planta'](), sofa=lambda: _q.sofa(), graxa=oilcan, bolo=lambda: _q.cake(), ramal=lambda: _q.phone(), luz=lambda: _b['luminaria'](),
    pilha=battery, postit=postit, tubos=tubes, ima=magnet, vaga=lambda: _q.car('#e0453a'), nuvem=lambda: _q.cloud(), mesa=lambda: _b['mesa'](), foguetinho=lambda: rocket(), bandeira=flag, queijo=cheese, pedra=rock, capacete=helmet, jipe=rover, domo=dome)
def build_icon_pair():
    a = helmet(); b = helmet(); b.data.transform(Matrix.Translation((.38, .25, .08))); return join([a, b], 'par')

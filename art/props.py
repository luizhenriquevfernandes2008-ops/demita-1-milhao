"""Móveis, máquinas e cenário. Origem no chão, frente para -Y, medidas em metros."""
from lib import *
M = lambda: None
def mats():
    M.wood = mat('madeira', '#c98f5a', .5); M.wood2 = mat('madeira2', '#8a5a36', .5); M.metal = mat('metal', '#c3c9d4', .3, .9); M.dark = mat('grafite', '#262a38', .5)
    M.black = mat('preto', '#14151c', .35); M.white = mat('plastico', '#f1eee6', .4); M.red = mat('vermelho', '#e0353f', .35, coat=.4); M.yellow = mat('amarelo', '#ffc02e', .45)
    M.screen = mat('tela', '#7fd3ff', .3, emit=1.1); M.blue = mat('azul', '#3f6fc4', .7); M.leaf = mat('folha', '#3f9b57', .5); M.leaf2 = mat('folha2', '#62bd6a', .5)
    M.terra = mat('vaso', '#d9714a', .75); M.soil = mat('terra', '#4a3226', .95); M.paper = mat('papel', '#fffdf4', .9); M.fabric = mat('estofado', '#33507f', .9); M.gold = mat('ouro', '#e8b13a', .22, 1.)
    M.glass = mat('vidro', '#bfe8f7', .05, alpha=.3); M.green = mat('verde', '#38c172', .4, emit=.6); M.teal = mat('petroleo', '#2f6f73', .85)

def desk(clutter=0):
    o = []; W, D, T = 1.7, .8, .75
    o.append(rbox('tampo', (W, D, .055), (0, 0, T), M.wood, .022, 4))
    for s in (1, -1):
        o.append(rbox('pe', (.05, D-.12, T-.05), (s*(W/2-.09), 0, (T-.03)/2), M.white, .018))
    o.append(rbox('saia', (W-.2, .03, .38), (0, -D/2+.09, .53), M.white, .012))   # painel do lado do visitante
    gx = .56   # gaveteiro
    o.append(rbox('gav', (.4, .58, .56), (gx, .02, .42), M.white, .02))
    for i in range(3):
        o.append(rbox('gv', (.36, .02, .155), (gx, .315, .235+i*.18), M.dark if i == 9 else M.white, .01)); o.append(rbox('px', (.14, .025, .022), (gx, .334, .27+i*.18), M.metal, .009))
    z = T+.028   # o trabalhador senta em +Y
    mx = -.08
    o.append(lathe('base', [(0.001, 0), (.13, 0), (.135, .008), (.12, .016), (.03, .022), (.001, .022)], (mx, -.13, z), M.dark)); o.append(rbox('haste', (.05, .03, .26), (mx, -.17, z+.13), M.dark, .012))
    o.append(rbox('mon', (.66, .045, .4), (mx, -.14, z+.36), M.black, .02, 4)); o.append(rbox('tela', (.61, .006, .345), (mx, -.1155, z+.365), M.screen, .002, 1))
    o.append(rbox('jan', (.3, .004, .2), (mx-.1, -.111, z+.38), M.paper, .002, 1)); o.append(rbox('jan2', (.3, .004, .026), (mx-.1, -.109, z+.467), M.red, .002, 1))
    for i in range(4): o.append(rbox('ln', (.24-.05*(i % 3), .003, .012), (mx-.115, -.108, z+.43-i*.032), M.dark, 0))
    for i, h in enumerate((.05, .09, .07, .13)): o.append(rbox('gr', (.028, .004, h), (mx+.11+i*.04, -.111, z+.29+h/2), M.yellow, 0))
    o.append(rbox('mond', (.22, .03, .14), (mx, -.172, z+.36), M.dark, .02))
    o.append(rbox('tec', (.44, .15, .02), (mx, .16, z+.012), M.white, .008, 2))
    for r_ in range(4):
        for c in range(12 if r_ < 3 else 1):
            w = .028 if r_ < 3 else .18
            o.append(rbox('tcl', (w, .026, .012), (mx-.19+c*.0345 if r_ < 3 else mx, .115+(2-r_)*-.0+[0, .033, .066, .099][3-r_ if r_ < 3 else 0]*-1+.099, z+.026), [M.dark, M.dark, M.dark, M.dark][r_], .004, 1))
    o.append(ball('mouse', (mx+.3, .17, z+.012), (.03, .05, .022), M.white, 14, 8))
    # caneca
    c = (-.62, .1, z)
    o.append(lathe('caneca', [(.001, .004), (.04, .002), (.045, .01), (.046, .1), (.043, .104), (.039, .098), (.038, .03), (.001, .028)], c, M.red, 24)); o.append(lathe('cafe', [(.001, .085), (.039, .085)], c, M.soil, 20))
    o.append(tube('alca', [(c[0]-.043, c[1], z+.08), (c[0]-.075, c[1], z+.078), (c[0]-.08, c[1], z+.05), (c[0]-.066, c[1], z+.028), (c[0]-.043, c[1], z+.025)], .009, M.red))
    rnd = random.Random(clutter)
    for i in range(9): o.append(rbox('pap', (.21, .29, .007), (.55+rnd.uniform(-.012, .012), -.03+rnd.uniform(-.012, .012), z+.005+i*.0075), M.paper if i % 4 else mat('pasta', '#f2c879', .8), .002, 1, (0, 0, rnd.uniform(-.12, .12))))
    o.append(lathe('porta', [(.001, 0), (.036, 0), (.038, .09), (.034, .09), (.033, .01), (.001, .01)], (.32, -.2, z), M.dark))
    for i, k in enumerate((M.red, M.yellow, M.blue)): o.append(tube('lapis', [(.32+.01*(i-1), -.2, z+.02), (.32+.03*(i-1), -.2+.01*i, z+.15), (.32+.032*(i-1), -.2+.011*i, z+.165)], .0055, k, 6, 0))
    for i, k in enumerate(('#ffe066', '#ff9ecb')): o.append(rbox('post', (.06, .003, .06), (mx-.27+i*.53, -.113, z+.2-.0), mat('post', k, .9), .001, 1, (0, .1-.2*i, 0)))
    # porta-retrato
    o.append(rbox('ret', (.14, .015, .17), (-.6, -.2, z+.085), M.wood2, .008, 2, (.22, 0, .3))); o.append(rbox('ret2', (.105, .004, .13), (-.602, -.192, z+.087), mat('foto', '#8fd0a6', .5), .002, 1, (.22, 0, .3)))
    return join(o, 'mesa')

def chair():
    o = []
    for i in range(5):
        a = math.pi/2+i*2*math.pi/5; d = V(math.cos(a), math.sin(a), 0)
        o.append(loft('pe', [(d*.02+V(0, 0, .115), .03, .022, 3), (d*.16+V(0, 0, .105), .025, .02, 3), (d*.29+V(0, 0, .082), .018, .014, 3)], M.dark, n=8, up=d.cross(V(0, 0, 1))))
        t = V(-d.y, d.x, 0)
        for s in (1, -1): p = d*.29+V(0, 0, .034)+t*s*.014; o.append(loft('rodinha', [(p-t*.01, .026, .026), (p-t*.008, .034, .034), (p+t*.008, .034, .034), (p+t*.01, .026, .026)], M.black, n=12, sub=0))
    o.append(lathe('pistao', [(.04, .1), (.04, .2), (.026, .21), (.026, .4), (.09, .41), (.09, .43), (.001, .43)], (0, 0, 0), M.metal))
    o.append(loft('assento', [((0, 0, .425), .2, .2, 3.4), ((0, 0, .435), .25, .245, 3.4), ((0, 0, .475), .262, .255, 3.2), ((0, 0, .505), .245, .238, 3), ((0, 0, .512), .16, .155, 2.6)], M.fabric, n=20, up=(1, 0, 0)))
    P = [((0, .235, .60), .13, .025), ((0, .24, .62), .19, .036), ((0, .262, .74), .225, .044), ((0, .265, .88), .225, .044), ((0, .28, 1.0), .2, .038), ((0, .285, 1.03), .13, .024)]
    o.append(loft('encosto', [(p, a, b, 3) for p, a, b in P], M.fabric, n=20, up=(1, 0, 0)))
    o.append(tube('haste', [(0, .05, .415), (0, .25, .405), (0, .3, .46), (0, .305, .62), (0, .31, .8)], .022, M.dark, 8))
    for s in (1, -1):
        o.append(tube('braco', [(s*.2, .06, .42), (s*.29, .06, .42), (s*.305, .06, .5), (s*.305, .06, .64)], .015, M.dark, 8)); o.append(rbox('apoio', (.06, .26, .03), (s*.305, .03, .655), M.black, .013, 3))
    return join(o, 'cadeira')

def plant():
    o = [lathe('vaso', [(.001, 0), (.15, 0), (.16, .012), (.2, .3), (.215, .305), (.22, .37), (.2, .372), (.19, .33), (.001, .33)], (0, 0, 0), M.terra, 28), lathe('terra', [(.001, .335), (.192, .335)], (0, 0, 0), M.soil, 20)]
    rnd = random.Random(3)
    for i in range(15):
        a = i*2.39996; k = i/14; ln = .62+.35*(1-k)+rnd.uniform(-.05, .05); out = .16+.5*k; d = V(math.cos(a), math.sin(a), 0); sd = V(-d.y, d.x, 0)
        rows = []
        for j in range(8):
            t = j/7; p = V(0, 0, .33)+d*(.03+out*t**1.5)+V(0, 0, ln*(1.35*t-.62*t**2.6*(.3+k)))
            wd = .004+.078*math.sin(math.pi*min(1, max(0, (t-.18)/.82))**.8)*(1 if t > .18 else 0); rows.append((p, max(wd, .006), .006 if t < .97 else .003))
        o.append(loft('folha', [(p, w, th, 2) for p, w, th in rows], M.leaf if i % 3 else M.leaf2, n=8, up=sd))
    return join(o, 'planta')

def cooler():
    o = [rbox('corpo', (.36, .36, .98), (0, 0, .5), M.white, .04, 4), rbox('nicho', (.27, .03, .26), (0, -.172, .76), M.dark, .015), rbox('grade', (.24, .1, .02), (0, -.2, .635), M.dark, .008)]
    for s, k in ((1, M.red), (-1, M.blue)): o += [rbox('tor', (.035, .06, .05), (s*.06, -.2, .83), k, .012), rbox('bico', (.018, .02, .03), (s*.06, -.215, .8), M.white, .006)]
    o.append(lathe('gola', [(.12, .985), (.13, 1.), (.12, 1.03), (.06, 1.035)], (0, 0, 0), M.white))
    o.append(lathe('garrafa', [(.05, 1.0), (.055, 1.06), (.12, 1.12), (.145, 1.15), (.148, 1.2), (.14, 1.22), (.148, 1.24), (.148, 1.32), (.14, 1.34), (.148, 1.36), (.148, 1.42), (.13, 1.455), (.001, 1.46)], (0, 0, 0), mat('garrafa', '#58b7ea', .08, alpha=.6, coat=.5), 28))
    o.append(rbox('copos', (.075, .075, .24), (.22, -.02, .82), M.metal, .03, 3))
    return join(o, 'bebedouro')

def copier():
    o = [rbox('base', (.78, .62, .56), (0, 0, .32), M.white, .03, 4), rbox('meio', (.74, .56, .1), (0, .02, .64), M.dark, .015), rbox('topo', (.8, .64, .24), (0, 0, .81), M.white, .035, 4), rbox('tampa', (.72, .54, .06), (0, .03, .96), M.dark, .022, 3),
         rbox('painel', (.3, .15, .03), (.2, -.33, .93), M.black, .012, 3, (.6, 0, 0)), rbox('visor', (.15, .09, .01), (.16, -.341, .945), M.screen, .004, 1, (.6, 0, 0)), rbox('bt', (.04, .04, .014), (.3, -.342, .945), M.green, .008, 2, (.6, 0, 0))]
    for i in range(2): o += [rbox('gav', (.7, .02, .21), (0, -.312, .19+i*.24), M.white, .012), rbox('pux', (.22, .02, .03), (0, -.325, .24+i*.24), M.dark, .01)]
    o.append(rbox('band', (.4, .3, .02), (-.52, 0, .7), M.dark, .008, 2, (0, .22, 0)))
    for i in range(5): o.append(rbox('pap', (.3, .21, .005), (-.5+i*.004, 0, .722+i*.006), M.paper, .001, 1, (0, .22, i*.05-.1)))
    for x in (-.32, .32):
        for y in (-.24, .24): o.append(ball('rod', (x, y, .03), .03, M.black, 10, 6))
    return join(o, 'copiadora')

def cabinet():
    k = mat('arquivo', '#7e93b8', .45); o = [rbox('corpo', (.48, .58, 1.3), (0, 0, .66), k, .02, 3)]
    for i in range(4):
        z = .2+i*.31; op = .2 if i == 2 else 0
        o += [rbox('gv', (.43, .03+op, .285), (0, -.295-op/2, z), k, .012, 3), rbox('px', (.15, .03, .025), (0, -.32-op, z+.04), M.metal, .01), rbox('et', (.1, .008, .045), (0, -.312-op, z+.095), M.paper, .003, 1)]
        if op:
            for j in range(6): o.append(rbox('pasta', (.37, .008, .23), (0, -.33-j*.026, z+.075), mat('pasta', '#f2c879', .8) if j % 2 else M.paper, .003, 1, (.12-.05*j, 0, 0)))
    return join(o, 'arquivo')

def partition():
    o = [rbox('quadro', (1.7, .07, 1.3), (0, 0, .69), M.metal, .02, 3)]
    for s in (1, -1): o.append(rbox('tec', (1.6, .012, 1.2), (0, s*.036, .69), M.teal, .02, 3))
    for x in (-.7, .7): o.append(rbox('pe', (.06, .4, .035), (x, 0, .018), M.dark, .012))
    rnd = random.Random(2)
    for i, (x, z, k) in enumerate(((-.5, .98, '#fffdf4'), (-.27, 1.02, '#ffe066'), (-.3, .86, '#ff9ecb'), (.1, .95, '#fffdf4'), (.42, 1.0, '#9be3b4'))):
        big = k == '#fffdf4'; o.append(rbox('nota', (.17 if big else .1, .004, .23 if big else .1), (x, -.045, z), mat('nota', k, .9), .001, 1, (0, rnd.uniform(-.12, .12), 0))); o.append(ball('pino', (x, -.05, z+(.09 if big else .035)), .012, M.red, 8, 6))
        if big:
            for j in range(4): o.append(rbox('ln', (.11, .002, .008), (x, -.048, z+.03-j*.03), M.dark, 0))
    return join(o, 'divisoria')

def kiosk():
    """Totem de upgrade: o painel fica livre para o texto do jogo."""
    c = mat('totem', '#2b3560', .4, coat=.3)
    o = [rbox('base', (1.5, .62, .12), (0, 0, .06), M.dark, .04, 4), rbox('corpo', (1.3, .36, 2.05), (0, .06, 1.1), c, .07, 5), rbox('mold', (1.16, .05, .98), (0, -.125, 1.5), M.yellow, .024, 4), rbox('tela', (1.06, .03, .88), (0, -.142, 1.5), mat('telatotem', '#10182e', .25), .012, 3)]
    o.append(rbox('console', (1.24, .42, .16), (0, -.24, .8), c, .05, 4, (.38, 0, 0))); o.append(rbox('mesa', (1.0, .3, .02), (0, -.25, .885), M.metal, .009, 2, (-.38+.76, 0, 0)))
    from mathutils import Euler
    R = Euler((.38, 0, 0)).to_matrix(); p = V(0, -.255, .9)
    for prof, m_ in (([(.001, 0), (.15, 0), (.155, .012), (.15, .035), (.118, .04), (.001, .04)], M.yellow), ([(.11, .035), (.112, .06), (.1, .095), (.06, .108), (.001, .11)], M.red)):
        q = lathe('bot', prof, (0, 0, 0), m_, 28); q.data.transform(Matrix.Translation(p) @ R.to_4x4()); o.append(q)
    for i in range(3):
        for s in (1, -1): b = ball('led', p+R @ V(s*(.26+i*.08), 0, .012), (.02, .02, .012), (M.green, M.yellow, M.red)[i], 12, 8); o.append(b)
    o.append(rbox('topo', (.9, .16, .2), (0, .02, 2.2), M.red, .06, 5))
    for s in (1, -1): o.append(tube('ant', [(s*.52, .06, 2.1), (s*.56, .06, 2.3), (s*.6, .06, 2.42)], .012, M.metal, 8)); o.append(ball('bola', (s*.605, .06, 2.44), .04, M.yellow, 16, 10))
    for s in (1, -1):
        for i in range(5): o.append(rbox('vent', (.012, .2, .025), (s*.652, .08, .45+i*.06), M.dark, .005, 1))
    return join(o, 'totem')

def glove():
    o = []
    o.append(loft('luva', [((0, .3, 0), .2, .2, 2.2), ((0, .22, 0), .27, .26, 2.2), ((0, .05, .01), .34, .33, 2.3), ((0, -.2, .04), .45, .43, 2.4), ((0, -.48, .05), .5, .46, 2.4), ((0, -.72, .0), .45, .4, 2.3), ((0, -.86, -.06), .3, .26, 2.2), ((0, -.9, -.08), .12, .1)], M.red, n=20, sub=2, up=(1, 0, 0)))
    o.append(loft('polegar', [((-.3, .0, .1), .13, .14), ((-.45, -.18, .16), .16, .17), ((-.49, -.42, .18), .165, .17), ((-.42, -.62, .16), .13, .13), ((-.38, -.68, .15), .05, .05)], M.red, n=14, sub=2))
    o.append(lathe('punho', [(.2, 0), (.27, .01), (.29, .05), (.29, .2), (.27, .24), (.15, .25)], (0, 0, 0), M.white, 32)); o[-1].data.transform(Matrix.Translation((0, .24, 0)) @ Matrix.Rotation(-math.pi/2, 4, 'X'))
    o.append(tube('costura', [(-.3+.1*i, -.62-.1*math.sin(math.pi*i/6)*1.2, .36-.012*(i-3)**2) for i in range(7)], .012, mat('verm2', '#a81f2b', .4), 8))
    for i in range(3): o.append(tube('cad', [(-.1, .02+i*.07, .335-.02*i), (0, .0+i*.07, .352-.022*i), (.1, .02+i*.07, .335-.02*i)], .014, M.white, 8))
    # mola sanfonada e base
    turns = 7; o.append(tube('mola', [(math.cos(k*.5)*.16, .5+k*.5/(2*math.pi)*.305, math.sin(k*.5)*.16) for k in range(int(turns*4*math.pi)+1)], .026, M.metal, 8))
    o.append(lathe('flange', [(.001, 0), (.3, 0), (.32, .02), (.3, .06), (.001, .06)], (0, 0, 0), M.dark, 32)); o[-1].data.transform(Matrix.Translation((0, 2.62, 0)) @ Matrix.Rotation(-math.pi/2, 4, 'X'))
    return join(o, 'luva')

def window():
    """Vão de 6x3.6 m com caixilho entortado e cacos presos nas bordas."""
    o = []; W, Hh = 6., 3.6
    o += [rbox('peitoril', (W+.3, .5, .12), (0, 0, .06), M.metal, .03, 3), rbox('verga', (W+.3, .34, .2), (0, 0, Hh+.0), M.dark, .03, 3)]
    for s in (1, -1): o.append(rbox('mont', (.18, .34, Hh), (s*(W/2+.03), 0, Hh/2), M.dark, .03, 3))
    for x, b in ((-1., .5), (1., -.4)):   # montantes quebrados
        o.append(tube('toco', [(x, 0, Hh-.1), (x+.02*b, .03, Hh-.45), (x+.25*b, .22, Hh-.75), (x+.5*b, .36, Hh-.8)], .035, M.dark, 8)); o.append(tube('toco', [(x, 0, .1), (x, .02, .34), (x-.12*b, .16, .52)], .035, M.dark, 8))
    rnd = random.Random(11)
    def shard(a, b, tip):
        n = V(0, .012, 0); q = [Vector(a), Vector(b), Vector(tip)]
        o.append(obj('caco', [p-n for p in q]+[p+n for p in q], [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], M.glass, smooth=False)); fix_normals(o[-1])
    def run(a, b, inn, lo, hi, k):
        a, b, inn = Vector(a), Vector(b), Vector(inn); ts = [0]
        while ts[-1] < 1: ts.append(min(1, ts[-1]+rnd.uniform(.5, 1.5)/k))
        for t0, t1 in zip(ts, ts[1:]):
            if rnd.random() < .12: continue
            shard(a.lerp(b, t0), a.lerp(b, t1), a.lerp(b, (t0+t1)/2+rnd.uniform(-.4, .4)/k)+inn*rnd.uniform(lo, hi))
    x, z0, z1 = W/2-.05, .11, Hh-.09
    run((-x, 0, z1), (x, 0, z1), (0, 0, -1), .15, .85, 15); run((-x, 0, z0), (x, 0, z0), (0, 0, 1), .06, .32, 17); run((-x, 0, z0), (-x, 0, z1), (1, 0, 0), .12, .65, 9); run((x, 0, z0), (x, 0, z1), (-1, 0, 0), .12, .65, 9)
    return join(o, 'janela')

def elevator():
    o = [rbox('mold', (2.7, .22, 2.75), (0, .06, 1.375), mat('batente', '#454d6b', .4), .04, 4), rbox('vao', (2.14, .06, 2.4), (0, -.04, 1.2), M.black, .01)]
    for s in (1, -1):
        o.append(rbox('porta', (1.0, .05, 2.36), (s*.53, -.075, 1.19), M.metal, .012, 3)); o.append(rbox('friso', (.7, .02, 1.9), (s*.53, -.1, 1.2), mat('metal2', '#a4acbc', .35, .9), .01, 3))
    o += [rbox('visor', (.7, .05, .22), (0, -.07, 2.57), M.black, .03, 3), rbox('seta', (.05, .02, .1), (0, -.097, 2.57), mat('laranja', '#ff8a2b', .4, emit=2.5), .01)]
    for s in (1, -1): o.append(rbox('bico', (.09, .02, .035), (s*.028, -.097, 2.555 if 0 else 2.6), mat('laranja', '#ff8a2b', .4, emit=2.5), .008, 2, (0, s*.75, 0)))
    o.append(rbox('botoeira', (.14, .04, .3), (1.6, .13, 1.15), M.metal, .02, 3))
    for i in range(2): o.append(ball('bt', (1.6, .105, 1.08+i*.13), (.035, .015, .035), M.yellow if i else M.white, 16, 10))
    return join(o, 'elevador')

def belt():
    """Módulo de 2 m de esteira (corre em -Y)."""
    o = [rbox('lona', (2.3, 2.0, .07), (0, 0, .055), mat('lona', '#2c2f3d', .85), 0)]
    for s in (1, -1):
        o.append(rbox('guia', (.16, 2.0, .16), (s*1.2, 0, .08), M.yellow, .0))
        for i in range(5): o.append(rbox('faixa', (.166, .16, .165), (s*1.2, -.8+i*.4, .08), M.black, 0))
        o.append(rbox('seta', (.75, .16, .012), (s*.24, .0, .094), M.yellow, .004, 1, (0, 0, s*.65)))
    for i in range(7): o.append(rbox('ripa', (2.24, .02, .012), (0, -.9+i*.3, .094), mat('lona2', '#41465a', .8), .004, 1))
    return join(o, 'esteira')

def lamp():
    return join([rbox('cx', (1.5, .42, .07), (0, 0, -.035), M.white, .02, 3), rbox('luz', (1.38, .32, .02), (0, 0, -.072), mat('luz', '#fff3d6', .5, emit=3.), .008, 2)], 'luminaria')

def bin_():
    o = [lathe('lixo', [(.001, 0), (.12, 0), (.125, .01), (.16, .32), (.17, .325), (.17, .345), (.15, .345), (.118, .03), (.001, .03)], (0, 0, 0), M.dark, 28)]; rnd = random.Random(4)
    for i in range(7):
        b = ball('bolinha', (rnd.uniform(-.07, .07), rnd.uniform(-.07, .07), .27+.045*(i % 3)), .055, M.paper, 9, 6)
        for v in b.data.vertices: v.co += V(*[rnd.uniform(-.009, .009) for _ in range(3)])
        for p in b.data.polygons: p.use_smooth = False
        o.append(b)
    return join(o, 'lixeira')

def clock():
    q = lathe('rel', [(.001, 0), (.2, 0), (.21, .01), (.21, .045), (.19, .05), (.182, .03), (.001, .03)], (0, 0, 0), M.dark, 36); f = lathe('mostr', [(.001, .031), (.183, .032)], (0, 0, 0), M.paper, 36); o = [q, f]
    for i in range(12): a = i*math.pi/6; o.append(rbox('m', (.01, .03 if i % 3 == 0 else .016, .004), (math.sin(a)*.158, math.cos(a)*.158, .035), M.dark, 0, 1, (0, 0, -a)))
    o += [rbox('h', (.014, .1, .004), (.03, .036, .038), M.dark, 0, 1, (0, 0, -.7)), rbox('m', (.009, .145, .004), (0, .065, .041), M.dark, 0), rbox('s', (.005, .15, .004), (-.05, -.03, .044), M.red, 0, 1, (0, 0, -1.05-1.0)), ball('eixo', (0, 0, .043), .011, M.red, 12, 8)]
    for x in o: x.data.transform(Matrix.Rotation(math.pi/2, 4, 'X'))
    return join(o, 'relogio')

def leg():
    """Perna do chefe para a primeira pessoa: origem no quadril, chute para -Y."""
    n = mat('calca', '#262b45', .85); sh = mat('sapato', '#5a2413', .22, coat=.6)
    o = [loft('perna', [((0, .1, .02), .1, .1), ((0, 0, .02), .125, .13), ((0, -.3, .02), .105, .115), ((0, -.48, .015), .09, .1), ((0, -.75, .0), .08, .09), ((0, -.86, 0), .09, .1), ((0, -.885, 0), .087, .097), ((0, -.875, 0), .06, .06)], n, n=18, up=(1, 0, 0))]
    o.append(tube('meia', [(0, -.84, 0), (0, -.9, 0), (0, -.95, 0)], .055, mat('meia', '#c1392b', .8), 14))
    o.append(loft('sapato', [((0, -.985, -.11), .036, .036, 2.4), ((0, -.985, -.095), .058, .056, 2.4), ((0, -.985, -.02), .066, .07, 2.4), ((0, -.99, .06), .068, .06, 2.4), ((0, -1.005, .14), .076, .045, 2.4), ((0, -1.013, .2), .062, .034, 2.3), ((0, -1.015, .225), .03, .018)], sh, n=18, up=(1, 0, 0)))
    o.append(loft('sola', [((0, -1.045, -.125), .05, .014, 3), ((0, -1.05, -.05), .07, .014, 3), ((0, -1.05, .04), .072, .014, 3), ((0, -1.05, .15), .08, .014, 3), ((0, -1.05, .235), .05, .014, 3)], M.black, n=14, up=(1, 0, 0)))
    o.append(rbox('salto', (.12, .035, .1), (0, -1.07, -.075), M.black, .012, 3))
    for i in range(4): o.append(tube('cad', [(-.035, -.938+.002*i, .03+i*.026-.01), (0, -.93-.008*i, .03+i*.026), (.035, -.938+.002*i, .03+i*.026-.01)], .0065, M.black, 6))
    return join(o, 'perna_chefe')

def room(sides=(1,), c1='#5b78a8', c2='#536e9c', cw='#f0e6d2', cp='#a96f45', cb='#6d4328'):
    """Sala 20 x 28 x 4.7 m. Janelas em +Y (três vãos), elevador em -Y."""
    o = []; A, B_ = mat('carpete', c1, .95), mat('carpete2', c2, .95); wall = mat('parede', cw, .85); pan = mat('lambri', cp, .55); base = mat('rodape', cb, .5); teto = mat('teto', '#f6f3ea', .9); grid = mat('grade', '#cfd2d6', .6); pil = mat('pilar', '#e3d5ba', .8)
    vs, fs, mi = [], [], []
    for i in range(20):
        for j in range(28):
            b = len(vs); x, y = i-10, j-14; vs += [(x, y, 0), (x+1, y, 0), (x+1, y+1, 0), (x, y+1, 0)]; fs.append((b, b+1, b+2, b+3)); mi.append((i+j) % 2)
    f = obj('piso', vs, fs, A, smooth=False); f.data.materials.append(B_)
    for p, m_ in zip(f.data.polygons, mi): p.material_index = m_
    o.append(f); H = 4.7
    def wallseg(c, ln, ax):   # ax=0: parede ao longo de Y; 1: ao longo de X
        n = -1 if (c[0] if ax == 0 else c[1]) > 0 else 1
        sz = lambda t, h: (t, ln, h) if ax == 0 else (ln, t, h)
        at = lambda d, z: (c[0]+n*d, c[1], z) if ax == 0 else (c[0], c[1]+n*d, z)
        o.append(rbox('par', sz(.2, H), at(-.1, H/2), wall, 0)); o.append(rbox('lam', sz(.05, .95), at(.02, .5), pan, .008, 1)); o.append(rbox('rod', sz(.08, .16), at(.035, .08), base, .015, 2)); o.append(rbox('frs', sz(.09, .06), at(.04, 1.0), base, .018, 2)); o.append(rbox('mol', sz(.1, .12), at(.045, H-.06), base, .03, 2))
        k = int(ln/.8)
        for i in range(k):
            q = -ln/2+(i+.5)*ln/k; p = at(.05, .52); p = (p[0], p[1]+q, p[2]) if ax == 0 else (p[0]+q, p[1], p[2])
            o.append(rbox('alm', (.025, ln/k-.16, .62) if ax == 0 else (ln/k-.16, .025, .62), p, pan, .011, 1))
    for s in sides:
        wallseg((s*10, 0), 28, 0)
        for y in (-9.4, -4.7, 0, 4.7, 9.4): o.append(rbox('pil', (.36, .5, H), (s*9.9, y, H/2), pil, .04, 2)); o.append(rbox('pilb', (.44, .58, .22), (s*9.9, y, .11), base, .03, 2))
    for s in (1, -1):
        wallseg((s*5.7, -14), 8.6, 1)
        o.append(rbox('pj', (.5, .5, H), (s*3.18, 14, H/2), pil, .05, 3)); o.append(rbox('pj2', (.6, .6, .3), (s*3.18, 14, .15), base, .03, 2)); o.append(rbox('pc', (.6, .5, H), (s*9.75, 14, H/2), pil, .05, 3))
    o.append(rbox('ve', (2.8, .2, H-2.7), (0, -14.1, (H+2.7)/2), wall, 0))
    o.append(rbox('vj', (20, .4, H-3.62), (0, 14, (H+3.62)/2), wall, .02, 1)); o.append(rbox('vj2', (20, .5, .14), (0, 13.98, 3.75), base, .03, 2))
    o.append(rbox('teto', (20, 28.4, .1), (0, 0, H+.05), teto, 0))
    for i in range(1, 16): o.append(rbox('g', (.03, 28, .03), (-10+i*1.25, 0, H-.01), grid, 0))
    for j in range(1, 22): o.append(rbox('g', (20, .03, .03), (0, -14+j*1.273, H-.01), grid, 0))
    return join(o, 'sala')

ALL = dict(sala=room, mesa=desk, cadeira=chair, planta=plant, bebedouro=cooler, copiadora=copier, arquivo=cabinet, divisoria=partition, totem=kiosk, luva=glove, janela=window, elevador=elevator, esteira=belt, luminaria=lamp, lixeira=bin_, relogio=clock, perna_chefe=leg)

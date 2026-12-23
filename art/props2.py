"""Máquinas, ferramentas e alas novas. Frente (lado que atira) para -Y."""
from props import *
import props
def xf(o, pos=(0, 0, 0), rx=0, ry=0, rz=0):
    from mathutils import Euler
    o.data.transform(Matrix.Translation(pos) @ Euler((rx, ry, rz)).to_matrix().to_4x4()); return o
Q = math.pi/2

def blower():
    """Soprador na mão direita: punho na origem, bico para -Y."""
    or_ = mat('laranjamaq', '#ff7a1a', .35, coat=.4)
    o = [loft('motor', [((0, .3, .0), .06, .06, 2.6), ((0, .27, .0), .12, .12, 2.6), ((0, .1, .0), .15, .15, 2.6), ((0, -.1, -.0), .14, .14, 2.6), ((0, -.2, -.01), .09, .09, 2.4)], or_, n=20, up=(1, 0, 0))]
    o.append(loft('cano', [((0, -.16, -.01), .082, .082), ((0, -.4, -.02), .075, .075), ((0, -.72, -.03), .075, .075), ((0, -.95, -.03), .1, .06, 3), ((0, -1.0, -.03), .115, .055, 3), ((0, -1.0, -.03), .095, .04, 3), ((0, -.9, -.03), .07, .03, 3)], M.dark, n=20, up=(1, 0, 0)))
    for y in (-.36, -.7): o.append(xf(lathe('anel', [(.08, -.02), (.094, -.018), (.094, .018), (.08, .02)], (0, 0, 0), M.yellow, 24), (0, y, -.02), Q))
    o.append(tube('alca', [(0, .2, .12), (0, .2, .22), (0, .12, .265), (0, -.06, .26), (0, -.12, .2), (0, -.12, .1)], .026, M.black, 10))
    for s in (1, -1):
        o.append(xf(lathe('grade', [(.001, 0), (.1, 0), (.105, .012), (.09, .02), (.001, .02)], (0, 0, 0), M.dark, 28), (s*.14, .1, 0), 0, s*Q))
        for i in range(4): o.append(rbox('gr', (.02, .012, .15-.03*abs(i-1.5)), (s*.166, .055+i*.03, 0), M.metal, .004, 1))
    o.append(rbox('gat', (.03, .05, .03), (0, -.02, .225), M.red, .01)); o.append(ball('tampa', (.0, .27, .1), (.04, .04, .03), M.red, 14, 8))
    return join(o, 'soprador')

def wreck():
    """Bola de demolição: origem no gancho do teto, pende 3.1 m."""
    o = [lathe('gancho', [(.001, .05), (.2, .05), (.22, .0), (.18, -.08), (.06, -.1), (.001, -.1)], (0, 0, 0), M.yellow, 28)]
    for i in range(13):
        z = -.16-i*.16; t = Matrix.Rotation(Q*(i % 2), 3, 'Z')
        o.append(tube('elo', [t @ V(math.cos(a)*.055, 0, math.sin(a)*.1)+V(0, 0, z) for a in [k*math.pi/4 for k in range(9)]], .019, M.metal, 6))
    ir = mat('ferro', '#3a4054', .28, .7, coat=.3)
    o.append(ball('bola', (0, 0, -3.0), .72, ir, 36, 22)); o.append(lathe('colar', [(.05, -2.2), (.12, -2.21), (.16, -2.3), (.26, -2.33), (.27, -2.38), (.001, -2.38)], (0, 0, 0), M.yellow, 28))
    o.append(lathe('faixa', [(.70, -3.09), (.735, -3.08), (.742, -3.0), (.735, -2.92), (.70, -2.91)], (0, 0, 0), M.yellow, 40))
    for i in range(10): a = i*math.pi/5; o.append(xf(rbox('fx', (.02, .2, .17), (0, 0, 0), M.black, .004, 1, (.6, 0, 0)), (math.cos(a)*.738, math.sin(a)*.738, -3), 0, 0, a))
    for s in (1, -1):   # olhos bravos dos dois lados
        for k in (1, -1):
            o.append(ball('olho', (k*.23, s*.62, -2.72), (.13, .07, .15), M.white, 16, 10)); o.append(ball('pup', (k*.2, s*.685, -2.74), (.05, .03, .06), M.black, 12, 8))
            o.append(rbox('sob', (.3, .08, .075), (k*.24, s*.66, -2.555), M.red, .025, 3, (0, -k*.38, 0)))
    return join(o, 'bola')

def cat_base():
    o = []
    for s in (1, -1):
        o.append(rbox('viga', (.18, 2.9, .22), (s*.62, 0, .42), M.wood, .03, 3)); o.append(rbox('esc', (.15, .16, 1.35), (s*.62, -.35, 1.05), M.wood2, .025, 2, (-.5, 0, 0))); o.append(rbox('esc2', (.15, .16, 1.35), (s*.62, .35, 1.05), M.wood2, .025, 2, (.5, 0, 0)))
        o.append(rbox('topo', (.22, .34, .22), (s*.62, 0, 1.6), M.metal, .04, 3))
        for y in (-1.05, 1.05):
            o.append(xf(lathe('roda', [(.001, -.07), (.36, -.07), (.4, -.055), (.4, .055), (.36, .07), (.001, .07)], (0, 0, 0), M.wood2, 28), (s*.82, y, .4), 0, Q)); o.append(xf(lathe('aro', [(.385, -.06), (.425, -.05), (.425, .05), (.385, .06)], (0, 0, 0), M.metal, 28), (s*.82, y, .4), 0, Q)); o.append(ball('cubo', (s*.91, y, .4), (.05, .1, .1), M.yellow, 14, 8))
    for y in (-1.3, 1.3): o.append(rbox('trav', (1.4, .18, .18), (0, y, .42), M.wood, .03, 3))
    o.append(xf(lathe('eixo', [(.001, -.72), (.07, -.72), (.07, .72), (.001, .72)], (0, 0, 0), M.metal, 16), (0, 0, 1.6), 0, Q))
    o.append(rbox('placa', (1.3, .06, .5), (0, -1.42, .72), M.red, .03, 3)); o.append(rbox('placa2', (1.18, .04, .38), (0, -1.45, .72), M.paper, .015, 2))
    return join(o, 'catapulta')

def cat_arm():
    """Braço: origem no eixo, cesto em +Y."""
    o = [loft('haste', [((0, -.7, 0), .1, .1, 4), ((0, -.6, 0), .11, .11, 4), ((0, 1.6, 0), .075, .075, 4), ((0, 1.7, 0), .05, .05, 4)], M.wood, n=12, up=(1, 0, 0)), rbox('contra', (.7, .45, .5), (0, -.75, -.05), M.dark, .06, 4)]
    o.append(lathe('cesto', [(.001, -.06), (.3, -.05), (.5, .1), (.56, .26), (.53, .29), (.47, .14), (.28, .02), (.001, .0)], (0, 2.05, 0), M.yellow, 32))
    for y in (.3, .8, 1.3): o.append(rbox('cinta', (.24, .1, .24), (0, y, 0), M.metal, .03, 2))
    return join(o, 'catapulta_braco')

def fan():
    """Turbina industrial: cubo em z=1.7, sopra para -Y."""
    az = mat('azulmaq', '#2f7fd6', .35, coat=.4); o = []
    ring = lambda r, y, t, m_: xf(lathe('aro', [(r-t, -.05), (r+t, -.05), (r+t, .05), (r-t, .05), (r-t, -.05)], (0, 0, 0), m_, 44), (0, y, 1.7), Q)
    o.append(xf(lathe('duto', [(1.36, -.32), (1.46, -.34), (1.5, -.28), (1.44, 0), (1.5, .28), (1.46, .34), (1.36, .32), (1.33, 0), (1.36, -.32)], (0, 0, 0), az, 48), (0, 0, 1.7), Q))
    for r in (.45, .8, 1.12): o.append(ring(r, .3, .014, M.metal))
    for i in range(8): a = i*math.pi/4; o.append(tube('raio', [(math.cos(a)*.2, .3, 1.7+math.sin(a)*.2), (math.cos(a)*1.4, .3, 1.7+math.sin(a)*1.4)], .016, M.metal, 6, 0))
    o.append(xf(lathe('motor', [(.001, -.2), (.2, -.2), (.26, -.12), (.26, .16), (.18, .24), (.001, .24)], (0, 0, 0), M.dark, 28), (0, .42, 1.7), Q))
    for s in (1, -1): o.append(loft('pe', [((s*1.42, 0, 1.5), .06, .16, 4), ((s*1.3, 0, .6), .08, .2, 4), ((s*1.2, 0, .1), .1, .4, 4)], M.yellow, n=12)); o.append(rbox('sap', (.3, 1.3, .12), (s*1.2, 0, .06), M.dark, .03, 3))
    o.append(rbox('caixa', (.4, .25, .4), (1.3, .3, .75), M.white, .04, 3)); o.append(ball('bt', (1.3, .44, .8), .06, M.red, 12, 8))
    return join(o, 'ventilador')

def fan_blades():
    o = [xf(lathe('cubo', [(.001, -.12), (.2, -.12), (.23, 0), (.19, .14), (.1, .22), (.001, .25)], (0, 0, 0), M.red, 28), (0, 0, 0), Q)]
    for i in range(5):
        rows = [((0, 0, r), w, .02, 2.4) for r, w in ((.12, .1), (.35, .2), (.75, .33), (1.1, .36), (1.24, .26), (1.28, .12))]
        b = loft('pa', rows, M.white, n=14, up=(1, 0, 0)); b.data.transform(Matrix.Rotation(i*2*math.pi/5, 4, 'Y') @ Matrix.Rotation(.5, 4, 'Z')); o.append(b)
    return join(o, 'ventilador_helice')

def vacuum():
    """Tubo do RH: boca em z=2.4, teto em 4.7, saída 6.2 m para -Y."""
    vd = mat('verdemaq', '#35b38a', .35, coat=.4); o = []
    o.append(lathe('funil', [(.3, 3.35), (.36, 3.3), (.42, 3.05), (.75, 2.6), (.98, 2.42), (1.02, 2.36), (.98, 2.33), (.9, 2.4), (.68, 2.62), (.34, 3.05), (.28, 3.35)], (0, 0, 0), vd, 40)); o.append(lathe('labio', [(.95, 2.30), (1.05, 2.31), (1.08, 2.37), (1.05, 2.43), (.97, 2.42), (.95, 2.30)], (0, 0, 0), M.yellow, 40))
    pts = [V(0, 0, 3.3), V(0, 0, 3.65), V(0, -.12, 3.95), V(0, -.4, 4.12), V(0, -.8, 4.15), V(0, -6.2, 4.15)]
    o.append(tube('cano', pts, .33, M.white, 20, 2))
    for i in range(9): y = -.95-i*.65; o.append(xf(lathe('anel', [(.32, -.06), (.385, -.05), (.385, .05), (.32, .06)], (0, 0, 0), vd if i % 2 else M.yellow, 28), (0, y, 4.15), Q))
    for z in (3.36, 3.6): o.append(lathe('anel', [(.32, z-.05), (.39, z-.04), (.39, z+.04), (.32, z+.05)], (0, 0, 0), M.yellow, 28))
    for y in (-1.5, -4): o.append(rbox('sup', (.1, .1, .4), (0, y, 4.6), M.dark, .02, 2))
    o.append(rbox('motor', (.75, .6, .5), (.62, .0, 3.75), M.dark, .08, 4)); o.append(ball('luz', (.62, -.32, 3.8), .08, M.green, 14, 8))
    return join(o, 'aspirador')

def robot():
    """Robô do RH, 1.75 m: monociclo, gravata e uma bota na mola."""
    w = mat('robo', '#eef1f7', .28, coat=.5); o = []
    o.append(xf(lathe('roda', [(.1, -.09), (.24, -.1), (.29, -.06), (.3, 0), (.29, .06), (.24, .1), (.1, .09)], (0, 0, 0), M.black, 32), (0, 0, .3), 0, Q)); o.append(xf(lathe('calota', [(.001, -.11), (.14, -.11), (.15, 0), (.14, .11), (.001, .11)], (0, 0, 0), M.yellow, 24), (0, 0, .3), 0, Q))
    for s in (1, -1): o.append(tube('garfo', [(s*.16, 0, .3), (s*.17, 0, .5), (s*.1, 0, .64)], .035, M.dark, 10))
    o.append(loft('corpo', [((0, 0, .58), .12, .11, 3), ((0, 0, .62), .24, .2, 3), ((0, 0, .85), .31, .25, 3), ((0, 0, 1.08), .29, .24, 3), ((0, 0, 1.17), .16, .14, 2.6)], w, n=24, up=(1, 0, 0)))
    S = Surf(o[-1]); o.append(patch('grav', S, [(-.035, 1.1), (-.03, 1.05), (-.065, .78), (0, .7)], [(.035, 1.1), (.03, 1.05), (.065, .78), (0, .7)], M.red, .02))
    o.append(patch('cracha', S, [(.12, 1.0), (.12, .88)], [(.24, 1.0), (.24, .88)], M.paper, .012, sub=0))
    o.append(tube('pesc', [(0, 0, 1.14), (0, 0, 1.28)], .06, M.dark, 14)); o.append(rbox('cab', (.56, .42, .4), (0, 0, 1.46), w, .11, 6)); o.append(rbox('visor', (.46, .04, .27), (0, -.2, 1.46), mat('telatotem', '#10182e', .25), .06, 5))
    rd = mat('olhorobo', '#ff3b30', .3, emit=3.)
    for s in (1, -1):
        o.append(ball('olho', (s*.11, -.222, 1.47), (.045, .015, .055), rd, 14, 8)); o.append(rbox('sob', (.14, .02, .035), (s*.115, -.226, 1.55), rd, .008, 2, (0, -s*.4, 0)))
        o.append(xf(lathe('orelha', [(.001, 0), (.09, 0), (.1, .03), (.07, .07), (.001, .07)], (0, 0, 0), M.yellow, 20), (s*.27, 0, 1.46), 0, s*Q))
        o.append(tube('braco', [(s*.28, 0, 1.03), (s*.42, -.02, .95), (s*.46, -.16, .82), (s*.4, -.3, .84)], .045, M.dark, 10)); o.append(ball('mao', (s*.39, -.33, .85), .085, M.yellow, 14, 10))
    o.append(rbox('boca', (.16, .012, .022), (0, -.224, 1.375), rd, .006, 1)); o.append(tube('ant', [(0, .02, 1.64), (0, .02, 1.8)], .014, M.metal, 8)); o.append(ball('antb', (0, .02, 1.83), .045, rd, 14, 8))
    o.append(tube('mola', [(math.cos(k*.6)*.06, -.22-k*.0062, .74+math.sin(k*.6)*.06) for k in range(50)], .014, M.metal, 6, 0)); o.append(loft('bota', [((0, -.53, .72), .07, .09), ((0, -.55, .8), .085, .1), ((0, -.62, .9), .08, .1), ((0, -.66, .98), .05, .07)], M.wood2, n=14, up=(1, 0, 0)))
    o.append(rbox('sola', (.19, .05, .36), (0, -.665, .82), M.black, .02, 3))
    return join(o, 'robo')

def cannon():
    o = []; ir = mat('ferro', '#3a4054', .28, .7, coat=.3); a = .62
    bar = lathe('cano', [(.001, -1.05), (.12, -1.04), (.16, -.96), (.12, -.88), (.3, -.84), (.62, -.72), (.72, -.4), (.7, .2), (.56, 1.0), (.52, 1.5), (.62, 1.58), (.66, 1.68), (.62, 1.8), (.48, 1.8), (.44, 1.6), (.44, .8), (.001, .8)], (0, 0, 0), ir, 44)
    T = Matrix.Translation((0, 0, 1.25)) @ Matrix.Rotation(Q-a, 4, 'X'); bar.data.transform(T); o.append(bar)
    for z, r in ((-.45, .73), (.3, .69), (1.0, .57)):
        q = lathe('aro', [(r-.03, z-.08), (r+.045, z-.06), (r+.045, z+.06), (r-.03, z+.08)], (0, 0, 0), M.gold, 44); q.data.transform(T); o.append(q)
    f = tube('pavio', [(0, .62, -.5), (0, .8, -.52), (0, .9, -.65)], .03, M.paper, 8); f.data.transform(T); o.append(f)
    for s in (1, -1):
        o.append(rbox('lat', (.16, 2.0, .5), (s*.82, .15, .85), M.red, .06, 4)); o.append(rbox('lat2', (.18, 1.0, .3), (s*.82, .75, .55), M.red, .06, 4, (-.4, 0, 0)))
        o.append(xf(lathe('roda', [(.5, -.07), (.66, -.09), (.7, -.05), (.7, .05), (.66, .09), (.5, .07), (.5, -.07)], (0, 0, 0), M.wood, 36), (s*1.05, -.1, .7), 0, Q)); o.append(ball('cubo', (s*1.06, -.1, .7), (.14, .16, .16), M.gold, 18, 10))
        for i in range(8): t = i*math.pi/4; o.append(tube('raio', [(s*1.05, -.1+math.cos(t)*.1, .7+math.sin(t)*.1), (s*1.05, -.1+math.cos(t)*.55, .7+math.sin(t)*.55)], .04, M.wood, 8, 0))
    o.append(xf(lathe('eixo', [(.001, -1.1), (.08, -1.1), (.08, 1.1), (.001, 1.1)], (0, 0, 0), M.dark, 14), (0, -.1, .7), 0, Q))
    return join(o, 'canhao')

def ufo():
    o = [lathe('casco', [(.001, -.55), (.7, -.52), (1.3, -.35), (2.7, .0), (2.95, .12), (2.9, .24), (2.4, .42), (1.4, .72), (1.25, .75), (.001, .75)], (0, 0, 0), M.metal, 56)]
    o.append(lathe('aro', [(2.8, .0), (3.02, .04), (3.08, .13), (3.02, .22), (2.8, .27)], (0, 0, 0), M.red, 56)); o.append(lathe('emissor', [(.001, -.62), (.6, -.6), (.72, -.5), (.6, -.45)], (0, 0, 0), mat('feixe', '#9dff6b', .3, emit=2.5), 36))
    for i in range(14): a = i*math.pi/7; o.append(ball('luz', (math.cos(a)*2.05, math.sin(a)*2.05, -.19), .13, (M.yellow, M.green)[i % 2], 12, 8))
    pele = mat('alien', '#8fdc5a', .5)
    o.append(loft('acorpo', [((0, 0, .7), .32, .26), ((0, 0, 1.0), .28, .22), ((0, 0, 1.2), .1, .1)], M.dark, n=16, up=(1, 0, 0))); o.append(ball('acab', (0, 0, 1.52), (.36, .32, .4), pele, 24, 16))
    for s in (1, -1): o.append(ball('aolho', (s*.15, -.26, 1.54), (.11, .07, .15), M.black, 16, 10)); o.append(ball('abri', (s*.13, -.32, 1.6), .025, M.white, 8, 6))
    o.append(rbox('agrav', (.1, .03, .3), (0, -.27, 1.0), M.red, .02, 2))
    o.append(lathe('cupula', [(1.2, .72), (1.2, .95), (1.08, 1.4), (.8, 1.8), (.4, 2.02), (.001, 2.08)], (0, 0, 0), M.glass, 40)); o.append(lathe('gola', [(1.15, .7), (1.32, .72), (1.32, .82), (1.15, .85)], (0, 0, 0), M.yellow, 44))
    return join(o, 'disco')

def rocket():
    o = [lathe('corpo', [(.001, 1.3), (1.2, 1.3), (1.35, 1.5), (1.75, 4), (1.8, 6), (1.65, 8.5), (1.3, 10.4)], (0, 0, 0), M.white, 48), lathe('ogiva', [(1.32, 10.35), (1.36, 10.45), (.95, 11.9), (.45, 12.9), (.1, 13.35), (.001, 13.4)], (0, 0, 0), M.red, 48), lathe('bocal', [(.7, 1.35), (.8, 1.1), (1.15, .4), (1.05, .4), (.7, 1.1), (.001, 1.2)], (0, 0, 0), M.dark, 36)]
    for z, r in ((2.6, 1.56), (8.9, 1.6)): o.append(lathe('fx', [(r-.05, z-.22), (r+.05, z-.2), (r+.05, z+.2), (r-.05, z+.22)], (0, 0, 0), M.red, 48))
    for i in range(4):
        a = i*Q+math.pi/4; d = V(math.cos(a), math.sin(a), 0); o.append(loft('aleta', [(d*1.2+V(0, 0, 3.9), .5, .06, 3), (d*1.9+V(0, 0, 3.0), .8, .09, 3), (d*2.7+V(0, 0, 1.6), .7, .09, 3), (d*3.0+V(0, 0, .3), .3, .07, 3)], M.red, n=14, up=(0, 0, 1)))
    for z, s in ((8.0, .55), (6.2, .55)): o.append(xf(lathe('jan', [(s+.12, -.1), (s+.14, .1), (s, .14), (s-.02, .05), (.001, .05)], (0, 0, 0), M.gold, 32), (0, -1.68, z), Q)); o.append(ball('vid', (0, -1.72, z), (s, .12, s), M.screen, 24, 12))
    return join(o, 'foguete')

def donuts():
    o = [rbox('caixa', (.8, .56, .12), (0, 0, .06), mat('rosa', '#ff8fbd', .6), .02, 3), rbox('tampa', (.8, .5, .03), (0, .42, .26), mat('rosa', '#ff8fbd', .6), .01, 2, (1.0, 0, 0))]
    for i in range(6):
        x, y = -.25+(i % 3)*.25, -.13+(i//3)*.26; c = ('#7a4226', '#ff6fa8', '#fff3dc')[i % 3]
        o.append(lathe('massa', [(.035, .13), (.075, .1), (.115, .13), (.115, .16), (.075, .185), (.035, .16), (.035, .13)], (x, y, 0), mat('massa', '#d99a52', .7), 24)); o.append(lathe('cob', [(.036, .165), (.05, .19), (.076, .2), (.105, .188), (.118, .16)], (x, y, 0), mat('cob', c, .3, coat=.4), 24))
        for k in range(6): a = k*1.05+i; o.append(rbox('gran', (.022, .008, .008), (x+math.cos(a)*.076, y+math.sin(a)*.076, .2), (M.yellow, M.blue, M.red)[k % 3], .002, 1, (0, 0, a*2)))
    return join(o, 'rosquinhas')

def crown():
    n = 10; o = [lathe('aro', [(.17, 0), (.2, .0), (.205, .07), (.17, .07), (.17, 0)], (0, 0, 0), M.gold, 30)]
    for i in range(n//2):
        a = i*4*math.pi/n; d = V(math.cos(a), math.sin(a), 0); o.append(loft('ponta', [(d*.187+V(0, 0, .05), .07, .016, 3), (d*.195+V(0, 0, .13), .035, .013, 3), (d*.2+V(0, 0, .19), .008, .008)], M.gold, n=8, up=(-d.y, d.x, 0))); o.append(ball('perola', d*.2+V(0, 0, .2), .023, M.red, 10, 8)); o.append(ball('gema', V(math.cos(a), math.sin(a), 0)*.205+V(0, 0, .035), .02, M.blue, 8, 6))
    return join(o, 'coroa')

def wall(broken):
    """Divisória entre alas em x=0; quando quebrada, abre y de -3.0 a 4.2."""
    o = []; H = 4.7; W = mat('parede', '#f0e6d2', .85); pan = mat('lambri', '#a96f45', .55); base = mat('rodape', '#6d4328', .5); pil = mat('pilar', '#e3d5ba', .8); tj = mat('tijolo', '#c4603f', .9); tj2 = mat('tijolo2', '#a94e33', .9); G0, G1 = -3.0, 4.2
    segs = [(-14.2, G0), (G1, 14.2)] if broken else [(-14.2, 14.2)]
    for a, b in segs:
        L, c = b-a, (a+b)/2; o.append(rbox('p', (.2, L, H), (0, c, H/2), W, 0))
        for s in (1, -1):
            at = lambda d: s*(.1+d)
            o += [rbox('lam', (.05, L, .95), (at(.02), c, .5), pan, .008, 1), rbox('rod', (.08, L, .16), (at(.035), c, .08), base, .015, 2), rbox('frs', (.09, L, .06), (at(.04), c, 1.0), base, .018, 2), rbox('mol', (.1, L, .12), (at(.045), c, H-.06), base, .03, 2)]
            k = max(1, int(L/.8))
            for i in range(k): o.append(rbox('alm', (.025, L/k-.16, .62), (at(.05), a+(i+.5)*L/k, .52), pan, .011, 1))
    for y in (-9.4, -4.7, 0, 4.7, 9.4):
        if broken and G0-.2 < y < G1+.2: continue
        for s in (1, -1): o.append(rbox('pil', (.36, .5, H), (s*.2, y, H/2), pil, .04, 2)); o.append(rbox('pilb', (.44, .58, .22), (s*.2, y, .11), base, .03, 2))
    if broken:
        o.append(rbox('verga', (.2, G1-G0, H-3.5), (0, (G0+G1)/2, (H+3.5)/2), W, 0)); o.append(rbox('soleira', (.24, G1-G0, .02), (0, (G0+G1)/2, 0), tj2, 0)); r = random.Random(5)
        for s, y0 in ((1, G0), (-1, G1)):   # dentes de tijolo nas laterais
            for i in range(24): z = .08+i*.146; l = r.uniform(.1, .5) if i % 2 else r.uniform(.02, .22); o.append(rbox('tj', (.19, l+.1, .13), (0, y0+s*(l/2-.05), z), tj if r.random() < .6 else tj2, .012, 1))
        k = 26
        for i in range(k): h = r.uniform(.05, .45); o.append(rbox('tj', (.19, .26, h+.1), (0, G0+.14+(G1-G0-.28)*i/(k-1), 3.5-h/2+.05), tj if i % 2 else tj2, .012, 1))
        for i in range(26):
            s = r.choice((-1, 1)); y = (G0+r.uniform(-.1, .7)) if i % 2 else (G1-r.uniform(-.1, .7)); o.append(rbox('ent', (.26, .13, .12), (s*r.uniform(.15, .8), y, .06+.1*(r.random() < .3)), (tj, tj2, W)[i % 3], .015, 1, (r.uniform(-.3, .3), r.uniform(-.3, .3), r.uniform(0, 3))))
    return join(o, 'parede_quebrada' if broken else 'parede_ala')

ALL2 = dict(soprador=blower, bola=wreck, catapulta=cat_base, catapulta_braco=cat_arm, ventilador=fan, ventilador_helice=fan_blades, aspirador=vacuum, robo=robot, canhao=cannon, disco=ufo, foguete=rocket, rosquinhas=donuts, coroa=crown, parede_ala=lambda: wall(False), parede_quebrada=lambda: wall(True), sala_meio=lambda: room((), '#c98a5e', '#bd7d52', '#efe3cf', '#4d7a78', '#345655'), sala_fim=lambda: room((-1,), '#dfe6ea', '#a9d3cf', '#eaf0f4', '#6a5ca8', '#463c78'))

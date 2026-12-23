"""Cidade, sede da empresa, enfeites e objetos da abertura."""
import os
from props2 import *
FONT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'fontes', 'LilitaOne-Regular.ttf') if '__file__' in globals() else ''
def txt(s, size, depth, m, bevel=.02, off=0., res=3, space=1.):
    c = bpy.data.curves.new('t', 'FONT'); c.body = s; c.size = size; c.extrude = depth; c.bevel_depth = bevel; c.bevel_resolution = res; c.offset = off; c.align_x = 'CENTER'; c.align_y = 'CENTER'; c.resolution_u = 5; c.space_character = space
    c.font = bpy.data.fonts.load(FONT, check_existing=True)
    o = bpy.data.objects.new('t', c); bpy.context.scene.collection.objects.link(o); dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); bpy.data.objects.remove(o)
    r = bpy.data.objects.new('txt', me); bpy.context.scene.collection.objects.link(r); me.materials.clear(); me.materials.append(m); return r

def windows(faces, mats_, seed=1, lit=.12):
    """faces: [(centro, eixo_u, largura, altura_total, normal, colunas, linhas, larg_jan, alt_jan)] viram um único objeto de janelas."""
    r = random.Random(seed); vs, fs, mi = [], [], []
    for c, u, W, Ht, n, cols, rows, jw, jh in faces:
        c, u, n = Vector(c), Vector(u), Vector(n); z = V(0, 0, 1)
        for i in range(cols):
            for j in range(rows):
                p = c+u*((i+.5)/cols-.5)*W+z*((j+.5)/rows*Ht)+n*.06; b = len(vs)
                vs += [p-u*jw/2-z*jh/2, p+u*jw/2-z*jh/2, p+u*jw/2+z*jh/2, p-u*jw/2+z*jh/2]
                fs.append((b, b+1, b+2, b+3) if u.cross(z).dot(n) > 0 else (b+3, b+2, b+1, b)); q = r.random(); mi.append(2 if q < lit else (1 if q < .45 else 0))
    o = obj('jan', vs, fs, mats_[0], smooth=False)
    for m in mats_[1:]: o.data.materials.append(m)
    for p, i in zip(o.data.polygons, mi): p.material_index = i
    return o

def four(w, d, z0, h, cols, rows, jw, jh, cd=None):
    cd = cd or max(1, round(cols*d/w))
    return [((0, -d/2, z0), (1, 0, 0), w, h, (0, -1, 0), cols, rows, jw, jh), ((0, d/2, z0), (1, 0, 0), w, h, (0, 1, 0), cols, rows, jw, jh), ((w/2, 0, z0), (0, 1, 0), d, h, (1, 0, 0), cd, rows, jw, jh), ((-w/2, 0, z0), (0, 1, 0), d, h, (-1, 0, 0), cd, rows, jw, jh)]

def glassm(): return [mat('vjan', '#3e5f86', .18, .1), mat('vjan2', '#5d86b0', .18, .1), mat('vjan3', '#ffe2a0', .4, emit=.25)]

def building(style, c, seed):
    wall = mat('predio', c, .85); r = random.Random(seed); trim = mat('friso', '#dccdb2', .85); dk = mat('teto2', '#5d6473', .9); o = []; G = glassm()
    def box(w, d, h, z, m, x=0, y=0): o.append(rbox('b', (w, d, h), (x, y, z+h/2), m, 0))
    if style == 'faixa':
        w, d, h = 24, 20, 62; box(w, d, h, 0, wall); o.append(windows(four(w, d, 6, h-8, 7, 15, 2.9, 2.0), G, seed))
        for i in range(16): box(w+.7, d+.7, .5, 5.7+i*3.6, trim)
        box(w+1, d+1, 1.6, h-1, trim); top = h
    elif style == 'nervura':
        w, d, h = 20, 20, 88; box(w, d, h, 0, wall); o.append(windows(four(w, d, 7, h-10, 8, 22, 1.7, 2.7), G, seed))
        for i in range(9):
            for s in (1, -1): box(.5, .7, h-5, 5, trim, -w/2+i*w/8, s*(d/2+.2)); box(.7, .5, h-5, 5, trim, s*(w/2+.2), -d/2+i*d/8)
        box(w+1.6, d+1.6, 2, h-1, trim); box(w*.6, d*.6, 5, h, wall); top = h+5
    elif style == 'deco':
        z = 0; top = 0
        for w, h, cols, rows in ((26, 34, 8, 8), (20, 26, 6, 6), (13, 20, 4, 5)):
            box(w, w, h, z, wall); o.append(windows(four(w, w, z+(6 if z == 0 else 1), h-(8 if z == 0 else 3), cols, rows, 1.6, 2.7), G, seed+w)); box(w+.8, w+.8, .9, z+h-.5, trim); z += h
        o.append(lathe('ag', [(4.5, z), (3.6, z+3), (1.2, z+7), (.25, z+9), (.2, z+17), (.001, z+17)], (0, 0, 0), mat('cobre', '#5fae98', .6), 8)); top = None
    else:
        w, d, h = 26, 18, 38; box(w, d, h, 0, wall); o.append(windows(four(w, d, 6, h-8, 7, 8, 1.9, 2.2), G, seed, .2))
        for i in range(8):
            for j in range(7): 
                if (i+j) % 3 == 0:
                    for s in (1, -1): box(2.7, 1.2, .9, 5.9+i*3.75, trim, -w/2+(j+.5)*w/7, s*(d/2+.5))
        box(w+1, d+1, 1.2, h-.6, trim); top = h
    ww = 26 if style == 'deco' else w; dd = ww if style == 'deco' else d
    box(ww+.4, dd+.4, 4.6, .1, mat('loja', '#4b5468', .7)); box(ww+2, dd+2, .5, 4.6, mat('toldo', ('#e0533d', '#2f8f83', '#e0a52b', '#6a5ca8')[seed % 4], .7))
    o.append(windows(four(ww+.4, dd+.4, .6, 3.6, 6, 1, 3.0, 2.7), [mat('vitrine', '#ffd9a0', .3, emit=.3)]*1+[mat('vitrine2', '#8fc7e8', .2)]*2, seed))
    if top:
        box(5, 4, 2.6, top+.4, dk, -4, 3); box(3, 3, 1.6, top+.4, trim, 5, -3)
        if seed % 2:
            o.append(lathe('cx', [(.001, 3), (2.2, 3), (2.3, 6.4), (1.2, 7.6), (.001, 8)], (4, 4, top), M.wood2, 14))
            for a in range(4): o.append(tube('pe', [(4+1.5*math.cos(a*Q+.8), 4+1.5*math.sin(a*Q+.8), top), (4+1.5*math.cos(a*Q+.8), 4+1.5*math.sin(a*Q+.8), top+3)], .16, dk, 5, 0))
        else: o.append(tube('ant', [(-2, -3, top), (-2, -3, top+11)], .14, dk, 5, 0)); o.append(ball('l', (-2, -3, top+11), .4, M.red, 8, 6))
    return join(o, 'predio')

def hq(x0=-50.75, nome='sede'):
    """Sede: andares de baixo (topo em z=0), platibanda e letreiro virado para +Y (rua)."""
    c = mat('sede', '#c9803f', .85); tr = mat('friso', '#dccdb2', .85); red = mat('sedev', '#d8432f', .5, coat=.3); G = glassm(); o = []; x1 = 10.65; W = x1-x0; cx = (x0+x1)/2; D = 28.3
    o.append(rbox('c', (W, D, 44.7), (cx, 0, -22.65), c, 0))
    F = [((cx, D/2, -38), (1, 0, 0), W, 36, (0, 1, 0), 21, 9, 2.1, 2.5), ((x1, 0, -38), (0, 1, 0), D, 36, (1, 0, 0), 9, 9, 2.1, 2.5), ((x0, 0, -38), (0, 1, 0), D, 36, (-1, 0, 0), 9, 9, 2.1, 2.5)]
    o.append(windows(F, G, 9))
    for i in range(10): o.append(rbox('f', (W+.6, D+.6, .45), (cx, 0, -38.2+i*4), tr, 0))
    for i in range(8): o.append(rbox('n', (.8, .7, 38), (x0+i*W/7, D/2+.15, -19.6), tr, 0))
    o.append(rbox('laje', (W+1, D+1.2, .5), (cx, 0, -.36), tr, .1, 2)); o.append(rbox('loja', (W+.4, D+.4, 5.2), (cx, 0, -42.3), mat('loja', '#4b5468', .7), 0)); o.append(rbox('toldo', (14, 5, .5), (cx, D/2+2, -39.4), red, .1, 2)); o.append(rbox('porta', (8, .3, 4), (cx, D/2+.3, -42.8), mat('vitrine', '#ffd9a0', .3, emit=.3), 0))
    o.append(rbox('teto', (W+.8, D+.8, .5), (cx, 0, 5.05), tr, .1, 2)); o.append(rbox('plat', (W+.4, D+.4, 2.2), (cx, 0, 6.3), c, 0)); o.append(rbox('plat2', (W+1, D+1, .5), (cx, 0, 7.5), tr, .1, 2))
    o.append(rbox('parede', (.3, D, 5.1), (x1, 0, 2.4), c, 0)); o.append(rbox('parede', (.3, D, 5.1), (x0, 0, 2.4), c, 0))
    # letreiro
    for s in range(-3, 4): o.append(tube('sup', [(cx+s*4.6, D/2-2.5, 7.6), (cx+s*4.6, D/2-1.2, 13.5)], .18, M.dark, 6, 0))
    o.append(rbox('trav', (30, .3, .4), (cx, D/2-1.4, 9.2), M.dark, 0)); o.append(rbox('trav', (30, .3, .4), (cx, D/2-1.2, 12.2), M.dark, 0))
    t = txt('TCHAU S.A.', 6.2, .5, red, .1, 0, 2); t.data.transform(Matrix.Translation((cx, D/2-.6, 10.8)) @ Matrix.Rotation(math.pi, 4, 'Z') @ Matrix.Rotation(Q, 4, 'X')); o.append(t)
    f = txt('TCHAU S.A.', 6.2, .1, M.paper, .02, .12, 1); f.data.transform(Matrix.Translation((cx, D/2-1.05, 10.8)) @ Matrix.Rotation(math.pi, 4, 'Z') @ Matrix.Rotation(Q, 4, 'X')); o.append(f)
    for x, y in ((-42, 3), (-35, -5), (3, 4)): o.append(rbox('ar', (4, 3, 2), (x, y, 8.6), M.metal, .2, 2)); o.append(lathe('ve', [(.001, 9.6), (1.1, 9.6), (1.1, 9.9), (.001, 9.9)], (x, y, 0), M.dark, 14))
    return join(o, nome)

def facade():
    """Fachada fechada de uma ala ainda não aberta (20.2 m), virada para +Y."""
    c = mat('sede', '#c9803f', .85); tr = mat('friso', '#dccdb2', .85); o = [rbox('p', (20.2, .3, 5.1), (0, 0, 2.4), c, 0), windows([((0, .15, .3), (1, 0, 0), 20, 4.2, (0, 1, 0), 7, 1, 2.1, 2.9)], glassm(), 3)]
    for i in range(8): o.append(rbox('n', (.5, .5, 5.1), (-10.1+i*20.2/7, .1, 2.4), tr, 0))
    return join(o, 'fachada')

def tree():
    o = [loft('tr', [((0, 0, 0), .3, .3), ((0, 0, 1.4), .2, .2), ((.1, 0, 3), .14, .14)], M.wood2, n=7, sub=0)]
    for p, r_, k in (((0, 0, 4.4), 1.9, M.leaf), ((1.1, .4, 3.7), 1.25, M.leaf2), ((-1.0, -.5, 3.9), 1.35, M.leaf2), ((.1, -.9, 5.3), 1.2, M.leaf2)): o.append(ball('copa', p, (r_, r_, r_*.85), k, 10, 7))
    return join(o, 'arvore')

def car(c, taxi=False):
    m = mat('lataria', c, .3, coat=.5); g = mat('vjan', '#3e5f86', .18, .1); o = [rbox('b', (1.9, 4.4, .75), (0, 0, .75), m, .22, 3), rbox('c', (1.65, 2.3, .75), (0, .2, 1.4), g, .25, 3), rbox('t', (1.5, 1.9, .12), (0, .2, 1.78), m, .05, 2)]
    for x in (-.9, .9):
        for y in (-1.35, 1.35): o.append(xf(lathe('r', [(.001, -.14), (.38, -.14), (.38, .14), (.001, .14)], (0, 0, 0), M.black, 14), (x, y, .38), 0, Q))
        o.append(rbox('f', (.4, .1, .2), (x*.7, -2.2, .85), M.paper, .03, 1)); o.append(rbox('l', (.4, .1, .2), (x*.7, 2.2, .85), M.red, .03, 1))
    if taxi: o.append(rbox('tx', (.7, .3, .25), (0, .2, 1.95), M.paper, .05, 1))
    return join(o, 'carro')

def cloud():
    r = random.Random(8); m = mat('nuvem', '#ffffff', 1., emit=.35); o = []
    for i in range(11): t = i/10*2-1; s = (1-.6*abs(t))*r.uniform(5, 7.5); o.append(ball('n', (t*17+r.uniform(-1, 1), r.uniform(-3, 3), s*.45+r.uniform(-.6, .6)), (s*1.15, s, s*.72), m, 14, 9))
    return join(o, 'nuvem')

def phone():
    o = [loft('base', [((0, 0, 0), .15, .12, 4), ((0, 0, .015), .16, .13, 4), ((0, .02, .07), .12, .09, 4), ((0, .035, .11), .08, .05, 4)], M.red, n=20, up=(1, 0, 0))]
    o.append(xf(lathe('disco', [(.001, 0), (.062, 0), (.066, .008), (.05, .016), (.001, .016)], (0, 0, 0), M.paper, 26), (0, -.085, .075), .75))
    for i in range(9): a = i*.62+.4; o.append(xf(lathe('f', [(.001, .0), (.0085, .0), (.0085, .004), (.001, .004)], (math.cos(a)*.045, math.sin(a)*.045, .016), M.dark, 8), (0, -.085, .075), .75))
    return join(o, 'telefone')
def handset():
    o = [tube('cabo', [(-.12, 0, .0), (-.1, 0, .035), (0, 0, .05), (.1, 0, .035), (.12, 0, .0)], .019, M.red, 12)]
    for s in (1, -1): o.append(lathe('pt', [(.02, .015), (.036, .0), (.04, -.025), (.034, -.035), (.001, -.035)], (s*.12, 0, 0), M.red, 20))
    return join(o, 'fone')

def cake():
    o = [lathe('prato', [(.001, 0), (.2, 0), (.24, .015), (.22, .02), (.001, .02)], (0, 0, 0), M.paper, 32), lathe('massa', [(.001, .02), (.17, .02), (.18, .03), (.18, .15), (.17, .165), (.001, .17)], (0, 0, 0), mat('cob', '#ff6fa8', .5), 32)]
    o.append(lathe('ch', [(.175, .11), (.195, .13), (.19, .165), (.16, .185), (.001, .187)], (0, 0, 0), mat('cob', '#fff3dc', .4), 32))
    for i in range(8): a = i*math.pi/4; o.append(ball('mor', (math.cos(a)*.14, math.sin(a)*.14, .2), (.022, .022, .026), M.red, 10, 8))
    o.append(tube('vela', [(0, 0, .18), (0, 0, .29)], .01, M.blue, 8, 0)); o.append(ball('fogo', (0, 0, .315), (.012, .012, .024), mat('fogo', '#ffb02e', .5, emit=3), 8, 8))
    return join(o, 'bolo')

def sofa():
    k = mat('sofa', '#d9614a', .85); o = [rbox('a', (1.9, .8, .22), (0, 0, .3), k, .08, 4), rbox('e', (1.9, .24, .62), (0, .32, .62), k, .1, 5)]
    for s in (1, -1): o.append(rbox('b', (.24, .82, .42), (s*.92, 0, .5), k, .1, 5)); o.append(rbox('al', (.8, .62, .16), (s*.41, -.05, .47), mat('sofa2', '#e87a60', .85), .06, 4)); [o.append(rbox('p', (.07, .07, .2), (s*.8, y, .1), M.wood2, .01, 1)) for y in (.3, -.3)]
    return join(o, 'sofa')

def shoe():
    sh = mat('sapato', '#8a3a1c', .22, coat=.7); o = [loft('s', [((0, .46, .2), .1, .1, 2.4), ((0, .42, .22), .17, .2, 2.4), ((0, .2, .26), .19, .26, 2.4), ((0, -.05, .2), .19, .19, 2.4), ((0, -.35, .15), .22, .13, 2.4), ((0, -.6, .12), .18, .09, 2.3), ((0, -.68, .11), .07, .05)], sh, n=24, up=(1, 0, 0))]
    o.append(loft('sola', [((0, .5, .0), .13, .04, 3), ((0, .2, -.0), .2, .04, 3), ((0, -.3, .0), .235, .04, 3), ((0, -.68, .0), .14, .04, 3)], M.black, n=18, up=(1, 0, 0))); o.append(rbox('salto', (.34, .3, .1), (0, .36, -.05), M.black, .03, 3)); o.append(tube('gola', [(math.cos(a)*.13, .24+math.sin(a)*.19, .44+.03*math.sin(a)) for a in [i*math.pi/6 for i in range(13)]], .035, mat('sap2', '#5a2413', .4), 8))
    for i in range(4): o.append(tube('cad', [(-.1, .0-i*.08, .39-i*.03), (0, .0-i*.08, .425-i*.032), (.1, .0-i*.08, .39-i*.03)], .018, M.paper, 6))
    return join(o, 'ic_sapato')
def badge():
    o = [rbox('c', (.62, .05, .82), (0, 0, .42), M.paper, .05, 4), rbox('t', (.62, .055, .2), (0, 0, .74), M.blue, .04, 3), rbox('f', (.3, .06, .3), (0, -.01, .44), mat('foto', '#8fd0a6', .5), .03, 2), ball('cab', (0, -.05, .49), (.075, .03, .085), mat('pelei', '#f0b48c', .6), 16, 10), ball('cor', (0, -.04, .36), (.12, .03, .07), M.red, 16, 10)]
    for i, w in enumerate((.42, .3)): o.append(rbox('l', (w, .06, .045), (0, -.005, .2-i*.08), M.dark, .01, 1))
    o.append(tube('fita', [(-.04, 0, .84), (-.3, .05, 1.15), (-.2, .1, 1.35), (.2, .1, 1.35), (.3, .05, 1.15), (.04, 0, .84)], .035, M.red, 8)); o.append(rbox('g', (.14, .08, .1), (0, 0, .86), M.metal, .02, 2)); return join(o, 'ic_cracha')
def coins():
    o = []
    for x, y, n in ((-.3, .05, 4), (.22, .12, 7), (-.02, -.32, 2)):
        for i in range(n): o.append(lathe('m', [(.001, 0), (.2, 0), (.225, .015), (.225, .055), (.2, .07), (.17, .06), (.001, .06)], (x+.012*(i % 3-1), y, i*.075), M.gold, 32))
    return join(o, 'ic_moedas')
def coin():
    o = [lathe('m', [(.001, -.05), (.42, -.05), (.5, -.03), (.5, .03), (.42, .05), (.38, .025), (.001, .025)], (0, 0, 0), M.gold, 44)]; t = txt('$', .72, .03, mat('ouro2', '#b9801c', .3, .8), .012); t.data.transform(Matrix.Translation((0, 0, .03))); o.append(t); o = [xf(x, (0, 0, .5), Q) for x in o]; return join(o, 'ic_moeda')
def megaphone():
    o = [xf(lathe('m', [(.12, -.35), (.16, -.33), (.17, -.1), (.2, .1), (.46, .55), (.5, .57), (.5, .6), (.44, .58), (.15, .1), (.001, .1)], (0, 0, 0), M.red, 36), (0, 0, .5), Q), xf(lathe('b', [(.45, .53), (.52, .56), (.52, .62), (.45, .62)], (0, 0, 0), M.paper, 36), (0, 0, .5), Q), xf(lathe('t', [(.001, -.42), (.17, -.42), (.19, -.36), (.17, -.28), (.001, -.28)], (0, 0, 0), M.dark, 28), (0, 0, .5), Q)]
    o.append(tube('c', [(0, .12, .36), (0, .15, .2), (0, .17, .02)], .055, M.dark, 10)); return join(o, 'ic_megafone')
def briefcase():
    c = mat('couro2', '#8a4f2a', .45, coat=.3); o = [rbox('m', (1.0, .3, .68), (0, 0, .36), c, .07, 5), rbox('f', (1.02, .32, .05), (0, 0, .5), mat('couro3', '#5f3318', .5), .01, 2), tube('a', [(-.17, 0, .7), (-.16, 0, .84), (0, 0, .87), (.16, 0, .84), (.17, 0, .7)], .035, M.dark, 10)]
    for s in (1, -1): o.append(rbox('fe', (.13, .06, .13), (s*.27, -.15, .5), M.gold, .02, 2))
    return join(o, 'ic_maleta')
def hammer():
    o = [tube('c', [(0, 0, -.1), (0, 0, .55), (0, 0, 1.2)], .055, M.wood, 12), xf(rbox('m', (.36, .8, .36), (0, 0, 0), mat('ferro', '#3a4054', .28, .7, coat=.3), .06, 4), (0, 0, 1.22))]
    for s in (1, -1): o.append(rbox('f', (.42, .1, .42), (0, s*.38, 1.22), M.yellow, .03, 3))
    o.append(tube('g', [(0, 0, -.12), (0, 0, .25)], .07, M.red, 12)); return xf(join(o, 'ic_marreta'), (0, 0, 0), 0, .5, -.9)
def dynamite():
    o = []
    for i in range(7): a = i*math.pi/3; r_ = 0 if i == 6 else .19; o.append(lathe('d', [(.001, 0), (.085, 0), (.095, .02), (.095, .72), (.085, .74), (.001, .74)], (math.cos(a)*r_, math.sin(a)*r_, 0), M.red, 18))
    for z in (.18, .54): o.append(lathe('fx', [(.28, z-.05), (.3, z-.05), (.3, z+.05), (.28, z+.05)], (0, 0, 0), M.dark, 30))
    o.append(tube('p', [(0, 0, .72), (.02, 0, .9), (.12, 0, 1.0), (.2, 0, 1.1)], .02, M.paper, 8)); o.append(ball('f', (.21, 0, 1.13), .07, mat('fogo', '#ffb02e', .5, emit=3), 10, 8)); return join(o, 'ic_dinamite')
def trophy():
    o = [rbox('b', (.5, .5, .2), (0, 0, .1), M.wood2, .03, 3), lathe('t', [(.001, .2), (.17, .2), (.18, .24), (.06, .3), (.05, .48), (.12, .54), (.3, .72), (.36, .95), (.37, 1.15), (.33, 1.15), (.3, .95), (.001, .7)], (0, 0, 0), M.gold, 36)]
    for s in (1, -1): o.append(tube('a', [(s*.33, 0, 1.08), (s*.52, 0, 1.06), (s*.52, 0, .85), (s*.3, 0, .72)], .035, M.gold, 10))
    t = txt('1', .32, .02, M.red, .01); o.append(xf(t, (0, -.37, .95), Q)); return join(o, 'ic_trofeu')
def bigbutton():
    o = [rbox('b', (1.1, 1.1, .28), (0, 0, .14), M.dark, .08, 5), lathe('a', [(.001, .28), (.46, .28), (.47, .34), (.4, .36), (.001, .36)], (0, 0, 0), M.yellow, 40), lathe('v', [(.36, .34), (.37, .46), (.33, .56), (.2, .61), (.001, .62)], (0, 0, 0), M.red, 40)]; return join(o, 'ic_botao')

ALL3 = dict(predio_a=lambda: building('faixa', '#e8b48a', 1), predio_b=lambda: building('faixa', '#8fb7c9', 2), predio_c=lambda: building('nervura', '#c9a0b4', 3), predio_d=lambda: building('nervura', '#7f9fc4', 4), predio_e=lambda: building('deco', '#e6c9a0', 5), predio_f=lambda: building('deco', '#a9b89a', 6), predio_g=lambda: building('tijolo', '#c8694c', 7), predio_h=lambda: building('tijolo', '#d9a04e', 8),
    filial=lambda: building('faixa', '#e84a4f', 9), sede=hq, sede_lua=lambda: hq(-70.95, 'sede_lua'), fachada=facade, arvore=tree, carro_a=lambda: car('#e0453a'), carro_b=lambda: car('#f2b92e', True), carro_c=lambda: car('#4f8fd8'), nuvem=cloud, telefone=phone, fone=handset, bolo=cake, sofa=sofa)
ICONS = dict(kick=shoe, hire=badge, pay=coins, area=megaphone, batch=briefcase, wing1=hammer, wing2=dynamite, combo=trophy, final=bigbutton, moeda=coin, belt=belt, blower=blower, glove=glove, ball=wreck, meeting=donuts, gold=crown, robot=robot, cannon=cannon, ufo=ufo, rocket=rocket, vacuum=vacuum, catapult=lambda: join([cat_base(), xf(cat_arm(), (0, 0, 1.6), -.4)], 'c'), fan=lambda: join([fan(), xf(fan_blades(), (0, 0, 1.7))], 'v'), branch=lambda: building('faixa', '#e84a4f', 9))

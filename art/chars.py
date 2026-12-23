"""Funcionários e chefe: malha única por personagem, com esqueleto."""
from lib import *

SKINS = {'dev': '#e6ac86', 'claro': '#f0b48c', 'medio': '#c98a5b', 'escuro': '#7d4a2d', 'rosado': '#f2a98c'}

def build(name, skin='claro', w=1., belly=0., leg=0., top='shirt', c_top='#4d8fd1', c_leg='#2d3552', c_tie='#d1343f',
          c_shirt='#f5f1e6', c_shoe='#3a2218', hair='messy', c_hair='#3b2417', brow='worry', mouth='worry', glasses=None,
          stache=None, badge=True, skirt=False, lashes=False, head=1., lid=.35, sleeves='long', extras=()):
    dv = name == 'dev'; fino = dv or name.startswith('chefe')   # chefes: malhas fundidas, com formas contínuas
    parts = []   # (objeto, função de peso)
    sk = mat('pele', SKINS[skin], .5, sss=.12)
    skd = mat('pele2', {'dev': '#cf906c', 'claro': '#dd9170', 'medio': '#ad6b43', 'escuro': '#643620', 'rosado': '#e58270'}[skin], .5, sss=.1)
    mt = mat('tecido', c_top, .82); ml = mat('calca', c_leg, .85); ms = mat('camisa', c_shirt, .8)
    mh = mat('cabelo', c_hair, .45 if not dv else .52); mshoe = mat('sapato', c_shoe, .25, coat=.5); dark = mat('preto', '#17151c', .4)
    gold = mat('ouro', '#e8b13a', .22, 1.); white = mat('branco', '#fbfaf5', .25)
    dz = leg
    def add(o, *b): parts.append((o, b)); return o
    Z = lambda z: z + dz
    B = belly; fontes_braco = {}
    suit = top == 'suit'
    # ---- pernas e sapatos
    for s, S in ((1, 'L'), (-1, 'R')):
        x = s*.092*w; lt = 'leg'+S; ls = 'shin'+S
        hz = Z(.60)
        if skirt:
            add(loft('perna', [((x, 0, hz-.05), .066, .066), ((x, 0, hz*.55), .058, .06), ((x, .008, hz*.4), .056, .062), ((x, 0, .16), .038, .042), ((x, 0, .07), .038, .044)], mat('meia', '#3a3140', .6)), 'leg', S)
        else:
            k = hz*.52
            add(loft('perna', [((x*.95, 0, hz), .098*w, .108+B*.25), ((x, 0, hz-.1), .095*w, .105+B*.2), ((x*1.03, -.006, k+.05), .08, .086), ((x*1.05, -.006, k-.04), .078, .083),
                               ((x*1.08, 0, .17), .078, .085), ((x*1.09, 0, .105), .083, .092), ((x*1.09, 0, .088), .08, .089), ((x*1.09, 0, .092), .06, .068)], ml), 'leg', S)
        fx = x*1.1
        add(loft('sapato', [((fx, .088, .058), .03, .03, 2.4), ((fx, .078, .066), .05, .048, 2.4), ((fx, .02, .074), .056, .056, 2.4), ((fx, -.05, .064), .06, .046, 2.4),
                            ((fx*1.03, -.12, .054), .064, .036, 2.4), ((fx*1.04, -.165, .048), .05, .028, 2.3), ((fx*1.04, -.182, .046), .025, .016)], mshoe, up=(1, 0, 0)), 'shin', S)
        add(loft('sola', [((fx, .092, .013), .042, .013, 3), ((fx, .03, .013), .06, .013, 3), ((fx, -.05, .013), .062, .013, 3), ((fx*1.03, -.13, .013), .068, .013, 3), ((fx*1.04, -.185, .013), .046, .013, 3)], dark, up=(1, 0, 0)), 'shin', S)
    # ---- quadril
    if skirt:
        add(loft('saia', [((0, 0, Z(.67)), .155*w, .125), ((0, 0, Z(.60)), .19*w, .15), ((0, 0, Z(.48)), .2*w, .158), ((0, 0, Z(.36)), .178*w, .146), ((0, 0, Z(.348)), .17*w, .138), ((0, 0, Z(.353)), .12*w, .1)], ml, n=16), 'hips')
    else:
        add(loft('quadril', [((0, 0, Z(.50)), .08*w, .08), ((0, 0, Z(.53)), .16*w, .115+B*.3), ((0, -B*.2, Z(.60)), .19*w, .138+B*.6), ((0, -B*.3, Z(.67)), .185*w, .138+B*.7)], ml, n=16), 'hips')
    if fino and not skirt:
        for s, S in ((1, 'L'), (-1, 'R')):   # dobras do pano no joelho e na barra
            for z, r_, a in ((Z(.60)*.55, .079, .5), (Z(.60)*.48, .077, -.6), (.135, .081, .5)):
                add(loft('dobra', [((s*.098*w+math.cos(t)*r_, math.sin(t)*r_*1.07-.004, z+math.sin(t+a)*.022), .0085*(.35+.65*abs(math.cos(t*.5+a))), .007) for t in [i*math.pi/5 for i in range(11)]], ml, n=6, sub=0), 'leg', S)
    # ---- tronco
    hem = Z(.50 if suit else .645)
    r = []
    if suit:
        r += [((0, 0, hem+.03), .17*w, .12), ((0, -B*.2, hem), .206*w, .155+B*.7), ((0, -B*.25, hem+.012), .214*w, .163+B*.75), ((0, -B*.3, Z(.6)), .208*w, .16+B*.85)]
    else:
        r += [((0, -B*.3, hem), .15*w, .11+B*.6), ((0, -B*.35, hem+.005), .186*w, .14+B*.8), ((0, -B*.4, hem+.03), .196*w, .15+B*.9)]
    r += [((0, -B*.45, Z(.75)), (.186+B*.35)*w, .146+B), ((0, -B*.35, Z(.86)), (.193+B*.2)*w, .145+B*.8), ((0, -B*.1, Z(.96)), .208*w, .142+B*.35), ((0, .002, Z(1.03)), .212*w, .13+B*.1),
          ((0, .006, Z(1.085)), .175*w, .108), ((0, .008, Z(1.125)), .1, .085), ((0, .008, Z(1.14)), .07, .07)]
    torso = add(loft('tronco', r, mt, n=16), 'spine')
    if fino:
        # ombreiras, peitoral e barriga por baixo do paletó, para o tronco não ser um tubo
        for s in (1, -1):
            add(ball('ombro', (s*.158*w, .006, Z(1.035)), (.082*w, .092, .062), mt, 18, 12), 'spine')
            add(ball('peito', (s*.078*w, -.062-B*.2, Z(.955)), (.105*w, .088+B*.3, .1), mt, 18, 12), 'spine')
            add(ball('costas', (s*.075*w, .062, Z(.95)), (.1*w, .08, .12), mt, 18, 12), 'spine')
        add(ball('barriga', (0, -.045-B*.75, Z(.735)), (.175*w, .115+B*.5, .13), mt, 22, 14), 'spine')
        for z, k in (((.80, .008), (.835, .006)) if suit else ()):   # pregas que saem do botão
            for s in (1, -1): add(loft('prega', [(Surf(torso).front(s*x*w, Z(z+dz_), -.002), .008*q, k*q) for x, dz_, q in ((.03, -.03, .5), (.08, -.01, 1), (.13, .02, .9), (.17, .055, .3))], mt, n=6, sub=0), 'spine')
        TS = Surf(fundir([o for o, b in parts if b == ('spine',)], 'mede', mt, .009, 7, 9000)); bpy.data.objects.remove(bpy.data.objects['mede'])
    else: TS = Surf(torso)
    if dv: VS = colete(add, r, w, Z, c_leg, gold)
    add(loft('pescoco', [((0, .005, Z(1.08)), .066, .066), ((0, .0, Z(1.15)), .06 if not dv else .068, .062 if not dv else .07), ((0, 0, Z(1.24)), .062 if not dv else .092, .064 if not dv else .092)], sk), 'head')
    if not suit and not skirt:
        add(loft('cinto', [((0, -B*.32, Z(.628)), .185*w, .14+B*.75), ((0, -B*.33, Z(.63)), .197*w, .152+B*.86), ((0, -B*.35, Z(.662)), .199*w, .154+B*.9), ((0, -B*.35, Z(.664)), .185*w, .14+B*.8)], mat('couro', '#4a2c1c', .4), n=16), 'spine')
        q = Surf(parts[-1][0]).front(0, Z(.646), .004)
        add(rbox('fivela', (.05, .014, .038), q, gold, .006), 'spine')
    # ---- gola, gravata, lapelas
    zt = Z(1.105)
    if suit:
        add(patch('peito', TS, [(-.066, zt+.028), (-.05, Z(1.0)), (-.004, Z(.80))], [(.066, zt+.028), (.05, Z(1.0)), (.004, Z(.80))], ms, .003, .002, nu=6), 'spine')
        for s in (1, -1):
            add(patch('lapela', TS, [(s*.05, zt), (s*.045, Z(1.0)), (s*.002, Z(.79))], [(s*.098, zt-.02), (s*.122, Z(.985)), (s*.022, Z(.775))], mat('lapela', shade(c_top, .72), .6), .016, .006), 'spine')
            add(patch('bolso', TS, [(s*.085*w, Z(.655)), (s*.085*w, Z(.625))], [(s*.165*w, Z(.66)), (s*.165*w, Z(.63))], mat('lapela', shade(c_top, .72), .6), .008, .003), 'spine')
        for z in (.755, .685):
            p = TS.front(.004, Z(z), .004); add(ball('botao', p, (.015, .009, .015), gold if 'rich' in extras else dark, 10, 6), 'spine')
        if fino:
            dk = mat('vinco', shade(c_top, .55), .8)
            sm = lambda P_, r=.0032: add(loft('costura', [(TS.front(x*w, Z(z), .0025), r, r*.7) for x, z in P_], dk, n=6, sub=0), 'spine')
            sm([(.012, .775), (.016, .72), (.016, .66), (.012, .60), (-.008, .56), (-.05, .525)], .0045)   # abertura do paletó, arredondada embaixo
            for s in (1, -1): sm([(s*.142, 1.0), (s*.128, .92), (s*.122, .82), (s*.13, .70)])               # recortes
            add(patch('bolso2', TS, [(.098, Z(.99)), (.1, Z(.968))], [(.165, Z(1.0)), (.163, Z(.978))], mat('lapela', shade(c_top, .72), .6), .008, .003), 'spine')
        add(patch('lenco', TS, [(.105, Z(.985)), (.107, Z(.945))], [(.158, Z(1.0)), (.15, Z(.95))], mat('lenco', c_tie or '#f2c14e', .5), .012, .006), 'spine')
    else:
        if top != 'polo':
            add(patch('carcela', TS, [(-.017, zt-.02), (-.017, Z(.67))], [(.017, zt-.02), (.017, Z(.67))], mt, .005, .002, nu=2, nv=8), 'spine')
        if 'suspenders' not in extras and not suit and not dv:
            add(patch('bolso', TS, [(-.12*w, Z(.985)), (-.115*w, Z(.90))], [(-.055*w, Z(.985)), (-.06*w, Z(.90))], mt, .007, .003), 'spine')
            for i, c in enumerate(('#2f6fde', '#d1343f')):
                p = TS.front(-.1*w+i*.02, Z(.985), .009); add(tube('caneta', [p+V(0, 0, -.03), p+V(0, 0, .02), p+V(0, 0, .035)], .006, mat('caneta', c, .3), 6), 'spine')
    if c_tie:
        mtie = mat('gravata', c_tie, .45); end = .80 if suit else .845 if dv else .70
        add(patch('gravata', TS, [(-.014, zt-.035), (-.027, Z(.95)), (-.034 if not dv else -.029, Z(end+.05)), (-.002, Z(end))], [(.014, zt-.035), (.027, Z(.95)), (.034 if not dv else .029, Z(end+.05)), (.002, Z(end))], mtie, .013, .008 if not dv else .003), 'spine')
        k = TS.front(0, zt-.022, .016)
        add(loft('no', [(k+V(0, -.002, .026), .022, .014, 2.6), (k, .024, .018, 2.6), (k+V(0, -.002, -.026), .013, .012, 2.6)], mtie, n=8), 'spine')
    mg = ms if suit else mt
    add(loft('colarinho', [((0, .006, Z(1.09)), .078, .078), ((0, .006, Z(1.135)), .071, .072), ((0, .006, Z(1.15)), .067, .068), ((0, .006, Z(1.14)), .05, .05)], mg), 'spine')
    for s in (1, -1):   # gola em duas pontas
        pts = []
        for i in range(7):
            a = -math.pi/2 + s*(.12 + i/6*(math.pi-.12)); rr = .078
            pts.append((V(math.cos(a)*rr, .006+math.sin(a)*rr, Z(1.128)+.018*(i/6)), .011, .026 if i else .02))
        add(loft('gola', pts, mg, n=8, up=(1, 0, 0)), 'spine')
        add(patch('ponta', TS, [(s*.012, zt+.008), (s*.045, zt-.05)], [(s*.075, zt+.008), (s*.082, zt-.028)], mg, .014, .012, sub=1), 'spine')
    # ---- braços
    for s, S in ((1, 'L'), (-1, 'R')):
        A, E, W = V(s*(.168*w), .004, Z(1.022)), V(s*(.165*w+.155), .012, Z(.895)), V(s*(.165*w+.285), -.012, Z(.745))
        L = lambda a, b, t: a.lerp(b, t)
        k = 1.08 if suit else 1.
        if sleeves == 'long':
            add(loft('manga', [(L(A, E, -.3), .02, .03), (L(A, E, -.2), .046*k, .056*k), (L(A, E, .02), .067*k, .076*k), (L(A, E, .45), .066*k, .07*k), (L(A, E, .88), .057*k, .06*k), (L(E, W, .1), .056*k, .058*k), (L(E, W, .6), .052*k, .053*k), (L(E, W, .88), .05*k, .05*k), (L(E, W, .93), .046*k, .046*k), (L(E, W, .9), .03, .03)], mt), 'arm', S)
            add(loft('punho', [(L(E, W, .84), .035, .035), (L(E, W, .86), .05, .05), (L(E, W, .99), .051, .051), (L(E, W, 1.01), .045, .045), (L(E, W, .97), .03, .03)], ms if suit else mt), 'arm', S)
        elif dv:
            add(loft('manga', [(L(A, E, -.3), .02, .03), (L(A, E, -.2), .05, .06), (L(A, E, .02), .073, .08), (L(A, E, .45), .072, .075), (L(A, E, .8), .066, .068), (L(A, E, .98), .063, .065), (L(A, E, .9), .04, .04)], mt), 'arm', S)
            for q0, q1, rr in ((.76, .99, .072), (.84, 1.05, .076)):   # manga dobrada em duas voltas
                add(loft('dobrado', [(L(A, E, q0), rr*.8, rr*.82), (L(A, E, q0+.015), rr, rr*1.02), (L(A, E, (q0+q1)/2), rr*1.03, rr*1.05), (L(A, E, q1-.015), rr, rr*1.02), (L(A, E, q1), rr*.8, rr*.82)], ms), 'arm', S)
            add(loft('braco', [(L(A, E, .6), .05, .052), (L(A, E, .95), .05, .052), (L(E, W, .22), .055, .056), (L(E, W, .5), .05, .05), (L(E, W, .82), .039, .041), (L(E, W, 1.05), .034, .04)], sk), 'arm', S)
        else:
            add(loft('manga', [(L(A, E, -.3), .02, .03), (L(A, E, -.2), .046, .056), (L(A, E, .02), .067, .076), (L(A, E, .45), .07, .073), (L(A, E, .82), .069, .071), (L(A, E, .87), .064, .066), (L(A, E, .8), .04, .04)], mt), 'arm', S)
            add(loft('braco', [(L(A, E, .6), .046, .048), (L(A, E, .95), .045, .047), (L(E, W, .2), .046, .047), (L(E, W, .8), .036, .036), (L(E, W, 1.05), .035, .035)], sk), 'arm', S)
        if ('rich' in extras and s == 1) or ('watch' in extras and s == 1):
            d = (W-E).normalized(); c = L(E, W, .985) if sleeves == 'long' else L(E, W, .9); rr = .056 if sleeves == 'long' else .04
            mw = gold if 'rich' in extras else dark
            add(loft('relogio', [(c-d*.012, rr*.9, rr*.9), (c-d*.01, rr, rr), (c+d*.01, rr, rr), (c+d*.012, rr*.9, rr*.9)], mw), 'arm', S)
        # mão: palma, 4 dedos curvados e polegar
        d = (W-E).normalized(); f = V(0, -1, 0); f = (f-d*f.dot(d)).normalized(); nrm = d.cross(f)*s   # f: para onde aponta o polegar
        inn = V(-s, 0, -.4); inn = (inn - d*inn.dot(d)).normalized()
        add(loft('palma', [(W-d*.01, .03, .032), (W+d*.018, .032, .042), (W+d*.055, .029, .05), (W+d*.085, .024, .046), (W+d*.096, .014, .034)], sk, up=inn), 'hand', S)
        for i in range(4):
            q = W + d*.08 + f*(.034-.0225*i); ln = [.052, .06, .056, .043][i]
            add(loft('dedo', [(q, .0135, .0135), (q+d*ln*.5+inn*.004, .0145, .0145), (q+d*ln*.9+inn*.017, .0135, .0135), (q+d*ln*1.12+inn*.028, .008, .008)], sk, n=8), 'hand', S)
        if dv:
            fontes_braco[S] = (A, E, W, d, f, inn)
            if s < 0: q = W + d*.08 + f*(.034-.0225*2); add(loft('alianca', [(q+d*.02, .0155, .0155), (q+d*.021, .0159, .0159), (q+d*.026, .0159, .0159), (q+d*.027, .0155, .0155)], mat('prata', '#dfe5ee', .15, 1.), n=14), 'hand', S)
        q = W + d*.025 + f*.03
        add(loft('polegar', [(q, .016, .016), (q+f*.028+d*.022+inn*.008, .0165, .0165), (q+f*.038+d*.05+inn*.014, .0145, .0145), (q+f*.038+d*.064+inn*.016, .008, .008)], sk, n=8), 'hand', S)
    # ---- crachá
    if badge:
        ml_ = mat('cordao', '#f2a71b', .6)
        for s in (1, -1):
            pts = [TS.front(s*x, Z(z), .012) for x, z in ((.075, 1.085), (.07, 1.04), (.055, .98), (.03, .91), (.008, .865))]
            add(loft('cordao', [(p, .007, .003) for p in pts], ml_, n=6), 'spine')
        p = TS.front(0, Z(.82), .03)
        add(rbox('cracha', (.075, .008, .095), p, white, .008), 'spine'); add(rbox('foto', (.034, .004, .036), p+V(0, -.005, .012), mat('foto', '#7fb7e8', .5), .003), 'spine')
        add(rbox('linha', (.05, .004, .008), p+V(0, -.005, -.02), dark, .002), 'spine'); add(rbox('tarja', (.075, .004, .014), p+V(0, -.0035, .04), mat('tarja', '#d1343f', .5), .002), 'spine')
    # ---- cabeça
    H = V(0, -.012, Z(1.405)); h = head
    HR = [(-.2, .07, .075, -.01), (-.188, .118, .125, -.012), (-.14, .172, .178, -.008), (-.07, .2, .2, 0), (.01, .208, .208, .004), (.09, .203, .208, .008), (.16, .172, .182, .012), (.205, .115, .125, .014), (.222, .05, .055, .014)]
    if dv: HR = [(z*1.07, rx*.95, ry*.98, y) for z, rx, ry, y in HR]
    hd = add(loft('cabeca', [(H+V(0, y, z)*h, rx*h*(1+B*.35 if z < 0 else 1), ry*h, 2.25) for z, rx, ry, y in HR], sk, n=16), 'head')
    if fino:   # rosto esculpido: maxilar, queixo, bochechas, testa e têmporas numa malha só
        fem = lashes; gordo = 1+B*3
        add(ball('maxilar', H+V(0, -.028, -.115)*h, V((.158 if fem else .172 if dv else .186)*gordo**.5, .172, .098)*h, sk, 24, 16), 'head')
        add(ball('queixo', H+V(0, -.158, -.158)*h, V(.07 if fem else .088, .055, .045)*h, sk, 18, 12), 'head')
        for s in (1, -1):
            add(ball('bochecha_', H+(V(s*.088, -.112, -.06) if dv else V(s*.118, -.118, -.062))*h, V(.078, .07, .064)*h*(1 if fem or dv else 1.08), sk, 18, 12), 'head')
            if not dv: add(ball('testa_', H+V(s*.074, -.166, .098)*h, V(.082, .042 if not dv else .03, .032 if not dv else .026)*h, sk, 16, 10, Matrix.Rotation(-s*.22, 3, 'Y')), 'head')
        if B > .05: add(loft('papada', [(H+V(math.sin(a)*.128, -math.cos(a)*.135-.005, -.2+.022*abs(math.sin(a)))*h, .034*h, .03*h) for a in [-1.5+i*.3 for i in range(11)]], sk, n=10), 'head')
    HS = Surf(hd) if not fino else None; hz = H.z
    if fino: HS = Surf(fundir([o for o, b in parts if b == ('head',)], 'mede', sk, .008, 7, 9000)); bpy.data.objects.remove(bpy.data.objects['mede'])
    F = lambda x, z, off=0: HS.front(x*h, hz+z*h, off)
    for s in (1, -1):   # orelhas
        c = H+V(s*.205*h, .015, -.012*h)
        add(ball('orelha', c, (.026, .038, .054), sk, 12, 8, Matrix.Rotation(s*.35, 3, 'Z')), 'head'); add(ball('orelha2', c+V(s*.013, -.014, 0), (.018, .022, .034), skd, 10, 6, Matrix.Rotation(s*.35, 3, 'Z')), 'head')
    nb = 1.25 if 'nose' in extras else 1.
    if fino:   # nariz com ponte, ponta e narinas
        ng = .8 if lashes else 1.
        a_, b_ = F(0, .055, -.012), F(0, -.03, .02*ng)
        add(loft('nariz', [(a_, .017*ng, .016), (a_.lerp(b_, .5)+V(0, -.006, 0), .023*ng, .022), (b_, (.042 if dv else .038)*ng, .036*ng), (b_+V(0, .004, -.02), .026*ng, .024*ng)], sk, n=14), 'head')
        for s in (1, -1): add(ball('narina', b_+V(s*(.037 if dv else .032)*ng, .016, -.008), (.021*ng, .023, .018), sk, 12, 8), 'head')
    else: add(ball('nariz', F(0, -.032, .012), (.034*nb, .036*nb, .03*nb), skd if skin in ('rosado',) else sk, 14, 10), 'head')
    iris = mat('iris', {'claro': '#4a7fb5', 'rosado': '#5a7d4a'}.get(skin, '#5b3418'), .15); er = (.05 if dv else .056)*h; ez = .98 if dv else 1.12
    if dv: iris = mat('iris', '#3b2113', .12)
    for s in (1, -1):   # olhos com pálpebras
        c = F(s*.078, .03, -.022); n = V(s*.12, -1, 0).normalized(); R = n.to_track_quat('-Y', 'Z').to_matrix()
        eye = add(ball('olho', c, (er, er*.86, er*ez), white, 20, 14, R), 'head')
        look = (n + V(-s*.17, 0, -.02)).normalized(); ER = Surf(eye)
        def spot(rad, off, dx=0, dzz=0, mm=None):
            t = look.cross(V(0, 0, 1)).normalized(); u = t.cross(look)*-1; u = V(0, 0, 1); vs = []; fs = []
            for ring in range(1, 4):
                for k in range(18):
                    a = 2*math.pi*k/18; q = rad*ring/3
                    vs.append(ER.out(c, look*er+t*(dx+math.cos(a)*q)+u*(dzz+math.sin(a)*q), off))
            vs.append(ER.out(c, look*er+t*dx+u*dzz, off)); ce = len(vs)-1
            for k in range(18):
                k2 = (k+1) % 18; fs.append((ce, k, k2)); fs += [(k+r_*18, k+18+r_*18, k2+18+r_*18, k2+r_*18) for r_ in range(2)]
            o = obj('iris', vs, fs, mm)
            fl = [p for p in o.data.polygons if p.normal.dot(look) < 0]
            for p in fl: p.flip()
            add(o, 'head')
        spot(er*.55, .0012, mm=iris); spot(er*.34, .0024, mm=dark); spot(er*.15, .0036, -er*.2*1, er*.24, white)
        def shell(lo, hi, m_, tilt):   # calota de pálpebra
            vs, fs = [], []; nu, nv = 14, 5
            for j in range(nv+1):
                e = lo+(hi-lo)*j/nv
                for i in range(nu+1):
                    a = -1.75+3.5*i/nu; t = tilt*math.sin(a)*s
                    dd = V(math.sin(a)*math.cos(e+t), -math.cos(a)*math.cos(e+t), math.sin(e+t))
                    g = 1.075 if 0 < j < nv else 1.05
                    vs.append(c + R @ V(dd.x*er*g, dd.y*er*.86*g, dd.z*er*ez*g))
            for j in range(nv):
                for i in range(nu): a = j*(nu+1)+i; fs.append((a, a+1, a+nu+2, a+nu+1))
            o = obj('palpebra', vs, fs, m_); so = o.modifiers.new('s', 'SOLIDIFY'); so.thickness = .006; so.offset = 0; apply_mods(o); add(fix_normals(subd(o, 0)), 'head')
        tl = {'worry': .28, 'angry': -.32}.get(brow, .08)
        shell(math.pi/2*(1-lid*1.55), math.pi/2, skd, -tl)
        shell(-math.pi/2, -math.pi/2*(.62), skd, 0)
        if lashes:
            for i, a in enumerate((.75, 1.05, 1.3)):
                e = math.pi/2*(1-lid*1.5); dd = R @ V(s*math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e)); p = c+dd*er*1.08
                add(loft('cilio', [(p, .005, .005), (p+dd*.012+V(s*.003, 0, .006), .004, .004), (p+dd*.02+V(s*.006, 0, .016), .0015, .0015)], dark, n=6), 'head')
        # sobrancelhas
        bz = {'worry': (.122, .108, .088), 'angry': (.083, .118, .125), 'flat': (.108, .12, .108), 'up': (.125, .145, .128), 'dev': (.086, .099, .087)}[brow]
        br = .0155 if dv else .02 if 'bigbrow' in extras else .0125
        pts = [F(s*x, z, .008) for x, z in ((.028, bz[0]), (.052, (bz[0]+bz[1])/2+.004), (.08, bz[1]), (.108, (bz[1]+bz[2])/2+.003), (.132 if not dv else .138, bz[2]))]
        add(loft('sobrancelha', [(p, q*br*.6, q*br) for p, q in zip(pts, (.7, 1, 1, .85, .35))], mh if hair != 'bald' or stache else mh, n=8, up=(0, 1, 0)), 'head')
    # boca
    lip = mat('boca', '#5a1a20', .5)
    if mouth == 'dev':   # lábios cheios, sérios
        lb = mat('labio_dev', '#cf8672', .5)
        up_ = [(-1, -.114, .1), (-.72, -.106, .62), (-.34, -.098, 1.0), (0, -.101, .92), (.34, -.098, 1.0), (.72, -.106, .62), (1, -.114, .1)]; lo_ = [(-.9, -.117, .12), (-.55, -.126, .8), (0, -.13, 1.12), (.55, -.126, .8), (.9, -.117, .12)]
        add(loft('labio_s', [(F(.056*t, z, -.001), .0082*q, .0105*q) for t, z, q in up_], lb, n=10, up=(0, 1, 0)), 'head'); add(loft('labio_i', [(F(.056*t, z, -.001), .0095*q, .012*q) for t, z, q in lo_], lb, n=10, up=(0, 1, 0)), 'head')
        add(ribbon('boca', [F(.057*t, -.1145+.004*(1-t*t)-.003*abs(t), .0105*(1-abs(t))+.0015) for t in [i/5-1 for i in range(11)]], mat('boca_dev', '#7d3b34', .6), .0024, .8), 'head')
    elif mouth in ('worry', 'smirk', 'flat', 'frown'):
        cv = {'worry': lambda t: -.107-.022*abs(t)**1.6+.005*math.sin(t*7), 'smirk': lambda t: -.112+.014*t+.012*t*t, 'flat': lambda t: -.112, 'frown': lambda t: -.108-.022*t*t}[mouth]
        ww = .052 if mouth != 'smirk' else .06
        add(ribbon('boca', [F(ww*t, cv(t), .001) for t in [i/4-1 for i in range(9)]], lip, .0085, .7), 'head')
        add(ribbon('labio', [F(.03*t, cv(0)-.026, .0) for t in (-1, -.5, 0, .5, 1)], skd, .008, .6), 'head')
    else:   # boca aberta com dentes
        up_, lo_ = (-.092, -.145) if mouth == 'grin' else (-.098, -.15)
        c1 = 1 if mouth == 'grin' else -1; ts = [i/6*2-1 for i in range(7)]; mw = .068 if mouth == 'grin' else .052
        U = [(mw*h*t, hz+(up_+c1*.014*t*t)*h) for t in ts]; D = [(mw*h*t*.96, hz+(lo_+(up_-lo_)*abs(t)**2.4+c1*.014*t*t-.002)*h) for t in ts]
        add(patch('boca', HS, U, D, lip, .004, .001, nu=5), 'head')
        T = [(x*.86, z-.004*h) for x, z in U]; T2 = [(x*.84, max(z-.019*h, d_[1]+.003)) for (x, z), d_ in zip(U, D)]
        add(patch('dentes', HS, T, T2, white, .008, .003, nu=3), 'head')
        if mouth == 'open':
            add(patch('lingua', HS, [(x*.6, d_+.02*h*(1-abs(t))) for (x, d_), t in zip(D, ts)], [(x*.6, d_+.003*h) for x, d_ in D], mat('lingua', '#d9606a', .4), .005, .003, nu=3), 'head')
    if 'blush' in extras:
        for s in (1, -1): add(ball('bochecha', F(s*.125, -.052, -.006), (.036, .012, .026), mat('blush', '#e8866f' if skin != 'escuro' else '#8f4a35', .6), 12, 8, Matrix.Rotation(s*.55, 3, 'Z')), 'head')
    # ---- bigode
    if stache:
        for s in (1, -1):
            pts = [F(s*x, z, .014) for x, z in ((.004, -.07), (.03, -.072), (.058, -.083), (.08, -.1 if stache == 'droop' else -.078), (.092, -.12 if stache == 'droop' else -.062))]
            add(loft('bigode', [(p, .02*q, .02*q) for p, q in zip(pts, (.8, 1.05, .9, .55, .15))], mh, n=8), 'head')
    # ---- óculos
    if glasses:
        mo = mat('oculos', glasses, .25)
        fr = [F(s*.08, .028, .034) for s in (1, -1)]; y = min(fr[0].y, fr[1].y)
        for s in (1, -1):
            c = V(s*.082*h, y-.014, hz+.026*h)
            pts = []
            for k in range(17):
                a = 2*math.pi*k/16; pts.append(c+V(math.copysign(abs(math.cos(a))**.8, math.cos(a))*.069*h, abs(math.cos(a))*.004+max(0, s*math.cos(a))*.018, math.copysign(abs(math.sin(a))**.8, math.sin(a))*.06*h))
            add(loft('aro', [(p, .0075, .0075) for p in pts], mo, n=8, caps=False), 'head')
            add(tube('haste', [c+V(s*.066*h, .016, .012), c+V(s*.115*h, .06, .012), H+V(s*.222*h, .0, .02), H+V(s*.22*h, .05, .0)], .007, mo, 6), 'head')
        add(tube('ponte', [V(-.017, y-.014, hz+.03*h), V(0, y-.02, hz+.037*h), V(.017, y-.014, hz+.03*h)], .0075, mo, 6), 'head')
    # ---- cabelo
    build_hair(add, hair, H, HS, h, mh, c_hair)
    if 'cigar' in extras:
        p = F(.052, -.112, -.004); d = V(.6, -1, .1).normalized()
        add(loft('charuto', [(p, .012, .012), (p+d*.03, .015, .015), (p+d*.09, .015, .015), (p+d*.1, .012, .012)], mat('charuto', '#6b3f22', .8), n=10), 'head'); add(ball('brasa', p+d*.1, .0125, mat('brasa', '#ff5a1f', .8, emit=3), 10, 6), 'head')
        add(loft('anel', [(p+d*.038, .0165, .0165), (p+d*.052, .0165, .0165)], gold, n=10, sub=0), 'head')
    if 'suspenders' in extras:
        for s in (1, -1):
            zs = [1.085, 1.03, .95, .86, .77, .67]
            add(patch('suspensorio', TS, [(s*.082, Z(z)) for z in zs], [(s*.112, Z(z)) for z in zs], mat('susp', '#a3283a', .6), .009, .006, nu=2), 'spine')
            add(patch('suspensorio', TS, [(s*.082, Z(z)) for z in zs], [(s*.112, Z(z)) for z in zs], mat('susp', '#a3283a', .6), .009, .006, nu=2, back=True), 'spine')
    if 'astro' in extras:   # capacete de vidro, mochila e painel no peito
        ws = mat('traje_b', '#f3f4f7', .4, coat=.4)
        add(ball('capacete', H+V(0, .01, .01), (.31*h, .32*h, .315*h), mat('vidrocap', '#cfe9ff', .05, alpha=.12), 24, 14), 'head')
        add(loft('aro', [((0, .006, Z(1.12)), .15, .14), ((0, .006, Z(1.125)), .2, .19), ((0, .006, Z(1.165)), .2, .19), ((0, .006, Z(1.17)), .16, .15)], mat('arocap', '#c9d2de', .2, 1.)), 'spine')
        add(rbox('mochila', (.34, .17, .44), (0, .225, Z(.9)), ws, .05, 4), 'spine')
        for s in (1, -1): add(tube('mang', [(s*.12, .28, Z(1.05)), (s*.2, .2, Z(1.17)), (s*.16, .08, Z(1.15))], .016, mat('mangc', '#2b3348', .5), 8), 'spine')
        p = TS.front(0, Z(.9), .02); add(rbox('painel', (.15, .04, .1), p, mat('mangc', '#2b3348', .5), .012), 'spine')
        for i, c in enumerate(('#ff4d4d', '#ffd23f', '#4fe08a')): add(ball('bt', p+V(-.045+i*.045, -.024, .015), .013, mat('btn'+str(i), c, .3, emit=2), 8, 6), 'spine')
    import chars2; chars2.acessorios(add, extras, H, HS, TS, F, h, Z, w, B, mh)
    if fino:
        for s, S in ((1, 'L'), (-1, 'R')):   # dobras da manga no cotovelo
            E_ = V(s*(.165*w+.155), .012, Z(.895)); u = V(s*.7, 0, -.7)
            for k, r_ in ((-.045, .064), (-.012, .063), (.022, .061)):
                c_ = E_+u*k; q_ = V(s*.7, 0, .7)
                add(loft('dobra', [(c_+q_*math.cos(t)*r_+V(0, 1, 0)*math.sin(t)*r_+u*.01*math.sin(t*2), .01, .008) for t in [i*math.pi/5 for i in range(11)]], mt, n=6, sub=0), 'arm', S)
        def junta(nomes, m, vox, su, tr, b=None):
            nonlocal parts
            sel = [p for p in parts if p[0].name.split('.')[0] in nomes and p[0].data.materials[0] == m and (b is None or p[1] == b or p[1][1:] == (b,))]
            if not sel: return
            o = fundir([p[0] for p in sel], 'fund', m, vox, su, tr)
            fontes = [(Surf(p[0]), p[1]) for p in sel]
            parts = [p for p in parts if p not in sel]
            bs = {p[1] for p in sel}; parts.append((o, sel[0][1] if len(bs) == 1 else ('auto', fontes)))
            for p in sel: bpy.data.objects.remove(p[0])
        junta(('cabeca', 'maxilar', 'queixo', 'bochecha_', 'testa_', 'papada', 'orelha', 'nariz', 'narina', 'pescoco'), sk, .0065, 13, 9000)
        for S in ('' if dv else 'LR'): junta(('palma', 'dedo', 'polegar'), sk, .004, 4, 2200, ('hand', S))
        junta(('tronco', 'ombro', 'peito', 'costas', 'barriga', 'prega', 'manga', 'dobra'), mt, .0085, 6, 11000)
        junta(('perna', 'quadril', 'dobra'), ml, .0085, 6, 7000)
        if dv:
            for S in 'LR':
                sel = [p for p in parts if p[0].name.split('.')[0] in ('braco', 'palma', 'dedo', 'polegar') and p[1][1:] == (S,)]
                junta(('braco', 'palma', 'dedo', 'polegar'), sk, .0042, 5, 7000, S)
                if S == 'R': tatuagem(add, parts[-1], *fontes_braco[S])
            junta(('manga',), mt, .008, 5, 5000)
            barba(add, HS, H, h, mh)
        if hair not in ('curly', 'bald'): junta(('cabelo', 'mecha'), mh, .0058 if not dv else .0048, 1, 12000 if not dv else 20000)
        elif hair == 'curly': junta(('cabelo', 'cacho'), mh, .009, 3, 9000)
        junta(('bigode',), mh, .0045, 3, 1400)
    return rig(name, parts, w, dz)

def colete(add, r, w, Z, cor, gold):
    """Colete social: casca do tronco cortada em V, com cava, pontas, botões, bolsos e crachá."""
    import bmesh
    m = mat('colete', cor, .75); mv = mat('colete_v', shade(cor, .6), .8)
    ex = [((0, 0, Z(.555)), .19*w, .143), ((0, 0, Z(.60)), .199*w, .152), ((0, 0, Z(.66)), .197*w, .153)]
    base = [loft('cb', ex+[(c, a+.006, b+.006) for c, a, b in r[3:]], m, n=16)]
    for s in (1, -1): base += [ball('cb', (s*.078*w, -.062, Z(.955)), (.108*w, .092, .1), m, 18, 12), ball('cb', (s*.075*w, .062, Z(.95)), (.1*w, .084, .12), m, 18, 12), ball('cb', (s*.150*w, .006, Z(1.035)), (.084*w, .097, .067), m, 18, 12)]
    o = fundir(base, 'colete', m, .0075, 8, 60000)
    for b in base: bpy.data.objects.remove(b)
    for v in o.data.vertices: v.co += v.normal*.006
    b = bmesh.new(); b.from_mesh(o.data)
    vz, k = Z(.845), 2.35; pts = Z(.585)
    cortes = [((0, 0, vz), (k*s, 0, -1)) for s in (1, -1)]+[((0, 0, Z(.625)), (0, 0, 1))]+[((s*.108, 0, 0), (1, 0, 0)) for s in (1, -1)]+[((s*.075*w, 0, pts), (e, 0, -1.6)) for s in (1, -1) for e in (1, -1)]
    for c, n in cortes: bmesh.ops.bisect_plane(b, geom=b.verts[:]+b.edges[:]+b.faces[:], plane_co=c, plane_no=n)
    fora = []
    for f in b.faces:
        c = f.calc_center_median(); x, y, z = abs(c.x), c.y, c.z; frente = y < .0
        if (frente and z > vz+k*x) or (z > Z(1.06) and x < .108) or (((x-.262*w)/(.118*w))**2+((z-Z(1.05))/.175)**2 < 1) or (z < Z(.625) and (not frente or x > .16*w or z < pts+abs(x-.075*w)/1.6)): fora.append(f)
    bmesh.ops.delete(b, geom=fora, context='FACES')
    bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=.0045)
    bmesh.ops.delete(b, geom=[f for f in b.faces if sum(e.is_boundary for e in f.edges) >= 2], context='FACES')
    for _ in range(45):              # alisa a borda do corte
        nv = {}
        for v in b.verts:
            q = [e.other_vert(v).co for e in v.link_edges if e.is_boundary]
            if len(q) == 2: nv[v] = v.co*.5+(q[0]+q[1])*.25
        for v, c in nv.items(): v.co = c
        if _ % 6 == 0: bmesh.ops.smooth_vert(b, verts=[v for v in b.verts if not v.is_boundary], factor=.35, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    b.to_mesh(o.data); b.free()
    S_ = Surf(o); so = o.modifiers.new('s', 'SOLIDIFY'); so.thickness = .013; so.offset = 1; bv = o.modifiers.new('d', 'DECIMATE'); bv.ratio = .7; apply_mods(o)
    for p in o.data.polygons: p.use_smooth = True
    add(o, 'spine'); VS = Surf(o); ln = lambda P_, rr=.0032: add(loft('costura', [(VS.front(x*w, Z(z), .0008), rr, rr*.6) for x, z in P_], mv, n=6, sub=0), 'spine')
    ln([(0, .838), (0, .76), (0, .69), (0, .635)], .003)
    for s in (1, -1): ln([(s*.1, .92), (s*.095, .8), (s*.1, .65)], .0022); add(patch('bolsoc', VS, [(s*.07*w, Z(.735)), (s*.07*w, Z(.715))], [(s*.145*w, Z(.745)), (s*.145*w, Z(.725))], mv, .005, .001), 'spine')
    for i in range(5): add(ball('botaoc', VS.front(.012, Z(.822-i*.043), .003), (.0095, .006, .0095), gold, 10, 6), 'spine')
    import props3
    p = VS.front(.093*w, Z(.875), .009); R = Matrix.Rotation(.33, 4, 'Z')
    g = [rbox('cr', (.088, .008, .05), (0, 0, 0), mat('branco', '#fbfaf5', .25), .007), rbox('ct', (.088, .003, .013), (0, -.0045, .0185), mat('crdev', '#38c172', .4), .001, 1)]
    t = props3.txt('DEV', .036, .0012, mat('preto', '#17151c', .4), 0, 0, 1); t.data.transform(Matrix.Translation((0, -.005, -.006)) @ Matrix.Rotation(math.pi/2, 4, 'X')); g.append(t)
    for q in g: q.data.transform(Matrix.Translation(p) @ R); add(q, 'spine')
    return VS

def tatuagem(add, braco, A, E, W, d, f, inn):
    """Centopeia realista enrolada no antebraço, com a cabeça nas costas da mão."""
    S_ = Surf(braco[0]); ink = mat('tinta_tat', '#262a30', .55); cz = mat('tinta_tat2', '#6d6460', .55); out = -inn
    fr = f; tot = (W-E).length
    def pt(u, a, off=.0009):      # u: 0 no cotovelo, 1 no punho; a: ângulo (0 = lado de fora, + = frente)
        c = E+d*(u*tot); n = (out*math.cos(a)+fr*math.sin(a)).normalized(); p, nn, _, _ = S_.t.ray_cast(c+n*.12, -n)
        if p is None: p, nn, _, _ = S_.t.find_nearest(c+n*.05)
        return p+n*off
    def faixa(P, L, m, off):      # fita grudada na pele; P em (u, a), L = meia largura em metros
        vs = []; fs = []
        for i, (u, a) in enumerate(P):
            q = V(P[min(i+1, len(P)-1)][0]-P[max(i-1, 0)][0], (P[min(i+1, len(P)-1)][1]-P[max(i-1, 0)][1])*.045/tot, 0).normalized()
            for k in (-1, 0, 1): vs.append(pt(u-q.y*L[i]*k/tot, a+q.x*L[i]*k/.045, off))
        for i in range(len(P)-1):
            for k in (0, 1): b = i*3+k; fs.append((b, b+1, b+4, b+3))
        o = obj('tat', vs, fs, m)
        for p in o.data.polygons:
            c = p.center; ax = E+d*((c-E).dot(d))
            if p.normal.dot(c-ax) < 0: p.flip()
        add(o, *braco[1])
    N = 15; cam = lambda t: (.10+1.17*t, .55+.62*math.sin(t*5.2+.5)*(1-.45*t))
    for i in range(N):
        t0, t1 = i/N, (i+.9)/N; g = .0122*(.62+.38*math.sin(math.pi*min(1, (i+3)/(N+3))))
        P = [cam(t0+(t1-t0)*k/4) for k in range(5)]
        faixa(P, [g*q for q in (.62, 1.0, 1.08, .98, .66)], ink, .0009)
        faixa([cam(t0+(t1-t0)*k) for k in (.3, .5, .72)], [g*.12, g*.42, g*.1], cz, .0014)
        (u, a), (u2, a2) = cam((t0+t1)/2-.012), cam((t0+t1)/2+.012); q = V(u2-u, (a2-a)*.045/tot, 0).normalized()
        for s in (1, -1):         # patas curvas e pontudas
            c = cam((t0+t1)/2); n = (-q.y*s, q.x*s); ln = (.024+.007*math.sin(i*1.7+s))*(.8+.35*math.sin(math.pi*t0))
            Pp = [(c[0]+(n[0]*r_+q.x*b_)*ln/tot, c[1]+(n[1]*r_+q.y*b_)*ln/.045) for r_, b_ in ((.35, 0), (.75, .16), (1.1, .1), (1.38, -.25), (1.5, -.62))]
            faixa(Pp, [.0026, .0024, .0019, .0012, .0003], ink, .0010)
    h0 = cam(1.0); q = V(h0[0]-cam(.98)[0], (h0[1]-cam(.98)[1])*.045/tot, 0).normalized(); no = (-q.y, q.x)
    at = lambda b_, r_: (h0[0]+(q.x*b_+no[0]*r_)/tot, h0[1]+(q.y*b_+no[1]*r_)/.045)
    faixa([at(b_, 0) for b_ in (-.004, .002, .009, .016, .021)], [.007, .0125, .0138, .0105, .004], ink, .0010); faixa([at(b_, 0) for b_ in (.002, .008, .014)], [.001, .004, .001], cz, .0015)
    for s in (1, -1):
        faixa([at(b_, r_*s) for b_, r_ in ((.016, .006), (.026, .012), (.038, .013), (.052, .021), (.062, .032))], [.0018, .0015, .0012, .0009, .0003], ink, .0010)   # antenas
        faixa([at(b_, r_*s) for b_, r_ in ((.006, .009), (.013, .0155), (.022, .0135), (.027, .006))], [.0026, .0026, .0018, .0004], ink, .0011)              # ferrões

def barba(add, HS, H, h, m):
    """Barba rala: fios curtinhos no queixo, maxilar e bigode, sobre uma sombra leve."""
    rn = random.Random(9); mb = mat('barba_dev', '#5b4034', .8); C = H+V(0, .0, -.05)*h; vs = []; fs = []
    def fio(x, z, L):
        p = HS.front(x*h, H.z+z*h, .0004); n = HS.normal(x*h, H.z+z*h); g = (V(rn.uniform(-.35, .35), 0, -1)-n*n.dot(V(0, 0, -1))+n*.55).normalized(); s = n.cross(g).normalized()*.0007; b = len(vs)
        vs.extend([p+s, p-s, p+n*.0007, p+g*L]); fs.extend([(b, b+1, b+3), (b+1, b+2, b+3), (b+2, b, b+3)])
    k = 0
    while k < 1150:
        x = rn.uniform(-.165, .165); z = rn.uniform(-.215, -.06); a = abs(x)
        queixo = z < -.142-.0*a and a < .075; maxi = a > .06 and z < -.10-.55*(.165-a)*.9 and z > -.2+.35*max(0, a-.1); big = -.088 < z < -.072 and .012 < a < .06
        if not (queixo or maxi or big): continue
        if maxi and not queixo and rn.random() < .45: continue
        if big and rn.random() < .5: continue
        fio(x, z, rn.uniform(.0028, .0058)); k += 1
    add(obj('barba', vs, fs, mb, False), 'head')

def shade(h, k):
    h = h.lstrip('#'); return '#%02x%02x%02x' % tuple(max(0, min(255, int(int(h[i:i+2], 16)*k))) for i in (0, 2, 4))

def cap(HS, H, h, line, thick, m, nu=36, nv=10):
    """Capacete de cabelo: da linha do cabelo (elevação por azimute) até o topo."""
    vs, fs = [], []
    C = H+V(0, .01, 0)
    for lay in (1, 0):
        for j in range(nv):
            for i in range(nu):
                a = 2*math.pi*i/nu; lo = line(a); t = j/nv; e = lo+(math.pi/2-lo)*t
                d = V(math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e))
                q = thick(a, t)*min(1, .5+t*5) if lay else -.01
                vs.append(HS.out(C, d, q*h))
    for lay in (0, 1):
        b = lay*nu*nv; vs.append(HS.out(C, V(0, .001, 1), (thick(0, 1) if lay == 0 else -.01)*h)); top = len(vs)-1
        for i in range(nu):
            i2 = (i+1) % nu
            for j in range(nv-1): fs.append((b+j*nu+i, b+j*nu+i2, b+(j+1)*nu+i2, b+(j+1)*nu+i))
            fs.append((b+(nv-1)*nu+i, b+(nv-1)*nu+i2, top))
    for i in range(nu): i2 = (i+1) % nu; fs.append((i, i2, nu*nv+i2, nu*nv+i))
    return subd(fix_normals(obj('cabelo', vs, fs, m)), 1)

def front_w(a): return max(0, math.cos(a))
def build_hair(add, kind, H, HS, h, m, c):
    rnd = random.Random(5)
    def pt(a, e, off): return HS.out(H+V(0, .01, 0), V(math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e)), off*h)
    def lock(path, r, flat=.55, tip=.15):   # mecha: [(azimute, elevação, altura)]
        P = [pt(*p) for p in path]; k = len(P)-1
        prof = [.55, 1.05, 1., .7, tip] if k == 4 else [.6, 1.05, .8, tip]
        add(loft('mecha', [(p, r*q*h, r*q*flat*h) for p, q in zip(P, prof)], m, n=8), 'head')
    side = lambda a: math.exp(-((abs(math.atan2(math.sin(a), math.cos(a)))-1.42)/.3)**2)
    std = lambda f, s, b: (lambda a: (f if math.cos(a) > 0 else b) + (0) if False else b+(f-b)*max(0, min(1, (math.cos(a)+.25)/.75))**1.0 - s*side(a))
    if kind == 'messy':
        add(cap(HS, H, h, std(.62, .28, -.5), lambda a, t: .03+.022*t, m), 'head')
        for i in range(9):
            a = -.95+i*.24; lock([(a+.25, 1.25, .035), (a+.12, .98, .055), (a, .76, .05), (a-.1, .58+.07*(i % 2), .022)], .038)
        for i in range(14):
            a = i*2.399; e = .75+.7*((i*7) % 10)/10; lock([(a, e, .02), (a+.1, e+.05, .055), (a+.3, e+.03, .085), (a+.5, e-.05, .1)], .036, .7)
    elif kind == 'slick':
        add(cap(HS, H, h, std(.80, .42, -.55), lambda a, t: .026+.03*t*(.6+.4*front_w(a)), m), 'head')
        for i in range(9):   # topete penteado para trás
            x = -1+i/4; a = x*.8
            P = [pt(a, .80-.16*x*x, .012)]
            P += [pt(a*1.02, .93-.12*x*x, .078-.03*x*x), pt(a*1.1, 1.25, .092-.03*x*x), pt(math.pi-a*1.0, 1.0, .05), pt(math.pi-a*.8, .45, .02)]
            add(loft('mecha', [(p, .032*q*h, .02*q*h) for p, q in zip(P, (.75, 1.15, 1.15, .95, .3))], m, n=8), 'head')
        for s in (1, -1): lock([(s*1.42, .35, .02), (s*1.42, .12, .02), (s*1.4, -.1, .012), (s*1.38, -.3, .004)], .028, .4)
    elif kind == 'dev':      # degradê nas laterais e na nuca, topo baixo penteado para trás
        C = H+V(0, .01, 0); az = lambda a: abs(math.atan2(math.sin(a), math.cos(a)))
        sm = lambda t: max(0, min(1, t))**2*(3-2*max(0, min(1, t)))
        topo = lambda a: .98-.40*sm((az(a)-.75)/.6)
        add(cap(HS, H, h, topo, lambda a, t: .0135+.011*min(1, t*1.5), m), 'head')
        # degradê: casca fina em faixas que vão da pele até a cor do cabelo
        nu, nv = 84, 30; a0 = 1.17; vs, fs, mi = [], [], []; ms_ = []
        pele, cab = hexc(SKINS['dev'])[:3], hexc(c)[:3]
        for j in range(nv):
            k = sm(((j+.5)/nv-.10)/.72)**1.15
            q = [int(round(255*max(0, min(1, ((lambda x: 12.92*x if x <= .0031308 else 1.055*x**(1/2.4)-.055)((p_**.5*(1-k)+c_**.5*k)**2)))))) for p_, c_ in zip(pele, cab)]
            ms_.append(mat('degrade%02d' % j, '#%02x%02x%02x' % tuple(q), .62))
        for j in range(nv+1):
            t = j/nv
            for i in range(nu+1):
                a = a0+(2*math.pi-2*a0)*i/nu; f = az(a); lo = -.16-.42*sm((f-1.35)/.75); hi = topo(a)+.15; e = lo+(hi-lo)*t
                aa = a+(.05*(1-t) if i == 0 else -.05*(1-t) if i == nu else 0)
                vs.append(HS.out(C, V(math.sin(aa)*math.cos(e), -math.cos(aa)*math.cos(e), math.sin(e)), (-.0015 if j == 0 else .0004+.0118*sm((t-.2)/.6))*h*(1 if 0 < i < nu else .2)))
        for j in range(nv):
            for i in range(nu): b_ = j*(nu+1)+i; fs.append((b_, b_+1, b_+nu+2, b_+nu+1)); mi.append(j)
        o = obj('degrade', vs, fs, ms_[0])
        for m_ in ms_[1:]: o.data.materials.append(m_)
        for p, k in zip(o.data.polygons, mi): p.material_index = k
        if o.data.polygons[len(fs)//2].normal.dot(o.data.polygons[len(fs)//2].center-C) < 0: o.data.flip_normals()
        add(o, 'head')
        def dz_(x, fi, off): return HS.out(C, V(x, -math.cos(fi), math.sin(fi)), off*h)
        for fila, (ini, comp, n, alt) in enumerate(((0, .85, 15, .024), (.32, .88, 14, .029), (.68, .72, 13, .026))):
            for i in range(n):
                x = (-1+2*i/(n-1))*(.64, .70, .70)[fila]; f0 = 1.0+.10*x*x+ini+rnd.uniform(-.03, .03); al = alt*(1-.45*x*x)+rnd.uniform(-.002, .003)
                P = [dz_(x*(.98-.22*t*t)+.07*t, f0+comp*t, o_) for t, o_ in ((0, .006 if fila == 0 else .016), (.16, al*.85), (.45, al), (.75, al*.9), (1, .008))]
                add(loft('mecha', [(p, .021*q*h, .012*q*h) for p, q in zip(P, (.35, .95, 1.1, 1.0, .4))], m, n=8, up=(1, 0, 0)), 'head')
    elif kind == 'bald':
        line = lambda a: -.45 + .0
        vs = []
        for s in (1, -1):   # coroa lateral
            for i in range(7):
                a = s*(1.5+i*.27)
                lock([(a, .28-.02*i, .008), (a+s*.04, .1, .026), (a+s*.05, -.14, .026), (a+s*.05, -.42, .006)], .052, .5, .5)
        for i in range(3): lock([(-1.2, .8+.12*i, .004), (-.7, 1.13+.08*i, .012), (.6, 1.2+.08*i, .012), (1.1, .9+.1*i, .003)], .009, .7)
    elif kind == 'bob':
        add(cap(HS, H, h, std(.66, .3, -.3), lambda a, t: .034+.02*t, m), 'head')
        for s in (1, -1):
            for i in range(8):
                a = s*(1.12+i*.28); r = .235*h; zc = H.z
                dd = V(math.sin(a), -math.cos(a), 0)
                P = [pt(a, .55, .035), H+dd*r*1.04+V(0, .01, .02), H+dd*r*1.09+V(0, .012, -.09), H+dd*r*1.04+V(0, .008, -.175), H+dd*r*.86+V(0, .0, -.215)]
                add(loft('mecha', [(p, .052*q*h, .03*q*h) for p, q in zip(P, (.6, 1.05, 1.15, 1., .4))], m, n=8, up=dd.cross(V(0, 0, 1))), 'head')
        for i in range(7):   # franja de lado
            t = i/6; lock([(-.55+.1*t, 1.2-.05*t, .035), (-.35+.45*t, .98, .052), (-.35+1.0*t, .76-.06*t, .046), (-.5+1.55*t, .6-.18*t, .016)], .044)
    elif kind == 'bun':
        add(cap(HS, H, h, std(.7, .4, -.5), lambda a, t: .026+.012*t, m), 'head')
        c0 = H+V(0, .1, .27)*h
        add(ball('coque', c0, .095*h, m, 20, 14), 'head')
        for i in range(6):
            pts = []
            for k in range(9):
                a = i*math.pi/3+k*.33; e = -1.0+k*.27; pts.append((c0+V(math.cos(a)*math.cos(e), math.sin(a)*math.cos(e), math.sin(e))*.093*h, .017*h*(.4+.6*math.sin(math.pi*k/8)), .017*h*(.4+.6*math.sin(math.pi*k/8))))
            add(loft('mecha', pts, m, n=8), 'head')
        add(loft('elastico', [(H+V(0, .075, .205)*h, .06*h, .06*h), (H+V(0, .083, .225)*h, .062*h, .062*h)], mat('elastico', '#f25c7a', .5)), 'head')
        for i in range(9):
            x = -1+i/4; a = x*1.15
            add(loft('mecha', [(HS.out(H, V(math.sin(a)*math.cos(.72-.3*x*x), -math.cos(a)*math.cos(.72-.3*x*x), math.sin(.72-.3*x*x)), .014*h), .016*h, .012*h), (pt(a*.95, 1.0-.2*x*x, .035), .034*h, .017*h), (pt(a*.8, 1.3-.15*x*x, .037), .032*h, .017*h), (H+V(x*.03, .06, .225)*h, .014*h, .014*h)], m, n=8), 'head')
        for s in (1, -1): lock([(s*1.2, .42, .016), (s*1.22, .15, .03), (s*1.24, -.15, .028), (s*1.16, -.4, .02)], .016, .8)
    elif kind == 'curly':
        add(cap(HS, H, h, std(.6, .25, -.45), lambda a, t: .035, m), 'head')
        n = 95
        for i in range(n):
            z = 1-1.5*(i+.5)/n; e = math.asin(max(-1, z)); a = i*2.39996
            lo = .55 if math.cos(a) > .35 else (.12 if math.cos(a) > -.1 else -.55)
            if e < lo: continue
            add(ball('cacho', pt(a, e, .045), rnd.uniform(.042, .056)*h, m, 10, 7), 'head')

def rig(name, parts, w, dz):
    Z = lambda z: z+dz
    ax = .165*w
    J = {'hips': ((0, 0, Z(.55)), (0, 0, Z(.66)), None), 'spine': ((0, 0, Z(.66)), (0, 0, Z(1.12)), 'hips'), 'head': ((0, 0, Z(1.16)), (0, 0, Z(1.6)), 'spine')}
    for s, S in ((1, 'L'), (-1, 'R')):
        hz = Z(.60); k = hz*.52
        J['arm'+S] = ((s*ax, .004, Z(1.022)), (s*(ax+.155), .012, Z(.895)), 'spine')
        J['fore'+S] = ((s*(ax+.155), .012, Z(.895)), (s*(ax+.285), -.012, Z(.745)), 'arm'+S)
        J['hand'+S] = ((s*(ax+.285), -.012, Z(.745)), (s*(ax+.36), -.02, Z(.66)), 'fore'+S)
        J['leg'+S] = ((s*.092*w, 0, hz-.02), (s*.096*w, -.004, k), 'hips'); J['shin'+S] = ((s*.096*w, -.004, k), (s*.1*w, 0, .08), 'leg'+S)
    arm = bpy.data.objects.new(name, bpy.data.armatures.new(name)); bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm; arm.select_set(True); bpy.ops.object.mode_set(mode='EDIT')
    for b, (a, t, p) in J.items():
        e = arm.data.edit_bones.new(b); e.head, e.tail = a, t; e.roll = 0
        if p: e.parent = arm.data.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    ss = lambda t: max(0, min(1, t))**2*(3-2*max(0, min(1, t)))
    def peso(b, p):
            if b[0] == 'leg':
                S = b[1]; k = Z(.60)*.52; t = ss((k+.05-p.z)/.1); up = ss((p.z-Z(.52))/.09)*.75
                W = {'shin'+S: t, 'leg'+S: (1-t)*(1-up), 'hips': (1-t)*up}
            elif b[0] == 'arm':
                S = b[1]; A, E, F_ = Vector(J['arm'+S][0]), Vector(J['fore'+S][0]), Vector(J['hand'+S][0]); d = (F_-A).normalized()
                q = (p-A).dot(d); m_ = (E-A).dot(d); t = ss((q-m_+.045)/.09); sh = 1-ss((q+.02)/.07)
                W = {'fore'+S: t, 'arm'+S: (1-t)*(1-sh*.6), 'spine': (1-t)*sh*.6}
            elif len(b) == 2: W = {b[0]+b[1]: 1}
            else: W = {b[0]: 1}
            return W
    for o, b in parts:
        for g in J: o.vertex_groups.new(name=g)
        if b[0] == 'auto':   # malha fundida: cada ponto herda o peso da peça mais próxima e depois suaviza
            Ws = []
            for v in o.data.vertices: Ws.append(peso(min(b[1], key=lambda f: f[0].t.find_nearest(v.co)[3])[1], v.co))
            viz = [[] for _ in Ws]
            for e in o.data.edges: i, j = e.vertices; viz[i].append(j); viz[j].append(i)
            for _ in range(5):
                N_ = []
                for i, W in enumerate(Ws):
                    k = len(viz[i]) or 1; q = {g: x*.5 for g, x in W.items()}
                    for j in viz[i]:
                        for g, x in Ws[j].items(): q[g] = q.get(g, 0)+x*.5/k
                    N_.append(q)
                Ws = N_
        for v in o.data.vertices:
            W = Ws[v.index] if b[0] == 'auto' else peso(b, v.co)
            for g, x in W.items():
                if x > .001: o.vertex_groups[g].add([v.index], x, 'REPLACE')
    me = join([o for o, _ in parts], name+'_malha'); me.parent = arm
    mo = me.modifiers.new('rig', 'ARMATURE'); mo.object = arm
    return arm

def pose(a, **k):
    """Rotação no espaço do personagem (graus XYZ) por osso."""
    from mathutils import Euler
    for b, r in k.items():
        pb = a.pose.bones[b]; M = pb.bone.matrix_local.to_3x3()
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (M.inverted() @ Euler([math.radians(x) for x in r]).to_matrix() @ M).to_quaternion()

CAST = {
 'cleber': dict(skin='claro', w=.9, leg=.05, top='shirt', c_top='#5b9fe0', c_leg='#39415f', c_tie='#e0483e', hair='messy', c_hair='#5a321c', brow='worry', mouth='open', lid=.12, sleeves='short', extras=('watch', 'blush')),
 'sandra': dict(skin='rosado', w=.94, top='suit', c_top='#8a4fa3', c_leg='#57306b', c_tie=None, c_shoe='#2a1830', skirt=True, hair='bob', c_hair='#c25a24', brow='flat', mouth='frown', glasses='#c22f4a', lashes=True, badge=False, lid=.42),
 'jorge': dict(skin='medio', w=1.2, belly=.1, leg=-.05, top='shirt', c_top='#f2e3bd', c_leg='#6a5138', c_tie='#3d7a5a', hair='bald', c_hair='#4b4543', brow='worry', mouth='worry', stache='droop', badge=False, lid=.4, extras=('nose', 'suspenders', 'blush', 'watch')),
 'paula': dict(skin='escuro', w=.92, leg=.02, top='shirt', c_top='#f2b134', c_leg='#2f5d62', c_tie=None, hair='curly', c_hair='#2a1812', brow='up', mouth='grin', lashes=True, lid=.2, glasses=None),
 'astro_a': dict(skin='claro', w=1.12, leg=.02, top='shirt', c_top='#f3f4f7', c_leg='#e3e6ee', c_tie=None, c_shoe='#4b5468', hair='slick', c_hair='#5a321c', brow='worry', mouth='open', lid=.12, badge=False, extras=('astro',)),
 'astro_b': dict(skin='rosado', w=1.05, top='shirt', c_top='#ff8a3d', c_leg='#f07a2c', c_tie=None, c_shoe='#2a2d3d', hair='slick', c_hair='#c25a24', brow='up', mouth='worry', lashes=True, badge=False, lid=.3, extras=('astro',)),
 'astro_c': dict(skin='escuro', w=1.25, belly=.07, leg=-.04, top='shirt', c_top='#ffd23f', c_leg='#f0bd2a', c_tie=None, c_shoe='#4b5468', hair='bald', c_hair='#2a1812', brow='worry', mouth='grin', stache='droop', badge=False, lid=.3, extras=('astro',)),
 'chefe': dict(skin='rosado', w=1.2, belly=.055, leg=.06, top='suit', c_top='#262b45', c_leg='#262b45', c_tie='#e0a526', c_shoe='#5a2413', hair='slick', c_hair='#1d1a20', brow='angry', mouth='smirk', stache='up', badge=False, head=1.04, lid=.4, extras=('rich', 'bigbrow', 'nose', 'cigar')),
}
CAST['dev'] = dict(skin='dev', w=1.16, belly=.0, leg=.09, top='shirt', c_top='#f1e3cf', c_leg='#232c4a', c_tie='#7c2436', c_shirt='#f8eede', c_shoe='#3a2015', hair='dev', c_hair='#15131a', brow='dev', mouth='dev', badge=False, lid=.47, sleeves='dev', extras=())
import chars2; CAST.update(chars2.ELENCO2)
REST = dict(armL=(0, 38, 0), armR=(0, -38, 0), foreL=(-12, 8, 0), foreR=(-12, -8, 0))

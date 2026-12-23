"""Elenco novo: acessórios (bonés, capacete, véu, barba, avental, mochila...) e as fichas de cada personagem."""
from lib import *
import chars

def acessorios(add, ex, H, HS, TS, F, h, Z, w, B, mh):
    """ex: extras da ficha; 'nome:#cor' passa uma cor."""
    X = {}
    for e in ex: k, _, c = e.partition(':'); X[k] = c or None
    dark = mat('preto', '#17151c', .4); white = mat('branco', '#fbfaf5', .25); gold = mat('ouro', '#e8b13a', .22, 1.)
    dir_ = lambda a, e: V(math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e))
    pt = lambda a, e, off: HS.out(H+V(0, .01, 0), dir_(a, e), off*h)
    if 'barba' in X:   # barba cacheada pela linha do queixo
        for i in range(17):
            a = -1.42+i*2.84/16
            for j in range(5):
                e = -.12-j*.2
                if abs(a) < .62 and e > -.62: continue
                add(ball('barba', pt(a+(j % 2)*.08, e, .012), (.033+.008*(j % 3))*h, mh, 9, 6), 'head')
        for s in (1, -1):
            P = [F(s*x, z, .012) for x, z in ((.004, -.068), (.035, -.07), (.07, -.084), (.1, -.12))]
            add(loft('bigode', [(p, .019*q, .019*q) for p, q in zip(P, (.8, 1.05, .9, .5))], mh, n=8), 'head')
    if 'fone' in X:
        m = mat('fone', X['fone'] or '#e23b34', .35, coat=.4); R = .262*h
        add(tube('arco', [H+V(math.sin(a)*R, .012, math.cos(a)*R*1.02) for a in [-1.5+i*.375 for i in range(9)]], .016, dark, 8), 'head')
        for s in (1, -1):
            c = H+V(s*.232*h, .012, -.012)
            add(ball('almofada', c, (.03, .062, .07), dark, 14, 10), 'head'); add(ball('concha', c+V(s*.022, 0, 0), (.028, .052, .06), m, 14, 10), 'head')
    if 'bone' in X or 'quepe' in X or 'bonetras' in X:
        k = 'bone' if 'bone' in X else ('quepe' if 'quepe' in X else 'bonetras'); m = mat('bone', X[k], .75); s = 1 if k == 'bonetras' else -1
        add(chars.cap(HS, H, h, lambda a: .46 if k == 'quepe' else .42, lambda a, t: .05+(.045 if k == 'quepe' else .012)*min(1, t*2.2), m), 'head')
        z0 = .1
        add(loft('aba', [(H+V(0, s*(.15+i*.055), z0+(.045 if k == 'quepe' else 0)-(.006 if k == 'quepe' else .012)*i-.003*i*i)*h, .185*h*q, .014, 2.6) for i, q in enumerate((.98, 1.0, .9, .62, .2))], dark if k == 'quepe' else m, n=16, up=(1, 0, 0)), 'head')
        if k == 'quepe':
            add(loft('fita', [(H+V(0, .006, .105)*h, .25*h, .255*h), (H+V(0, .006, .11)*h, .262*h, .266*h), (H+V(0, .006, .145)*h, .258*h, .262*h), (H+V(0, .006, .15)*h, .24*h, .244*h)], dark, n=24, sub=0), 'head')
            add(ball('emblema', H+V(0, -.262, .165)*h, (.032, .012, .036), gold, 12, 8), 'head')
        else: add(ball('botao', H+V(0, .01, .29)*h, .017, m, 10, 6), 'head')
    if 'capacete' in X:
        m = mat('capac', X['capacete'], .3, coat=.5)
        add(chars.cap(HS, H, h, lambda a: .40, lambda a, t: .062+.03*min(1, t*2), m), 'head')
        add(loft('brim', [(H+V(0, -.02, .098)*h, .24*h, .25*h), (H+V(0, -.02, .103)*h, .285*h, .31*h), (H+V(0, -.02, .118)*h, .285*h, .31*h), (H+V(0, -.02, .13)*h, .25*h, .255*h)], m, n=28, sub=0), 'head')
        add(tube('crista', [pt(0, .6, .09), pt(0, 1.0, .115), pt(0, 1.5, .115), pt(math.pi, 1.1, .115), pt(math.pi, .7, .09)], .022, m, 8), 'head')
    if 'toque' in X:   # chapéu de cozinheiro
        add(loft('fita', [(H+V(0, .01, .1)*h, .21*h, .22*h), (H+V(0, .01, .105)*h, .238*h, .245*h), (H+V(0, .01, .24)*h, .235*h, .242*h), (H+V(0, .01, .25)*h, .2*h, .2*h)], white, n=24, sub=0), 'head')
        for i in range(8): a = i*math.pi/4; add(ball('tufo', H+V(math.cos(a)*.145, .01+math.sin(a)*.145, .315)*h, (.105*h, .105*h, .095*h), white, 14, 9), 'head')
        add(ball('tufo', H+V(0, .01, .37)*h, (.15*h, .15*h, .09*h), white, 16, 10), 'head')
    if 'veu' in X:
        m = mat('veu', X['veu'], .8); m2 = mat('veu2', chars.shade(X['veu'], .8), .8)
        def lin(a):   # contorno do rosto aberto, resto coberto até o pescoço
            c = math.cos(a); return -.75 if c < .35 else -.75+1.42*min(1, (c-.35)/.35)
        add(chars.cap(HS, H, h, lin, lambda a, t: .034+.012*t, m, 48, 14), 'head')
        rim = [pt(a, e, .034) for a, e in ((0, .67), (.42, .62), (.76, .4), (.9, .05), (.88, -.35), (.66, -.72), (0, -.95), (-.66, -.72), (-.88, -.35), (-.9, .05), (-.76, .4), (-.42, .62), (0, .67))]
        add(loft('barra', [(p, .02, .02) for p in rim], m2, n=8, caps=False), 'head')
        add(loft('manto', [((0, .01, Z(1.23)), .1, .11), ((0, .008, Z(1.17)), .125, .13), ((0, 0, Z(1.1)), .185*w, .15), ((0, -.004, Z(1.03)), .225*w, .165), ((0, -.004, Z(1.0)), .222*w, .16), ((0, -.004, Z(1.02)), .19*w, .13)], m, n=20), 'spine')
        for i in range(3): add(tube('dobra', [TS.front((.1-.2*t)*w, Z(1.13-.045*i-.05*math.sin(t*math.pi)), .035) for t in (0, .25, .5, .75, 1)], .011, m2, 6), 'spine')
    if 'rabo' in X:
        e_ = mat('elastico', X['rabo'] or '#38bdf8', .5); c = H+V(0, .2, .13)*h
        add(ball('elastico', c, (.045, .04, .045), e_, 12, 8), 'head')
        P = [c, c+V(0, .07, .025), c+V(.01, .13, -.05), c+V(.015, .14, -.16), c+V(.0, .1, -.27), c+V(-.02, .06, -.33)]
        add(loft('rabo', [(p, .066*q, .058*q) for p, q in zip(P, (.5, .95, 1.1, 1., .65, .1))], mh, n=12), 'head')
        for k in (-1, 1): add(loft('mecha', [(p+V(k*.035*q, .012, 0), .03*q, .03*q) for p, q in zip(P, (.5, .95, 1.1, 1., .7, .1))], mh, n=8), 'head')
    if 'coque' in X: add(ball('coque', H+V(0, .13, .215)*h, .088*h, mh, 16, 12), 'head')
    if 'laco' in X:
        m = mat('laco', X['laco'], .5); c = H+V(.13, -.07, .24)*h
        for s in (1, -1): add(ball('laco', c+V(s*.045, 0, .01), (.048, .022, .036), m, 12, 8, Matrix.Rotation(s*.35, 3, 'Y')), 'head')
        add(ball('no', c, .02, m, 10, 6), 'head')
    if 'avental' in X:
        m = mat('avental', X['avental'], .85); m2 = mat('avental2', chars.shade(X['avental'], .82), .85)
        add(patch('avental', TS, [(-.085, Z(1.0)), (-.09, Z(.9)), (-.15*w, Z(.83)), (-.165*w, Z(.66))], [(.085, Z(1.0)), (.09, Z(.9)), (.15*w, Z(.83)), (.165*w, Z(.66))], m, .014, .008, nu=8), 'spine')
        add(patch('bolso', TS, [(-.08, Z(.78)), (-.075, Z(.7))], [(.08, Z(.78)), (.075, Z(.7))], m2, .026, .012), 'spine')
        for s in (1, -1): add(tube('alca', [TS.front(s*.075, Z(.99), .018), TS.front(s*.085, Z(1.05), .016), V(s*.085, .01, Z(1.135))], .0095, m2, 6), 'spine')
        add(patch('no', TS, [(-.2, Z(.82)), (-.2, Z(.79))], [(.2, Z(.82)), (.2, Z(.79))], m2, .01, .004, back=True), 'spine')
    if 'colete' in X:
        m = mat('colete', X['colete'], .7); r = mat('refletivo', '#e9ff70', .3, emit=.5)
        for back in (False, True):
            for s in ((1, -1) if not back else (0,)):
                L, R = ([(s*.022, Z(1.05)), (s*.022, Z(.67))], [(s*.13*w, Z(1.07)), (s*.2*w, Z(.67))]) if s else ([(-.14*w, Z(1.07)), (-.2*w, Z(.67))], [(.14*w, Z(1.07)), (.2*w, Z(.67))])
                add(patch('colete', TS, L, R, m, .016, .006, nu=6, back=back), 'spine')
                for z in (.9, .77): a, b = (s*.024, s*.175*w) if s else (-.175*w, .175*w); add(patch('faixa', TS, [(a, Z(z)), (a, Z(z-.035))], [(b, Z(z)), (b, Z(z-.035))], r, .021, .008, back=back), 'spine')
    if 'capuz' in X:
        m = mat('tecido', X['capuz'], .82); m2 = mat('capuz2', chars.shade(X['capuz'], .75), .85)
        add(loft('capuz', [(V(math.sin(a)*.125, .02+(-math.cos(a))*.115, Z(1.12)+(.035 if math.cos(a) < 0 else 0)), .03+.022*max(0, -math.cos(a)), .036+.03*max(0, -math.cos(a))) for a in [i*math.pi/6 for i in range(13)]], m, n=10, caps=False), 'spine')
        add(patch('canguru', TS, [(-.075, Z(.82)), (-.12*w, Z(.69))], [(.075, Z(.82)), (.12*w, Z(.69))], m2, .016, .006, nu=6), 'spine')
        for s in (1, -1): add(tube('cordao', [TS.front(s*.035, Z(1.08), .03), TS.front(s*.04, Z(1.0), .016), TS.front(s*.038, Z(.94), .014)], .006, white, 6), 'spine')
    if 'mochila' in X:
        m = mat('mochila', X['mochila'], .6); m2 = mat('mochila2', chars.shade(X['mochila'], .7), .6)
        add(rbox('mochila', (.31, .16, .4), (0, .215+B*.3, Z(.9)), m, .06, 4), 'spine'); add(rbox('bolso', (.22, .06, .16), (0, .305+B*.3, Z(.82)), m2, .03, 3), 'spine')
        for s in (1, -1):
            zs = [1.09, 1.04, .97, .89, .82]
            add(patch('alca', TS, [(s*.095, Z(z)) for z in zs], [(s*.137, Z(z)) for z in zs], m2, .016, .006, nu=2), 'spine')
    if 'colar' in X:
        for i in range(11): t = i/10*2-1; add(ball('perola', TS.front(t*.085, Z(1.09-.075*(1-t*t)), .016), .0125, white, 8, 6), 'spine')
    if 'prancheta' in X: pass

ELENCO2 = {
 'bruno': dict(skin='claro', w=1.02, leg=.01, top='polo', c_top='#4b5f9e', c_leg='#2f3a55', c_tie=None, hair='messy', c_hair='#7a4a22', brow='flat', mouth='flat', glasses='#1d1f2a', badge=False, lid=.5, extras=('barba', 'fone:#35d0a5', 'capuz:#4b5f9e')),
 'neide': dict(skin='medio', w=1.12, belly=.05, leg=-.08, top='shirt', c_top='#7cc4c0', c_leg='#466b78', c_tie=None, hair='slick', c_hair='#b9b6c2', brow='up', mouth='smirk', glasses='#8a4fa3', badge=False, lid=.35, sleeves='short', skirt=True, extras=('avental:#fff3dc', 'coque', 'blush')),
 'valdir': dict(skin='escuro', w=1.3, belly=.05, leg=.07, top='shirt', c_top='#2f3f6b', c_leg='#1f2742', c_tie='#14182a', hair='bald', c_hair='#1c1512', brow='angry', mouth='frown', stache='up', badge=True, lid=.45, extras=('quepe:#2f3f6b',)),
 'kelly': dict(skin='rosado', w=.92, leg=.04, top='suit', c_top='#ec5f93', c_leg='#7a2f56', c_tie=None, c_shoe='#7a2f56', skirt=True, hair='slick', c_hair='#f0c25a', brow='up', mouth='grin', lashes=True, badge=False, lid=.25, extras=('rabo:#38bdf8', 'colar')),
 'enzo': dict(skin='claro', w=.86, leg=-.07, top='polo', c_top='#ff8a3d', c_leg='#3f6fc4', c_tie=None, c_shoe='#e8e8ee', hair='bald', c_hair='#2a1a14', brow='worry', mouth='open', lid=.08, sleeves='short', head=1.06, extras=('bonetras:#e23b34', 'mochila:#38c172', 'blush')),
 'marcos': dict(skin='claro', w=1.02, leg=.1, top='suit', c_top='#8b93a7', c_leg='#6d7488', c_tie='#2f6fde', c_shoe='#2a1a14', hair='slick', c_hair='#d5d8e0', brow='flat', mouth='frown', badge=False, lid=.5, extras=('watch',)),
 'amina': dict(skin='medio', w=.95, leg=.02, top='suit', c_top='#f0e2c8', c_leg='#7b6a94', c_tie=None, c_shoe='#4a3a5c', skirt=True, hair='nenhum', c_hair='#2a1812', brow='worry', mouth='smirk', lashes=True, badge=False, lid=.25, extras=('veu:#1f9a92',)),
 'rai': dict(skin='medio', w=1.14, leg=0, top='shirt', c_top='#5a6f8c', c_leg='#4a5a78', c_tie=None, c_shoe='#a8692f', hair='bald', c_hair='#2a1812', brow='worry', mouth='open', badge=False, lid=.2, extras=('capacete:#ffc02e', 'colete:#ff6a2b', 'barba')),
 'tonho': dict(skin='rosado', w=1.28, belly=.1, leg=-.05, top='shirt', c_top='#fbfaf5', c_leg='#3a4256', c_tie='#e23b34', hair='bald', c_hair='#5a321c', brow='up', mouth='grin', stache='up', badge=False, lid=.3, extras=('toque', 'nose', 'blush', 'avental:#e8eef6')),
 'astro_d': dict(skin='medio', w=1.1, leg=.05, top='shirt', c_top='#58c98a', c_leg='#46b178', c_tie=None, c_shoe='#2a2d3d', hair='messy', c_hair='#1c1512', brow='up', mouth='open', badge=False, lid=.15, glasses='#1d1f2a', extras=('astro',)),
 'astro_e': dict(skin='claro', w=.98, leg=-.05, top='shirt', c_top='#f58ac0', c_leg='#e272aa', c_tie=None, c_shoe='#4b5468', hair='curly', c_hair='#c25a24', brow='worry', mouth='worry', lashes=True, badge=False, lid=.25, extras=('astro',)),
 'chefe_b': dict(skin='escuro', w=1.08, leg=.09, top='suit', c_top='#8a2436', c_leg='#8a2436', c_tie='#ffd23f', c_shoe='#2a1210', hair='curly', c_hair='#1c1512', brow='angry', mouth='smirk', lashes=True, badge=False, lid=.4, extras=('rich',)),
 'chefe_c': dict(skin='claro', w=1.26, belly=.08, leg=.0, top='suit', c_top='#1f6b52', c_leg='#1f6b52', c_tie='#e8b13a', c_shoe='#2a1a14', hair='bald', c_hair='#d5d8e0', brow='angry', mouth='smirk', stache='droop', glasses='#1d1f2a', badge=False, lid=.4, extras=('rich', 'cigar')),
 'chefe_d': dict(skin='medio', w=1.0, leg=.1, top='suit', c_top='#6a3fae', c_leg='#6a3fae', c_tie='#38e0c8', c_shoe='#1d1430', hair='slick', c_hair='#5a2a12', brow='angry', mouth='grin', lashes=True, badge=False, lid=.35, extras=('rich', 'rabo:#ffd23f')),
}

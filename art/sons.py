"""Monta os efeitos do jogo a partir de gravações CC0 (ver assets/sons/CREDITOS.txt).
uso: python3 -I art/sons.py <pasta das gravações> <pasta de saída>
Cada camada: (arquivo, ganho dB, atraso ms, tom, início s, duração s, filtro ffmpeg)."""
import array, math, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
SRC, OUT = sys.argv[1], sys.argv[2]
R = 44100
Y = 'oga/x/yelling_sounds/'; H = 'oga/x/hits/hits/hit%02d.mp3.flac'; F = 'oga/x/sfx_breaking_and_falling/bfh1_'
C = 'oga/x/100-CC0-SFX_0/'; B = 'oga/x/25-CC0-bang-sfx/'; W = 'oga/x/swishes/swish-%d.wav'; L = 'oga/x/sfx_loops/'
V = 'oga/x/sfx_100_v2/sfx100v2_'; K = 'oga/x/kenney_interfaceSounds/'; P = 'oga/x/kenney_casino-audio/'
G = 'oga/x/RPGsounds_Kenney/'; M = 'oga/x/RPG_Voice_Starter_Pack/'; Z = 'bsb/'

def l(f, db=0, ms=0, tom=1.0, ini=None, dur=None, fx=''): return (f, db, ms, tom, ini, dur, fx)
S = {}   # nome: (volume alvo dB, duração máx, [variações])
S['chute'] = (-9, .55, [[l(H % a), l(F + 'wood_hit_0%d.ogg' % b, -3, 0, .8), l(F + 'hit_%02d.ogg' % c, -9)]
    for a, b, c in [(19,1,8),(20,2,6),(22,1,9),(24,3,8),(33,2,5),(34,1,6),(23,3,9)]])
S['chute_forte'] = (-7, .9, [[l(H % a, 0, 0, .88), l(B + 'bang_03.ogg', -4, 0, .9), l(F + 'breaking_0%d.ogg' % b, -10, 15)] for a, b in [(35,1),(27,2),(21,3)]])
S['vento_pe'] = (-15, .4, [[l(W % a, 0, 0, .62)] for a in (7, 9, 4, 3)])
S['grito'] = (-13, 2.0, [[l(Y + n + '.wav')] for n in '3yell1 3yell2 3yell6 3yell9 3yell10 3yell15 yell10 yell11 yell2 yell4 yell5 2yell3 2yell8 3yell12'.split()])
S['grito_f'] = (-14, 1.0, [[l(M + n + '.wav', 0, 0, t)] for n, t in [('damaged1',.95),('damaged2',.9),('damaged3',.92),('healed2',1.05),('attack3',.9)]])
S['wilhelm'] = (-12, 1.3, [[l(Z + '0477.ogg')]])
S['ai'] = (-14, .6, [[l(Y + n + '.wav')] for n in '1yell10 1yell13 1yell14 3yell4 3yell8 yell7 yell12 3grunt5 2yell10'.split()])
S['moeda'] = (-15, .4, [[l(P + 'chips-collide-%d.ogg' % a, -2, 0, 1.25), l(G + 'handleCoins.ogg', 0, 12, 1.1 + .06 * b)] for a, b in [(1,2),(2,3),(3,5),(4,1)]])
S['ouro'] = (-11, 1.2, [[l(C + 'bell_01.ogg', -4, 0, 1.2), l(G + 'handleCoins.ogg', 0, 60, 1.1)]])
S['compra'] = (-10, 1.3, [[l(F + 'metal_hit_0%d.ogg' % a, -10), l(C + 'bell_01.ogg', 0, 70, t), l(G + 'handleCoins.ogg', -2, 130), l(C + 'door_close_03.ogg', -8, 0, 1.2)] for a, t in [(2,1.0),(4,1.04),(6,.97)]])
S['negado'] = (-15, .35, [[l(K + 'error_004.ogg')], [l(K + 'error_004.ogg', 0, 0, .95)]])
S['clique'] = (-15, .2, [[l(K + 'click_001.ogg')], [l(K + 'select_002.ogg')]])
S['passar'] = (-22, .1, [[l(K + 'tick_001.ogg')]])
S['novo'] = (-13, .8, [[l(K + 'maximize_006.ogg', -8), l(K + 'confirmation_002.ogg', 0, 90)]])
S['totem'] = (-11, 1.1, [[l(F + 'wood_hit_01.ogg', 0, 0, .7), l(F + 'metal_falling_01.ogg', -6, 30, .8), l(B + 'bang_10.ogg', -6)]])
S['fala'] = (-20, .08, [[l(K + n + '.ogg', 0, 0, .8, fx='lowpass=2600')] for n in ('pluck_001', 'pluck_002', 'drop_002')])
S['mola'] = (-11, 1.0, [[l(Z + '%d.ogg' % n)] for n in (2277, 2278, 2279, 2280, 2282, 2283, 2284)])
S['luva'] = (-8, 1.2, [[l(H % a, 0, 0, .85), l(Z + '%d.ogg' % n, -3, 30), l(F + 'wood_hit_01.ogg', -3, 0, .7)] for a, n in [(20,2277),(27,2278),(34,2281),(21,2282)]])
S['bola'] = (-9, .9, [[l(C + 'metal_%02d.ogg' % a, 0, 0, .75), l(H % b, -2, 0, .85), l(F + 'wood_hit_02.ogg', -4, 0, .8)] for a, b in [(7,28),(10,33),(6,35),(8,20)]])
S['catapulta'] = (-9, 1.2, [[l(F + 'wood_hit_0%d.ogg' % a, 0, 0, .8), l(C + 'spring_%02d.ogg' % b, -3, 10, .8), l(W % 9, -6, 60, .5)] for a, b in [(1,1),(3,2),(2,7)]])
S['range'] = (-17, .9, [[l(G + 'creak1.ogg')], [l(G + 'creak2.ogg')]])
S['canhao'] = (-6, 1.6, [[l(B + 'cannon_0%d.ogg' % a, 0, 0, .85), l(B + 'bang_%02d.ogg' % b, -3, 0, .7), l(F + 'rock_falling_01.ogg', -16, 180)] for a, b in [(1,3),(2,10),(4,3)]])
S['explosao'] = (-7, 1.8, [[l(B + 'bang_%02d.ogg' % a, 0, 0, .75), l(C + 'explosion.ogg', -2, 0, .9), l(F + 'falling_0%d.ogg' % b, -14, 200)] for a, b in [(6,1),(1,2),(9,7)]])
S['gosma'] = (-13, .8, [[l(C + 'splash_0%d.ogg' % a), l(C + 'plop_0%d.ogg' % a, -4)] for a in (1, 2)])
S['parede'] = (-5, 2.8, [[l(B + 'bang_06.ogg', 0, 0, .6), l(C + 'explosion.ogg', -1, 0, .75), l(F + 'rock_breaking_01.ogg', -3, 60, .85), l(F + 'rock_falling_01.ogg', -6, 350, .9),
    l(F + 'rock_falling_03.ogg', -7, 650), l(F + 'falling_01.ogg', -8, 500), l(F + 'wood_falling_01.ogg', -9, 900), l(F + 'rock_falling_09.ogg', -12, 1250), l(F + 'rock_falling_05.ogg', -14, 1600)]])
S['vidro'] = (-7, 2.4, [[l(Z + '0148.ogg'), l(F + 'glass_breaking_01.ogg', -3), l(F + 'glass_breaking_04.ogg', -5, 40), l(F + 'glass_falling_02.ogg', -9, 420), l(F + 'glass_falling_04.ogg', -10, 760), l(F + 'glass_falling_01.ogg', -13, 1150)]])
S['vidrinho'] = (-17, .8, [[l(F + 'glass_falling_0%d.ogg' % a)] for a in (1, 2, 3, 4)])
S['aspirar'] = (-14, 1.1, [[l(V + 'air_02.ogg', 0, 0, .7, fx='areverse')], [l(V + 'air_02.ogg', 0, 0, .8, fx='areverse')]])
S['cuspir'] = (-10, .5, [[l(C + 'plop_01.ogg', 0, 0, .8), l(V + 'air_03.ogg', -8), l(B + 'bang_10.ogg', -8)], [l(C + 'plop_01.ogg', 0, 0, .95), l(V + 'air_03.ogg', -9, 0, .9)]])
S['drone'] = (-15, 1.0, [[l(V + 'air_02.ogg', 0, 0, .9, fx='areverse'), l(F + 'metal_hit_03.ogg', -14, 500, 1.2)]])
S['bota'] = (-10, .5, [[l(F + 'metal_hit_0%d.ogg' % a, 0, 0, .8), l(F + 'wood_hit_01.ogg', -6, 0, .7)] for a in (1, 3)])
S['perna_robo'] = (-11, .6, [[l(V + 'metal_hit_0%d.ogg' % a, 0, 0, 1.1), l(V + 'air_03.ogg', -5, 20, 1.3)] for a in (1, 2)])
S['pezao'] = (-8, .8, [[l(H % a, 0, 0, .55), l(C + 'slam_0%d.ogg' % b, -5, 0, .7), l(C + 'splash_01.ogg', -16, 20, 1.3)] for a, b in ((35, 2), (27, 5))])
S['nuclear'] = (-7, 1.5, [[l(B + 'bang_%02d.ogg' % a, 0, 0, .6), l(C + 'explosion.ogg', -3, 20, .7), l(F + 'falling_01.ogg', -16, 250)] for a in (3, 6)])
S['laser'] = (-14, 1.5, [[l(L + 'weird_01.ogg', 0, 0, 1.3, .2, 1.8, 'lowpass=4000'), l(V + 'air_01.ogg', -4)]])
S['flutuar'] = (-14, 1.6, [[l(K + 'maximize_009.ogg', 0, 0, .5), l(V + 'air_01.ogg', -5, 0, .6)]])
S['planeta'] = (-7, 2.5, [[l(B + 'bang_06.ogg', 0, 0, .45), l(C + 'explosion.ogg', -2, 40, .5), l(F + 'rock_falling_01.ogg', -9, 300, .7)]])
S['decolagem'] = (-7, 7.0, [[l(B + 'bang_03.ogg', 0, 0, .5), l(L + 'noise_01.ogg', -2, 0, .5, 0, 5.0, 'lowpass=2200'), l(F + 'rock_falling_01.ogg', -8, 500, .7), l(F + 'rock_falling_03.ogg', -9, 1300, .7)]])
S['nivel'] = (-9, 2.2, [[l(B + 'bang_10.ogg', -4, 0, .7), l(C + 'gong_02.ogg', -4, 0, 1.2), l(K + 'confirmation_002.ogg', -2, 150, .8), l(G + 'handleCoins.ogg', -6, 250)]])
S['foguete'] = (-7, 5.0, [[l(B + 'bang_03.ogg', 0, 0, .6), l(L + 'noise_01.ogg', -4, 0, .55, 0, 3.0, 'lowpass=2500'), l(B + 'bang_10.ogg', -4, 120, .5)]])
S['robo'] = (-12, .5, [[l(H % a, 0, 0, 1.25), l(F + 'metal_hit_0%d.ogg' % b, -6)] for a, b in [(10,1),(14,3),(13,6)]])
S['telefone'] = (-13, 1.05, [[l(Z + '3301.ogg', 0, 0, 1.0, .26, 1.05, 'lowpass=5000')]])
S['rosquinha'] = (-12, .5, [[l(W % 7, 0, 0, .7), l(C + 'plop_02.ogg', -10)]])
S['passo'] = (-20, .28, [[l(G + 'footstep0%d.ogg' % a)] for a in range(10)])
S['pulo'] = (-18, .35, [[l(G + 'cloth1.ogg'), l(W % 5, -8, 0, .6)]])
S['cair'] = (-14, .4, [[l(F + 'wood_hit_01.ogg', 0, 0, .9), l(G + 'footstep01.ogg', -4)], [l(F + 'wood_hit_02.ogg'), l(G + 'footstep03.ogg', -4)]])
S['papel'] = (-19, .7, [[l(C + 'paper_01.ogg')], [l(C + 'paper_02.ogg')], [l(P + 'card-fan-1.ogg')], [l(P + 'card-shuffle.ogg', 0, 0, 1.0)]])
S['elevador'] = (-16, 1.2, [[l(C + 'bell_03.ogg', 0, 0, .8)]])
S['aplauso'] = (-10, 6.5, [[l(Z + '2363.ogg')]])
S['suspense'] = (-7, 2.2, [[l(C + 'gong_01.ogg', -2, 0, .5), l(B + 'bang_03.ogg', 0, 0, .55)]])
S['titulo'] = (-6, 1.8, [[l(B + 'bang_06.ogg', 0, 0, .6), l(C + 'gong_01.ogg', -6, 0, .7), l(H % 34, 0, 0, .7)]])
# contínuos: (volume, duração, arquivo, tom, início, filtro)
LOOPS = {'soprador': (-23, 3.0, Z + '0721.ogg', 1.0, 5.0, 'highpass=110,lowpass=2200,lowpass=3000'), 'turbina': (-18, 3.0, L + 'noise_03.ogg', .6, 0, 'lowpass=3500'),
    'esteira': (-22, 2.4, L + 'machine_08.ogg', 1.0, 0, 'lowpass=2500'), 'cidade': (-28, 14, V + 'loop_highway.ogg', 1.0, 0, 'lowpass=3000'),
    'drone': (-24, 3.0, L + 'machine_08.ogg', 2.0, 0, 'lowpass=3200,tremolo=f=22:d=.5'), 'buraco': (-24, 4.0, V + 'loop_ambient_02.ogg', .6, 0, 'lowpass=900')}

def pcm(f, tom=1.0, ini=None, dur=None, fx=''):
    c = ['ffmpeg', '-v', 'error']
    if ini is not None: c += ['-ss', str(ini)]
    if dur: c += ['-t', str(dur)]
    a = ['aformat=channel_layouts=mono', 'aresample=%d' % R]
    if tom != 1: a += ['asetrate=%d' % (R * tom), 'aresample=%d' % R]
    if fx: a.append(fx)
    r = subprocess.run(c + ['-i', os.path.join(SRC, f), '-af', ','.join(a), '-f', 'f32le', '-'], capture_output=True)
    x = array.array('f'); x.frombytes(r.stdout[:len(r.stdout) // 4 * 4])
    assert len(x) > 200, (f, r.stderr[-300:])
    return x

def apara(x):   # corta o silêncio antes do ataque: som tem que sair junto com a imagem
    pk = max(map(abs, x)); i = next(i for i, v in enumerate(x) if abs(v) > pk * .07)
    i = max(0, i - 90); return [v / pk for v in x[i:]]

def forca(x, w=2205):   # RMS da janela de 50 ms mais forte
    return max(math.sqrt(sum(v * v for v in x[i:i + w]) / w) for i in range(0, max(1, len(x) - w), w)) or 1e-9

def grava(x, nome):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '6',
        '-map_metadata', '-1', os.path.join(OUT, nome + '.ogg')], input=array.array('f', x).tobytes(), check=True)

def um(a):
    nome, alvo, mx, cam = a
    n = int(mx * R); y = [0.0] * n; fim = 0
    for f, db, ms, tom, ini, dur, fx in cam:
        x = apara(pcm(f, tom, ini, dur, fx)); g = 10 ** (db / 20); o = int(ms * R / 1000)
        k = min(len(x), n - o); fim = max(fim, o + k)
        for i in range(k): y[o + i] += x[i] * g
    y = y[:fim]
    pk = max(map(abs, y)); t = next(i for i in range(len(y) - 1, 0, -1) if abs(y[i]) > pk * .008); y = y[:t + 1]   # tira cauda muda
    q = min(int(.12 * R), len(y) // 3)
    if len(y) > n * .98: q = max(q, len(y) // 4)
    for i in range(q): y[-1 - i] *= (i / q)
    for i in range(60): y[i] *= i / 60
    g = min(10 ** (alvo / 20) / forca(y), 1.05 / max(map(abs, y)))   # estalo curto não pode virar distorção
    y = [v * g for v in y]
    y = [v if abs(v) < .7 else math.copysign(.7 + .25 * math.tanh((abs(v) - .7) / .25), v) for v in y]   # limitador suave
    grava(y, nome); return nome, len(y) / R, max(map(abs, y))

def loop(a):
    nome, (alvo, dur, f, tom, ini, fx) = a
    x = pcm(f, tom, ini or None, None, fx)
    while len(x) < (dur + .5) * R:   # gravação já é um laço: emenda nela mesma
        x = x + x
    n = int(dur * R); c = int(.4 * R)
    x = x[4410:] if f.startswith('bsb') else x
    y = [x[i] for i in range(n)]
    for i in range(c):   # cruza a cauda com o começo para não dar estalo
        k = i / c; y[i] = x[i] * math.sqrt(k) + x[n + i] * math.sqrt(1 - k)
    g = 10 ** (alvo / 20) / forca(y, 22050); y = [max(-.95, min(.95, v * g)) for v in y]
    grava(y, 'laco_' + nome); return 'laco_' + nome, dur, max(map(abs, y))

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    t = [('%s_%d' % (n, i), a, d, v) for n, (a, d, vs) in S.items() for i, v in enumerate(vs)]
    with ProcessPoolExecutor(6) as p:
        r = list(p.map(um, t)) + list(p.map(loop, LOOPS.items()))
    print(len(r), 'sons;', ' '.join('%s:%.2fs/%.2f' % x for x in r))

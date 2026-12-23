"""Compõe as duas músicas do jogo (elevador e expediente). Uso: python3 musica.py <elevador|expediente>"""
import math, random, struct, sys, wave, subprocess, os
R = 22050; rnd = random.Random(4); which = sys.argv[1]; T = 2*math.pi
hz = lambda m: 440*2**((m-69)/12)
cache = {}
def note(kind, m, d):
    k = (kind, m, round(d, 3))
    if k in cache: return cache[k]
    f = hz(m); tail = {'viola': .5, 'vibra': 1.2, 'baixo': .15, 'clav': .08, 'assobio': .15, 'metal': .12}[kind]; n = int((d+tail)*R); o = [0.]*n
    for i in range(n):
        t = i/R; rel = 1 if t < d else math.exp(-(t-d)*6/tail); a = min(1, t*250)
        if kind == 'viola': v = (math.sin(T*f*t)*math.exp(-t*3)+.5*math.sin(T*2*f*t)*math.exp(-t*5)+.3*math.sin(T*3*f*t)*math.exp(-t*8)+.14*math.sin(T*5*f*t)*math.exp(-t*14))*.5
        elif kind == 'vibra': v = (math.sin(T*f*t)+.25*math.sin(T*4*f*t)*math.exp(-t*7))*math.exp(-t*1.8)*(1+.22*math.sin(T*5.2*t))*.5
        elif kind == 'baixo': v = (math.sin(T*f*t)+.45*math.sin(T*2*f*t)*math.exp(-t*5)+.2*math.sin(T*3*f*t)*math.exp(-t*8))*math.exp(-t*1.6)*.7
        elif kind == 'clav': v = sum(math.sin(T*f*h*t)/h*math.exp(-t*(5+h*2)) for h in (1, 2, 3, 4, 5, 7))*.45
        elif kind == 'assobio': v = math.sin(T*f*t+.09*f/60*math.sin(T*5.5*t)*min(1, t*4))*.42; a = min(1, t*35)
        else: v = sum(math.sin(T*f*h*t+.03*h*math.sin(T*5*t))/h for h in (1, 2, 3, 4, 5, 6))*.3*(.6+.4*math.exp(-t*8)); a = min(1, t*60)
        o[i] = v*a*rel
    cache[k] = o; return o
def drum(kind):
    if kind in cache: return cache[kind]
    n = int({'bumbo': .22, 'caixa': .18, 'chim': .05, 'ganza': .07, 'aro': .05}[kind]*R); o = []; p = 0
    for i in range(n):
        t = i/R; w = rnd.uniform(-1, 1)
        o.append({'bumbo': lambda: math.sin(T*(52*t+3.2*(1-math.exp(-t*32))))*math.exp(-t*14)*.95, 'caixa': lambda: (w*.55*math.exp(-t*22)+math.sin(T*190*t)*.4*math.exp(-t*28)), 'chim': lambda: (w-p)*.28*math.exp(-t*85), 'ganza': lambda: (w-p)*.2*math.sin(math.pi*t/.07), 'aro': lambda: math.sin(T*1700*t)*math.exp(-t*110)*.4}[kind]()); p = w
    cache[kind] = o; return o
bpm = 112 if which == 'elevador' else 122; beat = 60/bpm; bars = 16; L = int(bars*4*beat*R); mix = [0.]*L
def put(buf, b, g):
    s = int(b*beat*R)
    for i, v in enumerate(buf): mix[(s+i) % L] += v*g
if which == 'elevador':
    ch = [((60, 64, 67, 71), 36), ((61, 64, 67, 69), 33), ((60, 62, 65, 69), 38), ((59, 62, 65, 67), 31)]*2+[((60, 64, 65, 69), 41), ((60, 63, 65, 70), 34), ((59, 62, 64, 67), 40), ((61, 64, 67, 69), 33), ((60, 62, 65, 69), 38), ((59, 62, 65, 67), 31), ((60, 64, 67, 71), 36), ((59, 62, 65, 67), 31)]
    mel = [[(0, 76, 1), (1, 79, .5), (1.5, 83, 1.5), (3.5, 81, .5)], [(.5, 79, .5), (1, 76, 1), (2.5, 73, 1.5)], [(0, 74, 1), (1, 77, .5), (1.5, 81, 1.5), (3.5, 79, .5)], [(.5, 77, .5), (1, 74, 2.5)]]
    mel += [[(0, 76, .5), (.5, 79, .5), (1, 83, 1), (2.5, 84, .5), (3, 83, 1)], [(0, 81, 1.5), (2, 79, .5), (2.5, 76, 1.5)], [(0, 77, .5), (.5, 81, .5), (1, 84, 1.5), (3, 83, .5), (3.5, 81, .5)], [(0, 79, 3)]]
    mel += [[(0, 81, 1.5), (1.5, 84, 1), (2.5, 81, 1.5)], [(0, 80, 1.5), (1.5, 82, 1), (2.5, 77, 1.5)], [(0, 79, 1.5), (1.5, 83, 1), (2.5, 79, 1.5)], [(0, 76, 1), (1.5, 73, 2)], [(0, 77, .5), (.5, 74, .5), (1, 77, .5), (1.5, 81, 2)], [(0, 79, .5), (.5, 77, .5), (1, 74, 2)], [(0, 76, 1.5), (1.5, 72, 2.5)], []]
    for b, ((c, r), ms) in enumerate(zip(ch, mel)):
        for t in ((0, 1.5, 3) if b % 2 == 0 else (.5, 2, 3.5)):
            for j, m in enumerate(c): put(note('viola', m, .7*beat), b*4+t+j*.012, .19)
        for t, m, d in ((0, r, 1.4), (1.5, r+7, .4), (2, r+7, 1.4), (3.5, r, .4)): put(note('baixo', m, d*beat), b*4+t, .42)
        for t, m, d in ms: put(note('vibra', m, d*beat), b*4+t, .34)
        for t in range(8): put(drum('ganza'), b*4+t/2, .5 if t % 2 else .3)
        for t in ((0, 1.5, 3) if b % 2 == 0 else (1, 2.5)): put(drum('aro'), b*4+t, .3)
else:
    ch = [((57, 60, 64, 67), 33), ((57, 60, 62, 66), 38), ((57, 60, 65, 69), 41), ((56, 59, 62, 64), 40)]*4
    A = [[(0, 76, .5), (.75, 76, .25), (1.5, 74, .5), (2, 72, .5), (2.5, 74, .5), (3, 69, 1)], [(.5, 69, .25), (1, 72, .5), (1.5, 74, .5), (2, 78, 1.5)], [(0, 77, .5), (.75, 77, .25), (1.5, 76, .5), (2, 72, .5), (2.5, 69, .5), (3, 72, 1)], [(0, 71, .5), (.5, 74, .5), (1, 76, 2)]]
    BB = [[(0, 81, 1), (1.5, 79, .5), (2, 76, 1.5)], [(0, 78, 1), (1.5, 76, .5), (2, 74, 1.5)], [(0, 77, .5), (.5, 81, .5), (1, 84, 1), (2.5, 81, 1)], [(0, 80, .5), (.5, 83, .5), (1, 80, .5), (1.5, 76, 2)]]
    for b in range(bars):
        c, r = ch[b]; sec = b//4
        for t, m, d in ((0, 0, .5), (.75, 0, .2), (1.5, 12, .3), (2, 0, .3), (2.5, 7, .4), (3.25, 10, .2), (3.5, 12, .3)): put(note('baixo', r+m, d*beat), b*4+t, .5)
        for t in (.5, 1.25, 2.5, 3.25):
            for m in c: put(note('clav', m+(12 if t == 3.25 else 0), .16*beat), b*4+t, .085)
        for t in (0, 1.75, 2.5): put(drum('bumbo'), b*4+t, .62)
        for t in (1, 3): put(drum('caixa'), b*4+t, .42)
        if b % 4 == 3:
            for t in (3.5, 3.75): put(drum('caixa'), b*4+t, .3)
        for t in range(8): put(drum('chim'), b*4+t/2, .5 if t % 2 else .32)
        src = {0: A, 1: A, 2: BB, 3: A}[sec]
        for t, m, d in src[b % 4]:
            put(note('assobio', m, d*beat*.92), b*4+t, .24 if sec != 1 else .15)
            if sec in (1, 3): put(note('metal', m-12, d*beat*.8), b*4+t, .13)
pk = max(abs(v) for v in mix); print(which, 'pico', round(pk, 2), 'seg', L/R)
w = '/tmp/%s.wav' % which
with wave.open(w, 'wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes(b''.join(struct.pack('<h', int(math.tanh(v/pk*1.25)/math.tanh(1.25)*27000)) for v in mix))
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-i', w, '-c:a', 'libvorbis', '-q:a', '5', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'musica', which+'.ogg')], check=True)

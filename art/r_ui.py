"""Ícones dos upgrades e logo do jogo (PNG com fundo transparente)."""
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from props4 import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'ui')
what = sys.argv[-1]
def clear():
    for o in list(bpy.context.scene.collection.objects): 
        if o.type == 'MESH': bpy.data.objects.remove(o)
reset(); mats()
if what == 'logo':
    wh, wd = mat('lgb', '#fff8ea', .35, coat=.6), mat('lgs', '#e23b34', .4, coat=.5); ye = mat('lga', '#ffc42e', .3, coat=.7); nv = mat('lgn', '#1b1f3a', .6)
    def line(s, size, m, x, z, rot, y=0):
        for k, (mm, off, dep, bev, dy) in enumerate(((m, 0, .13, .03, 0), (wd, .035*min(1, size/1.7), .22*min(1, size/1.7+.2), .02, .2), (nv, .1*min(1, size/1.7), .1, .03, .42))):
            t = txt(s, size, dep, mm, bev, off, 4, 1.0); xf(t, (x, y+dy, z), Q, 0, 0); t.data.transform(Matrix.Translation((x, 0, z)) @ Matrix.Rotation(-rot, 4, 'Y') @ Matrix.Translation((-x, 0, -z)))
    line('DEMITA', 1.75, wh, -.35, 1.62, .05); line('1 MILHÃO', 2.0, ye, .1, .05, .05, -.15); line('DE FUNCIONÁRIOS', .78, wh, .3, -1.42, .05)
    sh = shoe(); sh.data.transform(Matrix.Translation((2.75, -.7, 1.6)) @ Matrix.Rotation(-.15, 4, 'X') @ Matrix.Rotation(-Q-.15, 4, 'Z') @ Matrix.Rotation(-.75, 4, 'X') @ Matrix.Scale(1.25, 4))
    stage(target=(0, 0, .2), dist=17, cam=(-.12, -1, .1), lens=68, key=2.0, size=(1500, 860), samples=32, floor=False); bpy.context.scene.render.film_transparent = True; bpy.context.scene.view_settings.view_transform = 'Standard'; bpy.context.scene.view_settings.look = 'None'; render(os.path.join(OUT, 'logo.png'))
else:
    first = True
    for n, f in (__import__('props6').MENU_ICONS if what == 'menu' else (NEW_ICONS if what == 'novos' else ICONS)).items():
        clear(); o = f(); vs = [v.co.copy() for v in o.data.vertices]; lo = V(*[min(v[i] for v in vs) for i in range(3)]); hi = V(*[max(v[i] for v in vs) for i in range(3)]); c = (lo+hi)/2; d = V(-.55, -1, .45).normalized()
        if n in ('ufo',): d = V(-.2, -1, -.02).normalized()
        if n == 'area': d = V(-1, -.25, .35).normalized()
        if n == 'final': d = V(-.3, -1, .8).normalized()
        if n == 'glove': d = V(-1.3, -.8, .4).normalized()
        q = d.to_track_quat('Z', 'Y'); ext = max(max(abs((q.inverted() @ (v-c))[i]) for v in vs) for i in (0, 1)); o.data.transform(Matrix.Scale(1/ext, 4) @ Matrix.Translation(-c))
        if first: stage(target=(0, 0, 0), dist=10, cam=d, lens=70, key=1.6, size=(192, 192), samples=24, floor=False); first = False
        camera((0, 0, 0), 10, d, 70); bpy.context.scene.camera.data.type = 'ORTHO'; bpy.context.scene.camera.data.ortho_scale = 2.12
        bpy.context.scene.render.film_transparent = True; render(os.path.join(OUT, 'ic_%s.png' % n))

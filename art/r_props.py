import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from props import *
reset(); mats()
for n, x, y, r in (('mesa', -2.6, -.6, 205), ('cadeira', -2.9, .75, 150), ('planta', -4.3, .3, 0), ('lixeira', -3.95, -.9, 0), ('bebedouro', -1.1, .7, 12), ('arquivo', -.35, .8, 10), ('copiadora', .75, .6, -12), ('totem', 2.2, .7, -14), ('luva', .75, -1.5, 55), ('perna_chefe', -.7, -1.1, 70), ('divisoria', 4.0, .4, -20)):
    o = ALL[n](); o.location = (x, y, {'luva': .55, 'perna_chefe': .35}.get(n, 0)); o.rotation_euler.z = math.radians(r); print(n, sum(len(p.vertices)-2 for p in o.data.polygons))
stage(bg='#a9c4d6', target=(-.1, 0, .85), dist=13, cam=(0, -1, .32), lens=62, key=2.2, size=(1500, 640), samples=20)
render('/tmp/props.png')

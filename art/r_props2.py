import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from props2 import *
reset(); mats()
for n, x, y, z, r, k in (('catapulta', -5.2, 1, 0, 35, 1), ('catapulta_braco', -5.2, 1, 1.6, 35, 1), ('ventilador', -1.6, 1.8, 0, 20, 1), ('ventilador_helice', -1.6, 1.8, 1.7, 20, 1), ('robo', -3.2, -1.3, 0, 15, 1), ('robo', .2, -1.2, 0, -30, 1), ('canhao', 2.0, .9, 0, -40, 1), ('disco', 1.4, 3.5, 4.0, 0, .75), ('bola', 4.9, .9, 4.4, 0, 1), ('soprador', -1.4, -1.8, .4, 60, 1.3), ('rosquinhas', 1.5, -2, 0, 10, 1.3), ('coroa', 3.1, -1.9, 0, 0, 2), ('aspirador', -3.6, 4, 1.4, -50, .9), ('foguete', 6.9, 3.2, 0, 0, .42)):
    o = ALL2[n](); o.location = (x, y, z); o.rotation_euler.z = math.radians(r); o.scale = (k, k, k); print(n, sum(len(p.vertices)-2 for p in o.data.polygons))
    if n == 'catapulta_braco': o.rotation_euler.x = -.35
stage(bg='#a9c4d6', target=(.4, 0, 2.0), dist=19, cam=(0, -1, .2), lens=55, key=5, size=(1600, 800), samples=20)
render('/tmp/props2.png')

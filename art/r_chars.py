import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from chars import *
reset()
P = {'cleber': dict(REST, head=(0, 0, 8)), 'sandra': dict(armL=(0, 40, 0), armR=(-20, -36, 0), foreR=(-70, 0, 35), head=(0, 4, 0)),
     'chefe': dict(armL=(0, 20, 0), foreL=(-10, 85, 0), armR=(0, -20, 0), foreR=(-10, -85, 0), head=(4, 0, 0)), 'jorge': dict(REST, head=(6, 0, -6)), 'paula': dict(REST, armR=(0, 55, 0), foreR=(0, 40, 0), head=(0, -6, 0))}
only = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
names = ['cleber', 'sandra', 'chefe', 'jorge', 'paula']
for i, n in enumerate(names):
    a = build(n, **CAST[n]); a.location.x = (i-2)*.92; pose(a, **P[n])
    print(n, sum(len(p.vertices)-2 for p in a.children[0].data.polygons), 'tris')
stage(target=(0, 0, .88), dist=8.6, size=(1360, 608), samples=20); render('/tmp/elenco.png')
bpy.context.scene.render.resolution_x = 900; bpy.context.scene.render.resolution_y = 540
camera((0, 0, 1.38), 3.4, (.0, -1, .05), 62); render('/tmp/rosto.png')

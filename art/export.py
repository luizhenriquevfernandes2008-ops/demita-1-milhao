"""Gera assets/modelos/*.glb. Cores viram uma paleta única: um material (e um draw call) por modelo."""
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from chars import *; import props, props2, props3, props4; props.ALL.update(props2.ALL2); props.ALL.update(props3.ALL3); props.ALL.update(props4.ALL4)
import props5; SO5 = sys.argv[-1] == 'predios'; props.ALL.update(props5.ALL5)
if SO5: props.ALL.clear(); props.ALL.update(props5.ALL5); CAST.clear()
import props6; props.ALL.update(props6.ALL6)
if sys.argv[-1].startswith('so='):   # exporta só alguns: so=a,b,c
    SO5 = True; q = sys.argv[-1][3:].split(',')
    for d in (props.ALL, CAST):
        for k in list(d):
            if k not in q: del d[k]
reset(); props.mats()
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'modelos'); os.makedirs(OUT, exist_ok=True)
items = [(n, f()) for n, f in props.ALL.items()] + [(n, build(n, **c)) for n, c in CAST.items()]
N = 24; C = 4; pal = {}
def meshes(o): return [o] if o.type == 'MESH' else [c for c in o.children if c.type == 'MESH']
for _, o in items:
    for me in meshes(o):
        for m in me.data.materials:
            if m['pal'][6] >= 1 and m.name not in pal: pal[m.name] = (len(pal), list(m['pal']))
assert len(pal) <= N*N, len(pal)
srgb = lambda x: x*12.92 if x <= .0031308 else 1.055*x**(1/2.4)-.055
def image(name, fn, cs):
    im = bpy.data.images.new(name, N*C, N*C); im.colorspace_settings.name = cs; px = [0., 0., 0., 1.]*(N*C)**2
    for i, p in pal.values():
        for y in range(C):
            for x in range(C):
                q = ((i//N*C+y)*N*C+i % N*C+x)*4; px[q:q+3] = fn(p)
    im.pixels = px; im.pack(); return im
A = image('paleta_cor', lambda p: [srgb(c) for c in p[:3]], 'sRGB'); R = image('paleta_orm', lambda p: [1, p[3], p[4]], 'Non-Color'); E = image('paleta_luz', lambda p: [srgb(c) if p[5] else 0 for c in p[:3]], 'sRGB')
def palmat(name, em):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    def tex(im): t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; t.interpolation = 'Closest'; return t.outputs['Color']
    nt.links.new(tex(A), b.inputs['Base Color']); s = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(tex(R), s.inputs[0]); nt.links.new(s.outputs['Green'], b.inputs['Roughness']); nt.links.new(s.outputs['Blue'], b.inputs['Metallic'])
    if em: nt.links.new(tex(E), b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = 1.5
    return m
PM, PE = palmat('paleta', False), palmat('paleta_luz', True)
for n, o in items:
    for me in meshes(o):
        if n in CAST:
            bpy.context.view_layer.objects.active = me; d = me.modifiers.new('d', 'DECIMATE'); d.ratio = 1 if n == 'dev' else .8 if n.startswith('chefe') else .5; bpy.ops.object.modifier_move_to_index(modifier='d', index=0); bpy.ops.object.modifier_apply(modifier='d')
        D = me.data; ms = list(D.materials); idx = [p.material_index for p in D.polygons]; em = any(m['pal'][5] for m in ms)
        uv = D.uv_layers.new(name='UVMap') if not D.uv_layers else D.uv_layers[0]
        trans = [m for m in ms if m['pal'][6] < 1]
        for p, i in zip(D.polygons, idx):
            m = ms[i]; k = pal[m.name][0] if m.name in pal else 0
            for l in p.loop_indices: uv.data[l].uv = ((k % N+.5)/N, (k//N+.5)/N)
        D.materials.clear(); D.materials.append(PE if em else PM)
        for m in trans: D.materials.append(m)
        for p, i in zip(D.polygons, idx): p.material_index = trans.index(ms[i])+1 if ms[i] in trans else 0
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    for c in o.children: c.select_set(True)
    f = os.path.join(OUT, n+'.glb'); bpy.ops.export_scene.gltf(filepath=f, export_format='GLB', use_selection=True, export_animations=False, export_skins=True)
    print('GLB', n, sum(len(p.vertices)-2 for me in meshes(o) for p in me.data.polygons), 'tris', os.path.getsize(f)//1024, 'KB')
    if n in CAST and n != 'dev' and not n.startswith('chefe'):   # versão leve para a multidão
        me = meshes(o)[0]; bpy.context.view_layer.objects.active = me; keep = me.data.copy()
        d = me.modifiers.new('d', 'DECIMATE'); d.ratio = .35; bpy.ops.object.modifier_move_to_index(modifier='d', index=0); bpy.ops.object.modifier_apply(modifier='d')
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, n+'_leve.glb'), export_format='GLB', use_selection=True, export_animations=False, export_skins=True)
        print('GLB', n+'_leve', sum(len(p.vertices)-2 for p in me.data.polygons)); me.data = keep
SO5 or bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, '..', '..', 'art', 'modelos.blend'))

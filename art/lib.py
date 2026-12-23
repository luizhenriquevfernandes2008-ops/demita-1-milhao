"""Ferramentas de modelagem: lofts suaves, faixas projetadas em superfícies, materiais e render."""
import bpy, math, random
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

def V(*a): return Vector(a)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def hexc(h):
    h = h.lstrip('#'); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c] + [1]

def mat(name, color, rough=.6, metal=0., emit=0., alpha=1., sss=0., coat=0.):
    key = f"{name}_{color.lstrip('#')}"
    m = bpy.data.materials.get(key)
    if m: return m
    m = bpy.data.materials.new(key); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    c = hexc(color)
    b.inputs['Base Color'].default_value = c
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    b.inputs['Alpha'].default_value = alpha
    b.inputs['Subsurface Weight'].default_value = sss
    b.inputs['Subsurface Radius'].default_value = (.06, .025, .015)
    b.inputs['Coat Weight'].default_value = coat
    if emit:
        b.inputs['Emission Color'].default_value = c
        b.inputs['Emission Strength'].default_value = emit
    m['pal'] = [c[0], c[1], c[2], rough, metal, emit, alpha]
    return m

def obj(name, verts, faces, m, smooth=True, parent=None):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if m: me.materials.append(m)
    for p in me.polygons: p.use_smooth = smooth
    if parent: o.parent = parent
    return o

def apply_mods(o):
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); old = o.data
    o.modifiers.clear(); o.data = me; bpy.data.meshes.remove(old)
    return o

def subd(o, lv=1):
    if lv:
        s = o.modifiers.new('s', 'SUBSURF'); s.levels = s.render_levels = lv
        apply_mods(o)
        for p in o.data.polygons: p.use_smooth = True
    return o

def fix_normals(o):
    import bmesh
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(o.data); b.free()
    return o

def loft(name, rings, m, n=12, sub=1, caps=True, up=None):
    """rings: [(centro, rx, ry, expoente)] ao longo de um caminho; seção superelíptica."""
    rings = [(Vector(r[0]), r[1], r[2], r[3] if len(r) > 3 else 2.) for r in rings]
    vs, fs = [], []
    P = [r[0] for r in rings]
    side = None
    for i, (c, rx, ry, e) in enumerate(rings):
        t = (P[min(i+1, len(P)-1)] - P[max(i-1, 0)])
        t = t.normalized() if t.length > 1e-7 else (pt if side else V(0, 0, 1))
        if side and t.dot(pt) < 0: t = -t   # anel que volta para dentro: não inverte a seção
        pt = t
        if side is None:
            ref = Vector(up) if up else (V(1, 0, 0) if abs(t.x) < .8 else V(0, 1, 0))
            side = (ref - t*ref.dot(t)).normalized()
        else:
            side = (side - t*side.dot(t)).normalized()
        o = t.cross(side)
        for k in range(n):
            a = 2*math.pi*(k+.5)/n; ca, sa = math.cos(a), math.sin(a)
            x = math.copysign(abs(ca)**(2/e), ca)*rx; y = math.copysign(abs(sa)**(2/e), sa)*ry
            vs.append(c + side*x + o*y)
    for i in range(len(rings)-1):
        for k in range(n):
            a, b = i*n+k, i*n+(k+1) % n
            fs.append((a, b, b+n, a+n))
    if caps:
        for i in (0, len(rings)-1):
            vs.append(P[i]); c = len(vs)-1
            for k in range(n):
                a, b = i*n+k, i*n+(k+1) % n
                fs.append((c, b, a) if i == 0 else (c, a, b))
    return subd(fix_normals(obj(name, vs, fs, m)), sub)

def ball(name, c, r, m, seg=16, rings=10, rot=None):
    r = Vector(r) if not isinstance(r, (int, float)) else V(r, r, r)
    vs, fs = [V(0, 0, 1)], []
    for i in range(1, rings):
        t = math.pi*i/rings
        for k in range(seg):
            a = 2*math.pi*k/seg; vs.append(V(math.sin(t)*math.cos(a), math.sin(t)*math.sin(a), math.cos(t)))
    vs.append(V(0, 0, -1)); L = len(vs)-1
    for k in range(seg):
        k2 = (k+1) % seg
        fs.append((0, 1+k, 1+k2)); b = 1+(rings-2)*seg; fs.append((L, b+k2, b+k))
        for i in range(rings-2):
            a = 1+i*seg; fs.append((a+k, a+seg+k, a+seg+k2, a+k2))
    R = rot if rot else Matrix.Identity(3)
    return obj(name, [Vector(c) + R @ V(v.x*r.x, v.y*r.y, v.z*r.z) for v in vs], fs, m)

def rbox(name, size, pos, m, bevel=.02, seg=3, rot=(0, 0, 0)):
    x, y, z = [s/2 for s in size]
    vs = [(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)]
    fs = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    o = fix_normals(obj(name, vs, fs, m))
    if bevel:
        b = o.modifiers.new('b', 'BEVEL'); b.width = min(bevel, min(size)*.49); b.segments = seg; b.limit_method = 'NONE'
        b.harden_normals = False
        w = o.modifiers.new('w', 'WEIGHTED_NORMAL'); w.keep_sharp = False
        apply_mods(o)
    from mathutils import Euler
    o.data.transform(Matrix.Translation(pos) @ Euler(rot).to_matrix().to_4x4())
    return o

def lathe(name, prof, pos, m, n=24, sub=0):
    return loft(name, [((pos[0], pos[1], pos[2]+z), r, r) for r, z in prof], m, n=n, sub=sub)

def tube(name, pts, r, m, n=8, sub=1):
    return loft(name, [(p, r, r) for p in pts], m, n=n, sub=sub)

class Surf:
    """Consulta a superfície de um ou mais objetos para grudar detalhes nela."""
    def __init__(s, *objs):
        vs, fs = [], []
        for o in objs:
            b = len(vs); vs += [o.matrix_world @ v.co for v in o.data.vertices]
            fs += [[i+b for i in p.vertices] for p in o.data.polygons]
        s.t = BVHTree.FromPolygons(vs, fs)
    def front(s, x, z, off=0., back=False):
        d = V(0, -1 if back else 1, 0)
        p, n, _, _ = s.t.ray_cast(V(x, 2 if back else -2, z), d)
        if p is None:
            p, n, _, _ = s.t.find_nearest(V(x, .3 if back else -.3, z))
        if n.dot(d) > 0: n = -n
        return p + n*off
    def normal(s, x, z):
        p, n, _, _ = s.t.ray_cast(V(x, -2, z), V(0, 1, 0))
        if n is None: return V(0, -1, 0)
        return -n if n.y > 0 else n
    def out(s, c, d, off=0.):
        p, n, _, _ = s.t.ray_cast(Vector(c), Vector(d).normalized())
        return p + Vector(d).normalized()*off

def patch(name, surf, L, R, m, thick=.012, off=.003, nu=5, nv=4, sub=1, back=False):
    """Faixa entre duas bordas 2D (x,z), projetada na superfície e com espessura."""
    def samp(P, t):
        f = t*(len(P)-1); i = min(int(f), len(P)-2); f -= i
        return P[i][0]*(1-f)+P[i+1][0]*f, P[i][1]*(1-f)+P[i+1][1]*f
    nv = max(nv, 2*(len(L)-1)); vs, fs = [], []
    for lay in (0, 1):
        for j in range(nv+1):
            a, b = samp(L, j/nv), samp(R, j/nv)
            for i in range(nu+1):
                t = i/nu; vs.append(surf.front(a[0]*(1-t)+b[0]*t, a[1]*(1-t)+b[1]*t, off + (thick if lay else -.012), back))
    W = nu+1; N = W*(nv+1)
    for j in range(nv):
        for i in range(nu):
            a = j*W+i; fs += [(a, a+1, a+1+W, a+W), (a+N, a+W+N, a+1+W+N, a+1+N)]
    edge = [i for i in range(W)] + [j*W+nu for j in range(1, nv+1)] + [nv*W+i for i in range(nu-1, -1, -1)] + [j*W for j in range(nv-1, 0, -1)]
    for i, a in enumerate(edge):
        b = edge[(i+1) % len(edge)]; fs.append((a, a+N, b+N, b))
    return subd(fix_normals(obj(name, vs, fs, m)), sub)

def ribbon(name, pts, m, r=.01, flat=.6, taper=True, n=8, sub=1):
    k = len(pts)-1
    return loft(name, [(p, r*(.35+.65*math.sin(math.pi*(i/k)) if taper else 1), r*flat*(.35+.65*math.sin(math.pi*(i/k)) if taper else 1)) for i, p in enumerate(pts)], m, n=n, sub=sub)

def join(objs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1: bpy.ops.object.join()
    objs[0].name = name; objs[0].data.name = name
    return objs[0]

def stage(bg='#f3c9a5', target=(0, 0, .85), dist=6., cam=(0, -1, .18), lens=70, key=1., size=(1500, 900), samples=64, floor=True):
    sc = bpy.context.scene
    if floor:
        vs, fs = [], []
        prof = [(-12, 0), (3, 0), (4, .15), (4.8, .7), (5.2, 1.6), (5.3, 9)]
        for x in (-20, 20): vs += [(x, y, z) for y, z in prof]
        k = len(prof); fs = [(i, i+1, k+i+1, k+i) for i in range(k-1)]
        subd(obj('ciclorama', vs, fs, mat('fundo', bg, .9)), 0)
    def area(n, loc, e, s, c):
        l = bpy.data.lights.new(n, 'AREA'); l.energy = e*key; l.size = s; l.color = c
        o = bpy.data.objects.new(n, l); sc.collection.objects.link(o); o.location = loc
        o.rotation_euler = (Vector(target)-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    area('key', (-3.2, -4, 4.6), 420, 2.2, (1, .93, .84))
    area('fill', (4.5, -3.5, 2), 130, 4, (.8, .88, 1))
    area('rim', (2.5, 3, 4), 380, 1.6, (1, .95, .9))
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (.75, .8, 1, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .35
    camera(target, dist, cam, lens)
    sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.device = 'CPU'
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'

def camera(target, dist, d, lens):
    sc = bpy.context.scene; c = sc.camera
    if not c:
        c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(c); sc.camera = c
    c.data.lens = lens; c.location = Vector(target)+Vector(d).normalized()*dist
    c.rotation_euler = (Vector(target)-c.location).to_track_quat('-Z', 'Y').to_euler()

def render(path):
    bpy.context.scene.render.filepath = path; bpy.ops.render.render(write_still=True)

def fundir(objs, name, m, vox=.008, suave=6, tris=6000):
    """Une peças soltas numa malha só, contínua: as emendas viram curvas, como massinha."""
    for o in objs:
        t = o.modifiers.new('t', 'TRIANGULATE'); apply_mods(o)
    cs = []
    for o in objs:
        c = bpy.data.objects.new(name, o.data.copy()); bpy.context.scene.collection.objects.link(c); cs.append(c)
    r = join(cs, name)
    e = r.modifiers.new('r', 'REMESH'); e.mode = 'VOXEL'; e.voxel_size = vox; e.use_smooth_shade = True; apply_mods(r)
    s = r.modifiers.new('s', 'SMOOTH'); s.factor = .5; s.iterations = suave; apply_mods(r)
    n = sum(len(p.vertices)-2 for p in r.data.polygons)
    if n > tris: d = r.modifiers.new('d', 'DECIMATE'); d.ratio = tris/n; apply_mods(r)
    r.data.materials.clear(); r.data.materials.append(m)
    for p in r.data.polygons: p.use_smooth = True; p.material_index = 0
    return r

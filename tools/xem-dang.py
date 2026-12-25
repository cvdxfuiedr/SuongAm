# Phần Blender của tools/xem-dang.mjs: ráp boss theo dáng rồi chụp thành bảng.
import bpy, sys, json, math, os
import xml.etree.ElementTree as ET
from mathutils import Matrix, Vector
J = json.load(open(sys.argv[sys.argv.index('--') + 1], encoding='utf8'))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
Y2Z = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
def name(it): return next((p.text for p in it.find('Properties') if p.get('name') == 'Name'), '')
def mesh(n, v, f):
    m = bpy.data.meshes.new(n); m.from_pydata(v, [], f); return m
C = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
CUBE = mesh('c', C, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
WEDGE = mesh('w', [(-1, -1, -1), (1, -1, -1), (-1, -1, 1), (1, -1, 1), (-1, 1, 1), (1, 1, 1)], [(0, 1, 3, 2), (2, 3, 5, 4), (0, 4, 5, 1), (0, 2, 4), (1, 5, 3)])
N = 20; ring = [(math.cos(i / N * 2 * math.pi), math.sin(i / N * 2 * math.pi)) for i in range(N)]
CYL = mesh('y', [(x, a, b) for x in (-1, 1) for a, b in ring], [tuple(range(N)), tuple(range(N, 2 * N))] + [(i, (i + 1) % N, N + (i + 1) % N, N + i) for i in range(N)])
bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=16, ring_count=8); s = bpy.context.object; BALL = s.data; bpy.data.objects.remove(s)
def read(it):
    d = {p.get('name'): p for p in it.find('Properties')}; g = lambda p, k: float(p.find(k).text); c = d['CFrame']
    m = Matrix([[g(c, f'R{i}{j}') for j in range(3)] + [g(c, 'XYZ'[i])] for i in range(3)] + [[0, 0, 0, 1]])
    z = d['size'] if d.get('size') is not None else d['Size']; col = int(d['Color3uint8'].text) & 0xffffff; h = [g(z, k) / 2 for k in 'XYZ']
    shape = int(d['shape'].text) if 'shape' in d else 1; w = it.get('class') == 'WedgePart'
    me = WEDGE if w else BALL if shape == 0 else CYL if shape == 2 else CUBE
    if shape == 0 and not w: h = [min(h)] * 3
    if shape == 2 and not w: h = [h[0], min(h[1:]), min(h[1:])]
    neon = d.get('Material') is not None and d['Material'].text == '288'
    return dict(n=name(it), m=m, me=me, s=Matrix.Diagonal((*h, 1)), c=[(col >> k & 255) / 255 for k in (16, 8, 0)], neon=neon, tr=float(d['Transparency'].text) if 'Transparency' in d else 0)
top = next(i for i in ET.parse(J['xml']).getroot().iter('Item') if any(name(c) in J['order'] for c in i.findall('Item')))
G, PIV = {}, {}
for it in top.findall('Item'):
    if name(it) in J['order']:
        G[name(it)] = [read(p) for p in it.iter('Item') if p.get('class') in ('Part', 'WedgePart', 'MeshPart')]
        k = next((p for p in G[name(it)] if p['n'] == 'Khop'), G[name(it)][0]); PIV[name(it)] = Matrix.Translation(k['m'].to_translation())
pts = [(p['m'] @ p['s'] @ Vector(q)) for g in G.values() for p in g if p['tr'] < 1 for q in C]
wide = max(max(abs(v.x), abs(v.z)) for v in pts); tall = max(v.y for v in pts); print('cao', tall, 'rong', wide)
def add(me, m, c):
    o = bpy.data.objects.new('o', me); o.matrix_world = Y2Z @ m; o.color = (*c, 1); bpy.context.collection.objects.link(o)
def boss(pose, base):
    W, low = {}, {}; dat = base; base = base @ Matrix.Translation((0, pose.get('cao', [0])[0], 0))
    for n in J['order']:
        if n not in G: continue
        r = [math.radians(v) for v in pose.get(n, (0, 0, 0))]; d = J['dad'].get(n)
        m = (W[d] @ PIV[d].inverted() @ PIV[n]) if d in W else (dat if n == 'Goc' else base) @ PIV[n] # Goc bám đất, không nhấp nhô theo cao
        W[n] = m @ Matrix.Rotation(r[0], 4, 'X') @ Matrix.Rotation(r[1], 4, 'Y') @ Matrix.Rotation(r[2], 4, 'Z')
        for p in G[n]:
            if p['tr'] >= 0.95: continue
            low[n] = min(low.get(n, 99), min((W[n] @ PIV[n].inverted() @ p['m'] @ p['s'] @ Vector(q)).y for q in C))
            add(p['me'], W[n] @ PIV[n].inverted() @ p['m'] @ p['s'], [min(1, v * (1.25 if p['neon'] else 1.6) + (0 if p['neon'] else 0.03)) for v in p['c']])
    return low
# mỗi dáng 1 ô có nền riêng, xếp lưới: hàng = dáng, cột = mốc u
rows = J['rows']; cols = max(len(r[1]) for r in rows); W0 = max(wide * 2.15, tall * 1.55); H0 = tall * 1.5
sc = bpy.context.scene; sc.view_settings.view_transform = 'Standard'; sc.render.engine = 'BLENDER_WORKBENCH'
sh = sc.display.shading; sh.light, sh.color_type, sh.show_shadows, sh.show_cavity = 'STUDIO', 'OBJECT', True, True; sh.background_type = 'VIEWPORT'; sh.background_color = (0.16, 0.18, 0.21)
px = min(900, 1900 // cols); ph = int(px * H0 / W0)
for view, yaw in (('truoc', -35), ('ngang', -90)):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for i, (n, list_) in enumerate(rows):
        for k, (u, pose) in enumerate(list_):
            at = Matrix.Translation((-(k - (cols - 1) / 2) * W0, -i * H0, 0))
            add(CUBE, at @ Matrix.Translation((0, -0.1, 0)) @ Matrix.Diagonal((W0 * 0.48, 0.1, W0 * 0.42, 1)), (0.42, 0.43, 0.46) if u != 1 else (0.62, 0.4, 0.33))
            low = boss(pose, at @ Matrix.Rotation(math.radians(yaw), 4, 'Y')); base = i * H0
            if yaw == -90: J.setdefault('low', []).append(f"{n} {u}: " + ' '.join(f'{k} {v + base:.1f}' for k, v in low.items() if k != 'Goc' and (k.startswith('Chan') or v + base < 0.3)))
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); bpy.context.collection.objects.link(cam); sc.camera = cam
    mid = Vector((0, -(len(rows) - 1) / 2 * H0 + tall * 0.42, 0)); eye = mid + Vector((0, 26, -200)); a, b = Y2Z @ eye, Y2Z @ mid
    cam.location = a; cam.rotation_euler = (b - a).to_track_quat('-Z', 'Y').to_euler(); cam.data.type = 'ORTHO'; cam.data.clip_end = 2000
    sc.render.resolution_x, sc.render.resolution_y = px * cols, ph * len(rows); cam.data.ortho_scale = max(W0 * cols, H0 * len(rows))
    open(os.path.join(J['out'], J['boss'] + '-thap.txt'), 'w', encoding='utf8').write('\n'.join(J.get('low', [])))
    sc.render.filepath = os.path.join(J['out'], f"{J['boss']}-{view}.png"); bpy.ops.render.render(write_still=True)

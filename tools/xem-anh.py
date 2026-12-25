# Dựng ảnh sân + các dáng boss từ SuongAm.rbxlx bằng Blender (không cần mở Studio).
# blender -b -P tools/xem-anh.py -- <SuongAm.rbxlx> <poses.txt> <thư mục ảnh>
import bpy, sys, json, math, os
import xml.etree.ElementTree as ET
from mathutils import Matrix, Vector
place, poses, out = sys.argv[sys.argv.index('--') + 1:]
root = ET.parse(place).getroot()
name = lambda it: next((p.text for p in it.find('Properties') if p.get('name') == 'Name'), '')
def find(it, n):
    for c in it.iter('Item'):
        if name(c) == n: return c
Y2Z = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
def read(it):
    d = {p.get('name'): p for p in it.find('Properties')}
    g = lambda p, k: float(p.find(k).text)
    c = d['CFrame']; m = Matrix([[g(c, f'R{i}0'), g(c, f'R{i}1'), g(c, f'R{i}2'), g(c, 'XYZ'[i])] for i in range(3)] + [[0, 0, 0, 1]])
    s = d.get('size') if d.get('size') is not None else d['Size']; col = int(d['Color3uint8'].text) & 0xffffff
    return dict(n=name(it), cls=it.get('class'), m=m, s=[g(s, k) for k in 'XYZ'], c=[(col >> 16 & 255) / 255, (col >> 8 & 255) / 255, (col & 255) / 255], tr=float(d['Transparency'].text) if 'Transparency' in d else 0, shape=int(d['shape'].text) if 'shape' in d else 1)
def parts(it): return [read(p) for p in it.iter('Item') if p.get('class') in ('Part', 'WedgePart')]
def add(p, m):
    if p['tr'] >= 1: return
    x, y, z = [v / 2 for v in p['s']]
    if p['cls'] == 'WedgePart':
        me = bpy.data.meshes.new('w'); me.from_pydata([(-x, -y, -z), (x, -y, -z), (-x, -y, z), (x, -y, z), (-x, y, z), (x, y, z)], [], [(0, 1, 3, 2), (2, 3, 5, 4), (0, 4, 5, 1), (0, 2, 4), (1, 5, 3)]); o = bpy.data.objects.new('w', me); bpy.context.collection.objects.link(o); sc = Matrix()
    else:
        if p['shape'] == 0: bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=20, ring_count=10); r = min(x, y, z); sc = Matrix.Diagonal((r, r, r, 1))
        elif p['shape'] == 2: bpy.ops.mesh.primitive_cylinder_add(radius=1, depth=2); sc = Matrix.Diagonal((x, min(y, z), min(y, z), 1)) @ Matrix.Rotation(math.pi / 2, 4, 'Y')
        else: bpy.ops.mesh.primitive_cube_add(size=2); sc = Matrix.Diagonal((x, y, z, 1))
        o = bpy.context.object
    o.matrix_world = Y2Z @ m @ sc; o.color = (*p['c'], 1)
def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def shot(file, eye, look, w, h, ortho=None):
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); bpy.context.collection.objects.link(cam); s = bpy.context.scene; s.view_settings.view_transform = 'Standard'; s.camera = cam; cam.data.clip_end = 2000
    e, l = Y2Z @ Vector(eye), Y2Z @ Vector(look); cam.location = e; cam.rotation_euler = (l - e).to_track_quat('-Z', 'Y').to_euler()
    if ortho: cam.data.type = 'ORTHO'; cam.data.ortho_scale = ortho
    else: cam.data.lens = 24
    s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.color_type = 'OBJECT'; s.display.shading.show_shadows = True; s.display.shading.show_cavity = True
    s.render.resolution_x, s.render.resolution_y, s.render.filepath = w, h, os.path.join(out, file); bpy.ops.render.render(write_still=True)
PARENT = dict(Dau='Than', TayTrai='Than', TayPhai='Than', Chuy='TayPhai'); ORDER = ['Than', 'Dau', 'TayTrai', 'TayPhai', 'ChanTrai', 'ChanPhai', 'Chuy']
bm = find(root, 'KeGacChuong'); G = {n: parts(find(bm, n)) for n in ORDER}; PIV = {n: Matrix.Translation(next(p for p in G[n] if p['n'] == 'Khop')['m'].to_translation()) for n in ORDER}
def boss(pose, base):
    W = {}; base = base @ Matrix.Translation((0, pose.get('cao', 0), 0))
    for n in ORDER:
        r = [math.radians(v) for v in pose.get(n, (0, 0, 0))]; d = PARENT.get(n)
        m = (W[d] @ PIV[d].inverted() @ PIV[n]) if d else base @ PIV[n]
        W[n] = m @ Matrix.Rotation(r[0], 4, 'X') @ Matrix.Rotation(r[1], 4, 'Y') @ Matrix.Rotation(r[2], 4, 'Z')
        for p in G[n]: add(p, W[n] @ PIV[n].inverted() @ p['m'])
P = [(a, json.loads(b)) for a, b in (l.rstrip('\n').split('\t') for l in open(poses, encoding='utf8') if '\t' in l)]
os.makedirs(out, exist_ok=True); clear()
for i, (n, p) in enumerate(P): boss(p, Matrix.Translation(((i % 6) * 17, -(i // 6) * 20, 0)) @ Matrix.Rotation(math.radians(-35), 4, 'Y'))
shot('dang-boss.png', (42, -1, -120), (42, -3, 0), 1500, 640, 104); clear()
for p in parts(find(root, 'SanDau')): add(p, p['m'])
boss(dict(P)['Dung'], Matrix.Translation((0, 0, -10)) @ Matrix.Rotation(math.pi, 4, 'Y')); shot('san-dau.png', (3, 8, 30), (0, 6, -10), 1280, 720)

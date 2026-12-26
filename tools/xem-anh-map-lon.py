# Dựng ảnh map lớn từ art/BanDoLon.rbxm + art/CongTrinh.rbxm theo bố cục của một seed (không cần mở Studio). Ảnh ra tmp/map/lon-*.png
# D:\tools\Blender\blender.exe -b -P tools/xem-anh-map-lon.py -- [seed=1] [tren] [cheo] [laudai] [ham] [mau] [mat]      (bỏ trống = tất cả)
# tren = từ trên cao | cheo = nhìn chéo | laudai = lâu đài | ham = bỏ mặt đất nhìn xuống hầm | mau = từng công trình | mat = tầm mắt người chơi
import bpy, sys, math, os, json, subprocess
import numpy as np
import xml.etree.ElementTree as ET
from mathutils import Matrix, Vector
args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
seed = next((a[5:] for a in args if a.startswith('seed=')), '1'); kinds = [a for a in args if '=' not in a] or ['tren', 'cheo', 'laudai', 'ham', 'mau', 'mat']; want = lambda k: any(a == k or a.startswith(k + ':') for a in kinds)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = os.path.join(ROOT, 'tmp', 'map'); os.makedirs(OUT, exist_ok=True); TAM = (0, 0, 2000)
plan = json.loads(subprocess.run([r'D:\tools\luau\luau.exe', 'tools/bo-cuc-json.luau', '-a', seed], cwd=ROOT, capture_output=True, text=True, check=True).stdout)['plans'][0]
pj, xml = os.path.join(OUT, 'xemlon.project.json'), os.path.join(OUT, 'xemlon.rbxmx')
json.dump({'name': 'Xem', 'tree': {'$className': 'Folder', **{n: {'$path': os.path.join(ROOT, 'art', n + '.rbxm')} for n in ('BanDoLon', 'CongTrinh', 'DoVat', 'DiaDiem')}}}, open(pj, 'w', encoding='utf8'))
subprocess.run([r'D:\tools\rojo\rojo.exe', 'build', pj, '-o', xml], check=True, stdout=subprocess.DEVNULL)
root = ET.parse(xml).getroot().find('Item'); name = lambda it: next((p.text for p in it.find('Properties') if p.get('name') == 'Name'), ''); kid = lambda it, n: next((c for c in it.findall('Item') if name(c) == n), None)
def read(it):
    d = {p.get('name'): p for p in it.find('Properties')}; g = lambda p, k: float(p.find(k).text); c = d['CFrame']; m = np.eye(4)
    for i in range(3):
        for j in range(3): m[i][j] = g(c, f'R{i}{j}')
        m[i][3] = g(c, 'XYZ'[i])
    s = d['size'] if 'size' in d else d['Size']; col = int(d['Color3uint8'].text) & 0xffffff; lamp = next((l for l in it.findall('Item') if l.get('class') == 'PointLight'), None); rng = 0
    if lamp is not None: rng = next(float(p.text) for p in lamp.find('Properties') if p.get('name') == 'Range')
    return dict(n=name(it), cls=it.get('class'), m=m, s=[g(s, k) for k in 'XYZ'], c=((col >> 16 & 255) / 255, (col >> 8 & 255) / 255, (col & 255) / 255), tr=float(d['Transparency'].text) if 'Transparency' in d else 0, shape=int(d['shape'].text) if 'shape' in d else 1, neon='Material' in d and d['Material'].text == '288', lamp=rng)
parts = lambda it: [read(p) for p in it.iter('Item') if p.get('class') in ('Part', 'WedgePart', 'CornerWedgePart')]
def shape(p):
    x, y, z = [v / 2 for v in p['s']]
    if p['cls'] == 'WedgePart': return [(-x, -y, -z), (x, -y, -z), (-x, -y, z), (x, -y, z), (-x, y, z), (x, y, z)], [(0, 1, 3, 2), (2, 3, 5, 4), (0, 4, 5, 1), (0, 2, 4), (1, 5, 3)]
    if p['cls'] == 'CornerWedgePart': return [(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z), (x, y, -z)], [(0, 1, 2, 3), (0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0)]
    if p['shape'] == 2:
        r, n = min(y, z), 14; a = [i * 2 * math.pi / n for i in range(n)]
        return [(sx, r * math.cos(t), r * math.sin(t)) for sx in (-x, x) for t in a], [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    return [(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
def at(x, y, z, yaw=0):
    a = math.radians(yaw); m = np.eye(4); m[0][0] = m[2][2] = math.cos(a); m[0][2] = math.sin(a); m[2][0] = -math.sin(a); m[0][3], m[1][3], m[2][3] = x, y, z; return m
lamps, sc = [], bpy.context.scene
def clear(): [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; lamps.clear()
def mat(kind):
    k = bpy.data.materials.get(kind)
    if k: return k
    m = bpy.data.materials.new(kind); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N, L = nt.nodes.new, nt.links.new; at_ = N('ShaderNodeVertexColor'); at_.layer_name = 'c'
    if kind == 'neon': b = N('ShaderNodeEmission'); b.inputs[1].default_value = 3; L(at_.outputs[0], b.inputs[0])
    else: b = N('ShaderNodeBsdfDiffuse'); t = N('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = 0.3; t.inputs['Detail'].default_value = 5; geo = N('ShaderNodeNewGeometry'); L(geo.outputs['Position'], t.inputs['Vector']); mx = N('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 0.6; L(at_.outputs[0], mx.inputs[1]); L(t.outputs[0], mx.inputs[2]); g = N('ShaderNodeGamma'); g.inputs[1].default_value = 0.9; L(mx.outputs[0], g.inputs[0]); L(g.outputs[0], b.inputs[0])
    cam, fogc = N('ShaderNodeCameraData'), N('ShaderNodeEmission'); fogc.inputs[0].default_value = (0.115, 0.13, 0.165, 1); e = N('ShaderNodeMath'); e.operation = 'MULTIPLY'; e.inputs[1].default_value = -1 / 420; L(cam.outputs['View Distance'], e.inputs[0]); ex = N('ShaderNodeMath'); ex.operation = 'EXPONENT'; L(e.outputs[0], ex.inputs[0]); inv = N('ShaderNodeMath'); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1; L(ex.outputs[0], inv.inputs[1])
    mix = N('ShaderNodeMixShader'); L(inv.outputs[0], mix.inputs[0]); L(b.outputs[0], mix.inputs[1]); L(fogc.outputs[0], mix.inputs[2]); o = N('ShaderNodeOutputMaterial'); L(mix.outputs[0], o.inputs[0]); return m
def add(ps, base=np.eye(4), keep=lambda p, m: True): # gộp hết vào 2 lưới (thường, phát sáng) cho nhanh
    for neon in (False, True):
        V, F, C = [], [], []
        for p in ps:
            if p['tr'] >= 0.8 or p['neon'] != neon: continue
            m = base @ p['m']
            if not keep(p, m): continue
            v, f = shape(p); n = len(V); w = (m @ np.array([(*q, 1) for q in v]).T).T; V += [(q[0], -q[2], q[1]) for q in w]; F += [tuple(n + i for i in q) for q in f]; C += [p['c']] * len(f)
            if p['lamp']: lamps.append((Vector((m[0][3], -m[2][3], m[1][3])), p['lamp']))
        if not F: continue
        me = bpy.data.meshes.new('m'); me.from_pydata(V, [], F); layer = me.color_attributes.new('c', 'BYTE_COLOR', 'CORNER'); cols = []
        for f, c in zip(F, C): cols += [*c, 1] * len(f)
        layer.data.foreach_set('color_srgb', cols); o = bpy.data.objects.new('m', me); bpy.context.collection.objects.link(o); me.materials.append(mat('neon' if neon else 'thuong'))
P = lambda x, y, z: Vector((x, -z, y))
def camera(eye, look, lens=24, ortho=None):
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); bpy.context.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 9000; e, l = P(*eye), P(*look); cam.location = e; cam.rotation_euler = (l - e).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = lens
    if ortho: cam.data.type = 'ORTHO'; cam.data.ortho_scale = ortho
def render(file, w=1400, h=800): sc.view_settings.view_transform = 'Standard'; sc.view_settings.gamma = 1.0 if 'mat-' in file else 2.0; sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = w, h, os.path.join(OUT, file); bpy.ops.render.render(write_still=True)
def flat(): sc.render.engine = 'BLENDER_WORKBENCH'; s = sc.display.shading; s.light = 'STUDIO'; s.color_type = 'VERTEX'; s.show_shadows = True; s.show_cavity = True; sc.display.light_direction = (0.4, 0.5, 0.75)
def night():
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try: sc.render.engine = e; break
        except TypeError: pass
    sc.eevee.taa_render_samples = 12; w = sc.world or bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.115, 0.13, 0.165, 1); bg.inputs[1].default_value = 1.3
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 1.7; s.data.color = (0.72, 0.8, 1); s.rotation_euler = (0.75, 0.2, 0.9); bpy.context.collection.objects.link(s)
def near_lamps(eye, n=14):
    for o in [o for o in bpy.data.objects if o.name.startswith('den')]: bpy.data.objects.remove(o)
    for p, r in sorted(lamps, key=lambda l: (l[0] - P(*eye)).length)[:n]: l = bpy.data.lights.new('den', 'POINT'); l.energy = r * r * 5; l.color = (1, 0.55, 0.25); l.shadow_soft_size = 1; l.use_shadow = False; o = bpy.data.objects.new('den', l); o.location = p + Vector((0, 0, 1.2)); bpy.context.collection.objects.link(o)
bd, ct, dv, dd = (kid(root, n) for n in ('BanDoLon', 'CongTrinh', 'DoVat', 'DiaDiem')); GHEP = {'TruChuong': kid(dv, 'TruChuong'), 'NhaNguyen': kid(dv, 'NhaNguyen'), 'Ruong': kid(dv, 'Ruong'), 'Nguc': kid(dd, 'HamMo'), 'LoRen': kid(dd, 'LoRen')}
base = lambda n: n.split('_')[0].rstrip('0123456789'); cache = {}
def model(n):
    if n not in cache:
        it = kid(ct, n); moc = kid(it, 'Moc'); ps = [p for c in it.findall('Item') if c is not moc for p in (parts(c) if c.get('class') in ('Model', 'Folder') else [read(c)])]
        for m in moc.findall('Item'):
            if base(name(m)) in GHEP: r = read(m); ps += [{**q, 'm': r['m'] @ q['m']} for q in parts(GHEP[base(name(m))])]
        cache[n] = ps
    return cache[n]
def world(keep=lambda p, m: True):
    clear(); T = at(-TAM[0], -TAM[1], -TAM[2]); own = {o['id'] for o in plan['o'] if o['loai'] in ('PheTich', 'HamMo')}; hinh = kid(bd, 'Hinh')
    ps = [p for c in hinh.findall('Item') for p in (parts(c) if c.get('class') in ('Model', 'Folder') else [read(c)])]; add([p for p in ps if p['n'] not in own], T, keep)
    for o in plan['o']:
        if o['loai'] != 'LauDai': add(model(f"{o['loai']}_{o['kieu']}"), at(o['x'], 0, o['z'], o['yaw']), keep)
    ld = kid(kid(hinh, 'LauDai'), 'Moc')
    for m in ld.findall('Item'):
        if base(name(m)) in GHEP: add(parts(GHEP[base(name(m))]), T @ read(m)['m'], keep)
if want('tren') or want('cheo') or want('laudai'):
    world(); flat()
    if want('tren'): flat(); camera((0, 2500, 0.1), (0, 0, 0), ortho=2440); render('lon-tren.png', 1800, 1800)
    if want('cheo'): camera((-1250, 900, 1500), (0, 0, 100), 28); render('lon-cheo.png', 1700, 1000)
    if want('laudai'): camera((-230, 210, 330), (0, 10, 0), 26); render('lon-laudai.png', 1500, 950); camera((0, 600, 0.1), (0, 0, 0), ortho=390); render('lon-laudai-tren.png', 1300, 1300)
if want('ham'): world(lambda p, m: m[1][3] - p['s'][1] / 2 < -4.5); flat(); camera((0, 600, 0.1), (0, 0, 0), ortho=390); render('lon-laudai-ham.png', 1100, 1100)
if want('mau'):
    names = [name(i) for i in ct.findall('Item')]; pick = [a[4:] for a in kinds if a.startswith('mau:')]; clear(); flat(); names = pick or names
    for i, n in enumerate(names):
        clear(); s = {'P': 105, 'H': 65}.get(n[0], 45); s = 105 if n.startswith(('PhaoDai', 'ThiTran')) else 66 if n.startswith(('TraiChinh', 'NhaThoLon', 'PheTich', 'HamMo')) else 42
        add(model(n)); add([dict(n='d', cls='Part', m=at(0, -0.6, 0), s=[s * 2, 0.4, s * 2], c=(.3, .32, .28), tr=0, shape=1, neon=False, lamp=0)] if not n.startswith(('PheTich', 'HamMo')) else []); camera((-s * 1.1, s * 1.25, -s * 1.7), (0, s * 0.08, 0), 34); render(f'mau-{n}.png', 700, 520)
if want('mat'):
    world(); night(); x = plan['xuatPhat']; f = math.radians(x['yaw']); GOC = dict(xuatphat=((x['x'], 6, x['z']), (x['x'] - math.sin(f) * 60, 12, x['z'] - math.cos(f) * 60)), cong=((-30, 7, 235), (0, 30, 60)), san=((-60, 7, 128), (30, 24, -40)), tay=((-240, 7, -20), (-60, 30, -60)), nong=((-30, 51, -40), (30, 48, -110)), ham=((-40, -13, 20), (20, -14, 70)), xa=((-330, 8, 330), (0, 40, 0)))
    for o in plan['o']:
        if o['loai'] in ('PhaoDai', 'NhaThoLon', 'TraiChinh', 'PheTich', 'ThiTran') and o['loai'] not in GOC: a = math.radians(o['yaw'] + 25); s = 150 if o['loai'] in ('PhaoDai', 'ThiTran') else 95; GOC[o['loai']] = ((o['x'] - math.sin(a) * s, 7, o['z'] - math.cos(a) * s), (o['x'], 14, o['z']))
    for n, (e, l) in GOC.items():
        if any(a.startswith('mat:') for a in kinds) and 'mat:' + n not in kinds: continue
        near_lamps(e); camera(e, l, 20); render(f'mat-{n}.png', 1200, 640)

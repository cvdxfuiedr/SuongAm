# Dựng ảnh map, quái, vũ khí, đồ vật từ art/*.rbxm bằng Blender (không cần mở Studio). Mỗi lần khoảng 20 giây.
# D:\tools\Blender\blender.exe -b -P tools/xem-anh-map.py -- [map] [ngang] [do]        (bỏ trống = tất cả; ảnh ra tmp/map/)
# map = từ trên cao, ngang = tầm mắt người chơi có sương và đèn, do = bộ quái/vũ khí/đồ vật. Thêm tên góc nhìn (vd. dam) để chỉ dựng góc đó.
import bpy, sys, math, os, json, subprocess, random
import xml.etree.ElementTree as ET
from mathutils import Matrix, Vector
args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
canh = args[1:] if args and args[0] == 'canh' else [] # tools/xem-canh.mjs gọi: dựng lại đúng khung hình lúc test, mỗi tham số là 1 file .json
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = os.path.join(ROOT, 'tmp', 'map'); os.makedirs(OUT, exist_ok=True)
NAMES = ['BanDo', 'Quai', 'VuKhiMoi', 'DoVat', 'VuKhi', 'SanDau']
pj, xml = os.path.join(OUT, 'xem.project.json'), os.path.join(OUT, 'xem.rbxmx')
json.dump({'name': 'Xem', 'tree': {'$className': 'Folder', **{n: {'$path': os.path.join(ROOT, 'art', n + '.rbxm')} for n in NAMES}}}, open(pj, 'w', encoding='utf8'))
subprocess.run([r'D:\tools\rojo\rojo.exe', 'build', pj, '-o', xml], check=True, stdout=subprocess.DEVNULL)
root = ET.parse(xml).getroot().find('Item')
name = lambda it: next((p.text for p in it.find('Properties') if p.get('name') == 'Name'), '')
kid = lambda it, n: next((c for c in it.findall('Item') if name(c) == n), None)
Y2Z = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
def read(it):
    d = {p.get('name'): p for p in it.find('Properties')}; g = lambda p, k: float(p.find(k).text); c = d['CFrame']
    m = Matrix([[g(c, f'R{i}0'), g(c, f'R{i}1'), g(c, f'R{i}2'), g(c, 'XYZ'[i])] for i in range(3)] + [[0, 0, 0, 1]]); s = d['size'] if 'size' in d else d['Size']; col = int(d['Color3uint8'].text) & 0xffffff
    lamp = next((l for l in it.findall('Item') if l.get('class') == 'PointLight'), None); rng = 0
    if lamp is not None: rng = next(float(p.text) for p in lamp.find('Properties') if p.get('name') == 'Range')
    return dict(cls=it.get('class'), m=m, s=[g(s, k) for k in 'XYZ'], c=(col >> 16 & 255, col >> 8 & 255, col & 255), tr=float(d['Transparency'].text) if 'Transparency' in d else 0, shape=int(d['shape'].text) if 'shape' in d else 1, neon=d['Material'].text == '288' if 'Material' in d else False, lamp=rng)
parts = lambda it: [read(p) for p in it.iter('Item') if p.get('class') in ('Part', 'WedgePart', 'CornerWedgePart')]
FOG = (0.118, 0.133, 0.165); mats = {}; fog_on = [1 / 210]
lin = lambda v: (v / 255) ** 2.2
def mat(c, neon, tr):
    k = (c, neon, tr if canh else tr > 0)
    if k in mats: return mats[k]
    m = bpy.data.materials.new('m'); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N, L = nt.nodes.new, nt.links.new; rgb = (*map(lin, c), 1)
    if neon: b = N('ShaderNodeEmission'); b.inputs[0].default_value = rgb; b.inputs[1].default_value = 3.5
    else:
        b = N('ShaderNodeBsdfDiffuse'); t = N('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = 0.35; t.inputs['Detail'].default_value = 5; geo = N('ShaderNodeNewGeometry'); L(geo.outputs['Position'], t.inputs['Vector']); mx = N('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 0.75; mx.inputs[1].default_value = tuple(min(1, v * 1.7) for v in rgb[:3]) + (1,); L(t.outputs[0], mx.inputs[2]); L(mx.outputs[0], b.inputs[0])
    cam, fogc = N('ShaderNodeCameraData'), N('ShaderNodeEmission'); fogc.inputs[0].default_value = (*FOG, 1); e = N('ShaderNodeMath'); e.operation = 'MULTIPLY'; e.inputs[1].default_value = -fog_on[0]; L(cam.outputs['View Distance'], e.inputs[0]); ex = N('ShaderNodeMath'); ex.operation = 'EXPONENT'; L(e.outputs[0], ex.inputs[0]); inv = N('ShaderNodeMath'); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1; L(ex.outputs[0], inv.inputs[1])
    mix = N('ShaderNodeMixShader'); L(inv.outputs[0], mix.inputs[0]); L(b.outputs[0], mix.inputs[1]); L(fogc.outputs[0], mix.inputs[2]); o = N('ShaderNodeOutputMaterial'); last = mix
    if tr > 0 and canh: tb, m2 = N('ShaderNodeBsdfTransparent'), N('ShaderNodeMixShader'); m2.inputs[0].default_value = tr; L(mix.outputs[0], m2.inputs[1]); L(tb.outputs[0], m2.inputs[2]); last = m2
    L(last.outputs[0], o.inputs[0]); mats[k] = m; m.diffuse_color = (*[min(1, v / 255 * 1.15) for v in c], 1); return m
def shape(p):
    x, y, z = [v / 2 for v in p['s']]
    if p['cls'] == 'WedgePart': return [(-x, -y, -z), (x, -y, -z), (-x, -y, z), (x, -y, z), (-x, y, z), (x, y, z)], [(0, 1, 3, 2), (2, 3, 5, 4), (0, 4, 5, 1), (0, 2, 4), (1, 5, 3)]
    if p['cls'] == 'CornerWedgePart': return [(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z), (x, y, -z)], [(0, 1, 2, 3), (0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0)]
    if p['shape'] == 2:
        r, n = min(y, z), 20; a = [i * 2 * math.pi / n for i in range(n)]
        return [(sx, r * math.cos(t), r * math.sin(t)) for sx in (-x, x) for t in a], [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    if p['shape'] == 0:
        r, v, f = min(x, y, z), [], []
        for i in range(9):
            for j in range(14): a, b = math.pi * i / 8, 2 * math.pi * j / 14; v.append((r * math.sin(a) * math.cos(b), r * math.cos(a), r * math.sin(a) * math.sin(b)))
        for i in range(8):
            for j in range(14): f.append((i * 14 + j, i * 14 + (j + 1) % 14, (i + 1) * 14 + (j + 1) % 14, (i + 1) * 14 + j))
        return v, f
    return [(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
lamps = []
def add(ps, base=Matrix()):
    for p in ps:
        if p['tr'] >= 0.95: continue
        v, f = shape(p); me = bpy.data.meshes.new('p'); me.from_pydata(v, [], f); me.validate(); o = bpy.data.objects.new('p', me); bpy.context.collection.objects.link(o); o.matrix_world = Y2Z @ base @ p['m']; me.materials.append(mat(p['c'], p['neon'], p['tr'])); o.color = (*[min(1, v / 255 * 1.2) for v in p['c']], 1)
        if p['tr'] > 0.5: o.visible_shadow = False
        if p['lamp']: lamps.append((o.matrix_world.to_translation(), p['lamp']))
sc = bpy.context.scene; clear = lambda: ([bpy.data.objects.remove(o) for o in list(bpy.data.objects)], lamps.clear())
def camera(eye, look, lens=20, ortho=None):
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); bpy.context.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 4000; e, l = Y2Z @ Vector(eye), Y2Z @ Vector(look); cam.location = e; cam.rotation_euler = (l - e).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = lens
    if ortho: cam.data.type = 'ORTHO'; cam.data.ortho_scale = ortho
def render(file, w=1280, h=720):
    sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = w, h, os.path.join(OUT, file); bpy.ops.render.render(write_still=True)
def flat(): sc.render.engine = 'BLENDER_WORKBENCH'; s = sc.display.shading; s.light = 'STUDIO'; s.color_type = 'OBJECT'; s.show_shadows = True; s.show_cavity = True
def night(fog):
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try: sc.render.engine = e; break
        except TypeError: pass
    sc.eevee.taa_render_samples = 12; w = sc.world or bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (*FOG, 1); bg.inputs[1].default_value = 1
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 1.5; s.data.color = (0.72, 0.8, 1); s.rotation_euler = (0.75, 0.2, 0.9); bpy.context.collection.objects.link(s)
def near_lamps(eye, n=9):
    old = [o for o in bpy.data.objects if o.name.startswith('den')]
    for o in old: bpy.data.objects.remove(o)
    e = Y2Z @ Vector(eye)
    for p, r in sorted(lamps, key=lambda l: (l[0] - e).length)[:n]: l = bpy.data.lights.new('den', 'POINT'); l.energy = r * r * 6; l.color = (1, 0.5, 0.2); l.shadow_soft_size = 1; l.use_shadow = False; o = bpy.data.objects.new('den', l); o.location = p + Vector((0, 0, 1.5)); bpy.context.collection.objects.link(o)
GOC = dict( # tên: (đứng ở x, z), (nhìn tới x, y, z), tính từ tâm map
    xuatphat=((-262, 30), (0, 22, 0)), giua=((66, 62), (-4, 34, -14)), san=((-25, 203), (-25, 16, 100)), lua=((-262, 52), (-190, 12, 170)), rung=((-168, -96), (-215, 9, -190)), lang=((122, -169), (225, 8, -128)), dam=((198, 118), (236, 11, 146)), dam2=((82, 186), (150, 8, 170)), go=((52, -143), (0, 26, -20)), trai=((-122, 62), (-122, 5, 20)), trongtuvien=((0, 33), (0, 20, -47)))
if canh:
    lon = any(json.load(open(f, encoding='utf8')).get('lon') for f in canh) # map lớn: hình map nằm sẵn trong file .json
    if not lon: add(parts(kid(kid(root, 'BanDo'), 'Hinh')))
    night(True); fixed = set(bpy.data.objects)
    for f in canh:
        d = json.load(open(f, encoding='utf8')); C = lambda c: Matrix([[*c[3:6], c[0]], [*c[6:9], c[1]], [*c[9:12], c[2]], [0, 0, 0, 1]]); lamp0 = len(lamps)
        add([dict(cls=p[0] if 'Wedge' in p[0] else 'Part', m=C(p[1]), s=p[2], c=tuple(p[3]), tr=p[4], shape=p[5], neon=p[6] == 1, lamp=p[7] if len(p) > 7 else 0) for p in d['parts']])
        eye = C(d['cam']).to_translation()
        for a, b, w0, w1, c, t in d['beams']: # dải khói: dựng thành tấm mỏng quay vào máy quay
            a, b = Vector(a), Vector(b); y = b - a; n = (eye - (a + b) / 2); x = y.cross(n)
            if x.length < 0.01: continue
            x.normalize(); z = x.cross(y).normalized(); yn = y.normalized(); m = Matrix(((x.x, yn.x, z.x, 0), (x.y, yn.y, z.y, 0), (x.z, yn.z, z.z, 0), (0, 0, 0, 1))); m.translation = (a + b) / 2
            add([dict(cls='Part', m=m, s=[(w0 + w1) / 2, y.length, 0.05], c=tuple(c), tr=min(0.94, 0.4 + t * 0.6), shape=1, neon=False, lamp=0)])
        near_lamps(eye); cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); bpy.context.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 3000; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle = math.radians(d['fov']); cam.matrix_world = Y2Z @ C(d['cam'])
        k = min(1, 1280 / d['view'][0]); sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = int(d['view'][0] * k), int(d['view'][1] * k), f[:-5] + '-3d.png'; bpy.ops.render.render(write_still=True)
        for o in set(bpy.data.objects) - fixed: bpy.data.objects.remove(o)
    sys.exit()
kinds = [a for a in args if a in ('map', 'ngang', 'do')] or (['ngang'] if any(a in GOC for a in args) else ['map', 'ngang', 'do']); D = kid(root, 'DoVat'); Q = kid(root, 'Quai')
if 'map' in kinds or 'ngang' in kinds:
    clear(); bd = kid(root, 'BanDo'); add(parts(kid(bd, 'Hinh')))
    def put(n, marks):
        g = parts(kid(D, n))
        for m in kid(bd, 'Moc').findall('Item'):
            if name(m).rstrip('0123456789') == marks: add(g, read(m)['m'])
    put('TruChuong', 'TruChuong'); put('Ruong', 'Ruong'); put('NhaNguyen', 'NhaNguyen')
    ms = {name(m): read(m)['m'] for m in kid(bd, 'Moc').findall('Item')}; add(parts(kid(root, 'SanDau')), ms['SanBoss3']) # sân boss đặt thử ở mốc 3
    random.seed(3)
    for t in range(1, 9):
        for k in range(5): add(parts(kid(Q, ('LinhDaoNgu', 'ChoTro', 'XaThu')[(k + t) % 3])), ms[f'Trai{t}'] @ Matrix.Translation((random.uniform(-11, 11), 0, random.uniform(-11, 11))) @ Matrix.Rotation(random.uniform(0, 6.3), 4, 'Y'))
    if 'map' in kinds:
        flat(); camera((0, 900, 700), (0, 0, 699.9), ortho=640); render('map-tren-cao.png', 1300, 1300); camera((-330, 300, 1130), (0, 0, 690), 26); render('map-cheo.png', 1500, 900)
    if 'ngang' in kinds:
        night(True)
        for n, (e, l) in GOC.items():
            if any(a in GOC for a in args) and n not in args: continue
            y = 6 + (9 if n == 'go' else 0); add([]); eye = (e[0], y, e[1] + 700); near_lamps(eye); camera(eye, (l[0], l[1], l[2] + 700), 20); render(f'ngang-{n}.png', 1200, 640)
if 'do' in kinds:
    clear(); flat(); r = lambda a: Matrix.Rotation(math.radians(a), 4, 'Y'); T = lambda x, y=0, z=0: Matrix.Translation((x, y, z))
    for i, n in enumerate(('LinhDaoNgu', 'XaThu', 'ChoTro')): add(parts(kid(Q, n)), T(i * 6.5) @ r(-28)); add(parts(kid(Q, n)), T(i * 6.5 + 20) @ r(150))
    camera((16.5, 5, -60), (16.5, 3.4, 0), ortho=41); render('bo-quai.png', 1500, 400); clear()
    for i, (f, n) in enumerate((('VuKhi', 'ChuyDai'), ('VuKhiMoi', 'GuomDai'), ('VuKhiMoi', 'RiuLon'), ('VuKhiMoi', 'GiaoDai'))): add(parts(kid(kid(root, f), n)), T(i * 3.4) @ r(65))
    camera((5, 2, -40), (5, 1.8, 0), ortho=15); render('bo-vu-khi.png', 1200, 700); clear()
    for n, x, a in (('NhaNguyen', 0, -30), ('TruChuong', 24, -25), ('Ruong', 36, -30), ('TuiSang', 42, 0), ('DoRoi', 47, 0)): add(parts(kid(D, n)), T(x) @ r(a))
    camera((20, 16, -80), (20, 9, 0), ortho=68); render('bo-do-vat.png', 1500, 800)

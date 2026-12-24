"""Construit coque-3d.html (la visionneuse 3D) à partir de coque-3d.src.html et des fichiers stl/.

    python build_viewer.py            (il faut numpy)

Chaque pièce est remise à sa place dans l'assemblage uniquement par rotation et translation,
comme dans la vraie vie. Les points sont arrondis à 0,01 mm pour alléger la page.
"""
import base64, json, os, re
import numpy as np

ICI = os.path.dirname(os.path.abspath(__file__))
SW, T, FT = 14, 10, 17            # demi-épaisseurs : coque, noyau, crosse avec son cache (voir sniper_s3.scad)
INL_D, INL_T = 1.2, 2.0


def stl(nom):
    t = open(f'{ICI}/stl/{nom}.stl').read()
    return np.array(re.findall(r'vertex (\S+) (\S+) (\S+)', t), float).reshape(-1, 3, 3)


def rot(axe, deg):
    c, s = np.cos(np.radians(deg)), np.sin(np.radians(deg))
    return np.array({'x': [[1, 0, 0], [0, c, -s], [0, s, c]], 'y': [[c, 0, s], [0, 1, 0], [-s, 0, c]]}[axe])


def pose(m, r=None, t=(0, 0, 0)):
    return (m if r is None else m @ r.T) + np.array(t, float)


def deux(nom, z):
    """incrustation plate : à gauche à l'altitude z, et la même, retournée, à droite"""
    m = stl(nom)
    d = m * [1, 1, -1]
    return np.concatenate([pose(m, t=(0, 0, z)), pose(d[:, ::-1], t=(0, 0, -z))])


def vis(nom, points, haut):
    m = pose(pose(stl(nom), t=(0, 0, -2.4)), rot('x', -90))      # tête en z = 0, pointe vers +z
    return np.concatenate([pose(m, rot('x', 180), (*p, haut)) for p in points])


def boutons():
    b = stl('bouton')
    g = [pose(b, t=(x, 29, SW - 1.6)) for x in (120, 134, 148)]
    d = [pose(b, rot('x', 180), (x, 29, -(SW - 1.6))) for x in (120, 134, 148)]
    return np.concatenate(g + d)


def disques():
    b = stl('rouge_disque')
    return np.concatenate([pose(b, t=(164, 80, 12.7)), pose(b, rot('x', 180), (164, 80, -12.7))])


X180 = rot('x', 180)
P = {
    'noyau_g': pose(stl('gauche'), t=(0, -68, 0)),
    'noyau_d': pose(pose(stl('droite'), t=(0, -60, 0)), X180),
    'piston': pose(stl('piston'), t=(9, 20.5, -2.75)),
    'gachette': pose(stl('gachette'), t=(31, -19.5, -3)),
    'loquet': pose(stl('loquet'), t=(54.5, 9, -3)),
    'ressort': stl('ressort') * [1, 11.3 / 13.2, 1] + [41.6, 1.2, -3],
    'garde_g': pose(stl('garde_main_gauche'), X180, (0, 0, SW)),
    'garde_d': pose(stl('garde_main_droite'), t=(0, 0, -SW)),
    'crosse_g': pose(pose(stl('crosse_gauche'), t=(0, 0, -SW)), X180),
    'crosse_d': pose(stl('crosse_droite'), t=(0, 0, -SW)),
    'canon': pose(stl('canon_long'), rot('y', 90), (170.3, 26, 0)),
    'monture': pose(stl('monture'), rot('y', 90)),
    'lunette': pose(stl('lunette'), rot('y', 90), (100, 80, 0)),
    'disques': disques(),
    'boutons': boutons(),
    'ecailles': deux('rouge_ecailles', SW - INL_D),
    'pouce': deux('rouge_trou_pouce', SW - INL_D),
    'talon': deux('rouge_talon', FT - INL_D),
    'cadre': deux('rouge_cadre', FT - INL_D),
    'vis_coque': vis('vis_longue', [(35, 14), (150, 42), (183, 9), (8.5, 41)], SW - 0.3),
    'vis_cache': vis('vis_longue', [(-85, -33)], FT - 0.3),
    'vis_poignee': vis('vis_moyenne', [(12, -55)], T - 0.3),
}
c = stl('carre_crosse')
c = c - (c.reshape(-1, 3).min(0) + c.reshape(-1, 3).max(0)) / 2 + [0, 0, INL_T / 2]
P['carres'] = np.concatenate([pose(c, r, (x, 17, s * (FT - INL_D))) for x in (-97, -77, -57) for r, s in ((None, 1), (X180, -1))])
for st in ('rouge', 'carres', 'nid'):
    P[f'cache_{st}_g'] = pose(stl(f'cache_{st}_gauche'), X180, (0, 0, FT))
    P[f'cache_{st}_d'] = pose(stl(f'cache_{st}_droite'), t=(0, 0, -FT))
for t in 'SML':
    P[f'poignee_{t}'] = pose(stl(f'poignee_{t}'), rot('x', -90), (0, -78, 0))


def pack(m):
    """points uniques en 1/100 mm (uint16) + index des triangles, en base64"""
    q = np.round(m.reshape(-1, 3) * 100).astype(int)
    o = q.min(0)
    v, i = np.unique(q - o, axis=0, return_inverse=True)
    i = i.reshape(-1, 3)
    i = i[(i[:, 0] != i[:, 1]) & (i[:, 1] != i[:, 2]) & (i[:, 0] != i[:, 2])]
    assert v.max() < 65536 and len(v) < 65536
    b = lambda a: base64.b64encode(a.astype('<u2').tobytes()).decode()
    return {'o': (o / 100).tolist(), 'v': b(v), 'i': b(i)}


js = 'window.SNIPER_PARTS = ' + json.dumps({k: pack(m) for k, m in P.items()}, separators=(',', ':')) + ';'
src = open(f'{ICI}/coque-3d.src.html', encoding='utf-8').read()
assert src.count('/*PARTS*/') == 1
page = src.replace('/*PARTS*/', js)
open(f'{ICI}/coque-3d.html', 'w', encoding='utf-8', newline='\n').write(page)
x = np.concatenate([m.reshape(-1, 3) for m in P.values()])
print(f'coque-3d.html : {len(page) / 1e6:.1f} Mo, {len(P)} pièces, longueur {np.ptp(x[:, 0]) / 10:.1f} cm')

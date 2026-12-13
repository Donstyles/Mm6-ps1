# PROTOTYPE - NOT FOR PRODUCTION
# Brings the service's rigged model inside the art bible's figure rules:
#   1. cuts the triangles to a target (quadric edge collapse, pymeshlab),
#   2. unwraps the cut mesh again (xatlas) and bakes the service's colour onto it at a small size,
#   3. flattens that colour into a few plain fields (k-means) with a little soft mottle kept,
#   4. carries the service's skin weights over to the cut mesh (closest point on the original),
#   5. writes a skinned .glb with the service's skeleton and the new mesh and texture.
# Second pass options: --teeth adds a row of needle teeth as geometry (the accent, in a bone
# colour); --steps holds the sheet to a fixed palette of at most 16 tones with no blur baked in,
# and paints the jaw in the darkest field so the attacking part carries the strongest contrast.
# Usage (run from a directory that holds no downloads):
#   python3 -I tools/build_model.py <rigged.glb> <out_dir> [--faces 560] [--tex 128] [--fields 4]
import argparse
import io
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_io  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("src")
ap.add_argument("out")
ap.add_argument("--faces", type=int, default=560)
ap.add_argument("--tex", type=int, default=128)
ap.add_argument("--fields", type=int, default=4)
ap.add_argument("--mottle", type=float, default=0.35)
ap.add_argument("--min_part", type=int, default=0, help="drop loose parts with fewer faces than this before cutting")
ap.add_argument("--teeth", type=int, default=0, help="second pass: teeth on each side of each jaw, added as geometry")
ap.add_argument("--steps", type=int, default=0, help="second pass: tones per body field; the sheet is then held to a fixed palette")
ap.add_argument("--leg_mix", type=float, default=0.0, help="third pass: move the reddest field this far toward the body green's hue, at its own brightness")
ap.add_argument("--leg_green", type=int, default=0, help="fourth pass: the legs' field takes the body green's ramp this many steps darker")
ap.add_argument("--jaw_from", type=float, default=0.33, help="second pass: texels beyond this z (and above jaw_y) belong to the jaw field")
args = ap.parse_args()

import pymeshlab  # noqa: E402
import trimesh  # noqa: E402
import xatlas  # noqa: E402
from PIL import Image, ImageFilter  # noqa: E402
from scipy import ndimage  # noqa: E402

j, binc = glb_io.read_glb(args.src)
prim = j["meshes"][0]["primitives"][0]
A = prim["attributes"]
P = glb_io.accessor(j, binc, A["POSITION"]).astype(np.float64)
UV = glb_io.accessor(j, binc, A["TEXCOORD_0"]).astype(np.float64)
JO = glb_io.accessor(j, binc, A["JOINTS_0"]).astype(np.int64)
WE = glb_io.accessor(j, binc, A["WEIGHTS_0"]).astype(np.float64)
F = glb_io.accessor(j, binc, prim["indices"]).reshape(-1, 3).astype(np.int64)
src_img = Image.open(io.BytesIO(glb_io.image_bytes(j, binc, 0))).convert("RGB")
n_joints = len(j["skins"][0]["joints"])
print("source: %d triangles, %d vertices, %d joints, texture %s" % (len(F), len(P), n_joints, src_img.size))

# dense per-vertex weights (n_verts x n_joints) so they interpolate cleanly
Wd = np.zeros((len(P), n_joints))
for k in range(4):
    np.add.at(Wd, (np.arange(len(P)), JO[:, k]), WE[:, k])

src_mesh = trimesh.Trimesh(P, F, process=False)

# ---- 1. cut: weld by position first so seams do not split the surface
weld = trimesh.Trimesh(P, F, process=True)  # merges equal positions
weld.remove_unreferenced_vertices()
if args.min_part:
    parts = weld.split(only_watertight=False)
    keep = [p for p in parts if len(p.faces) >= args.min_part]
    print("loose parts: %d, kept %d (dropped %d faces)" % (len(parts), len(keep), sum(len(p.faces) for p in parts) - sum(len(p.faces) for p in keep)))
    weld = trimesh.util.concatenate(keep)
ms = pymeshlab.MeshSet()
ms.add_mesh(pymeshlab.Mesh(weld.vertices, weld.faces))
ms.meshing_decimation_quadric_edge_collapse(targetfacenum=args.faces, preservenormal=True, preservetopology=False,
                                            optimalplacement=True, planarquadric=True, qualitythr=0.4,
                                            autoclean=True)
cm = ms.current_mesh()
V2 = cm.vertex_matrix()
F2 = cm.face_matrix()
print("cut: %d triangles, %d vertices" % (len(F2), len(V2)))

# ---- 2. unwrap again
vmap, F3, UV3 = xatlas.parametrize(V2, F2)
V3 = V2[vmap]
MARGIN = 0.94 if (args.teeth or args.steps) else 1.0  # second pass: a strip at the edge holds the accent colour
UV3 = UV3 * MARGIN
print("unwrapped: %d vertices after seams" % len(V3))

# ---- 3. bake: supersample the atlas, find each texel's place on the original, read its colour
S = args.tex * 4
blur_src = src_img.filter(ImageFilter.GaussianBlur(radius=src_img.width / 256))
src_arr = np.asarray(blur_src).astype(np.float64) / 255.0
H, W = src_arr.shape[:2]
pos_img = np.zeros((S, S, 3))
cov = np.zeros((S, S), bool)
for tri in F3:
    uv = UV3[tri] * S
    p = V3[tri]
    mn = np.floor(uv.min(0)).astype(int)
    mx = np.ceil(uv.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(mn[0], mx[0] + 1), np.arange(mn[1], mx[1] + 1))
    pts = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
    T = np.array([[uv[0, 0] - uv[2, 0], uv[1, 0] - uv[2, 0]], [uv[0, 1] - uv[2, 1], uv[1, 1] - uv[2, 1]]])
    if abs(np.linalg.det(T)) < 1e-12:
        continue
    l12 = np.linalg.solve(T, (pts - uv[2]).T).T
    l3 = 1 - l12.sum(1)
    bary = np.column_stack([l12, l3])
    inside = (bary >= -0.02).all(1)
    xi = xs.ravel()[inside]
    yi = ys.ravel()[inside]
    ok = (xi >= 0) & (xi < S) & (yi >= 0) & (yi < S)
    xi, yi, b = xi[ok], yi[ok], bary[inside][ok]
    pos_img[yi, xi] = b @ p
    cov[yi, xi] = True
q = pos_img[cov]
closest, dist, tid = trimesh.proximity.closest_point(src_mesh, q)
bc = trimesh.triangles.points_to_barycentric(src_mesh.triangles[tid], closest)
uvq = (UV[F[tid]] * bc[:, :, None]).sum(1)
px = np.clip((uvq[:, 0] % 1.0) * W, 0, W - 1).astype(int)
py = np.clip((uvq[:, 1] % 1.0) * H, 0, H - 1).astype(int)  # glTF UV: v down from the top
col = src_arr[py, px]
print("baked %d texels (mean distance to the original %.4f m)" % (len(q), dist.mean()))

# ---- fields: k-means in colour, then field colour plus a little of the original's variation
rng = np.random.default_rng(1)
K = args.fields
cent = col[rng.choice(len(col), K, replace=False)]
for _ in range(40):
    lab = np.argmin(((col[:, None, :] - cent[None]) ** 2).sum(2), 1)
    cent = np.array([col[lab == k].mean(0) if (lab == k).any() else cent[k] for k in range(K)])
lab = np.argmin(((col[:, None, :] - cent[None]) ** 2).sum(2), 1)
flat = cent[lab] + args.mottle * (col - cent[lab])
for k in range(K):
    print("field %d: rgb %s share %.2f" % (k, (cent[k] * 255).astype(int), (lab == k).mean()))
if args.leg_mix > 0.0:
    # third pass: the legs' red-brown field joins the body's colour family: its colour is moved
    # toward the green field's hue at the brown field's own brightness (a darker olive-brown)
    W = np.array([0.3, 0.59, 0.11])
    g = max(range(K), key=lambda k: cent[k][1] - cent[k][0] - 0.3 * cent[k].sum())
    b = max(range(K), key=lambda k: cent[k][0] - cent[k][2] - 0.5 * abs(cent[k][0] - cent[k][1]) if k != g else -9)
    olive = cent[g] * (cent[b] @ W) / max(cent[g] @ W, 1e-3)
    new = (1 - args.leg_mix) * cent[b] + args.leg_mix * olive
    col[lab == b] = col[lab == b] - cent[b] + new
    print("legs: field %d %s -> %s (toward field %d)" % (b, (cent[b] * 255).astype(int), (new * 255).astype(int), g))
    cent[b] = new
BONE = np.array([0.86, 0.82, 0.70])
palette = None
if args.steps:
    # second pass: each field in a few tones (its own colour at the luminance quantiles of its
    # texels), the jaw in one dark field, the teeth in one bone colour: at most 16 on the sheet
    lum = col @ np.array([0.3, 0.59, 0.11])
    pal = []
    flat = np.zeros_like(col)
    for k in range(K):
        m = lab == k
        ql = np.quantile(lum[m], np.linspace(0, 1, args.steps + 1))
        cl = cent[k] @ np.array([0.3, 0.59, 0.11])
        steps = []
        for t in range(args.steps):
            mm = m & (lum >= ql[t]) & (lum <= ql[t + 1])
            target = lum[mm].mean() if mm.any() else cl
            target = cl + args.mottle * 2.0 * (target - cl)   # keep the steps close: one colour from afar
            steps.append(np.clip(cent[k] * target / max(cl, 1e-3), 0, 1))
        for t in range(args.steps):
            mm = m & (lum >= ql[t]) & (lum <= ql[t + 1])
            flat[mm] = steps[t]
        pal += steps
        steps_by_field = locals().setdefault("steps_by_field", {})
        steps_by_field[k] = (steps, m, ql)
    if args.leg_green:
        # fourth pass: the legs (the reddest field) go onto the body green's ramp, N steps darker
        # than the flank: each leg tone is the matching green tone times (step ratio)^N
        W = np.array([0.3, 0.59, 0.11])
        g = max(range(K), key=lambda k: cent[k][1] - cent[k][0] - 0.3 * cent[k].sum())
        b = max(range(K), key=lambda k: cent[k][0] - cent[k][2] - 0.5 * abs(cent[k][0] - cent[k][1]) if k != g else -9)
        gs = steps_by_field[g][0]
        ratio = (gs[0] @ W) / max(gs[1] @ W, 1e-3)
        legs = [np.clip(t * ratio ** args.leg_green, 0, 1) for t in gs]
        bs, bm, bq = steps_by_field[b]
        for t in range(args.steps):
            mm = bm & (lum >= bq[t]) & (lum <= bq[t + 1])
            flat[mm] = legs[t]
        pal = [x for x in pal if not any(x is y for y in bs)] + legs
        print("legs: field %d onto field %d's ramp, %d steps darker (step ratio %.3f): %s" % (b, g, args.leg_green, ratio, [tuple((l * 255).astype(int)) for l in legs]))
    # the jaw: the back's green, two steps darker, so the pale teeth on it are the strongest contrast
    green = max(range(K), key=lambda k: cent[k][1] - cent[k][0] - 0.3 * cent[k].sum())
    jaw_col = np.clip(cent[green] * 0.62, 0, 1)
    jaw_m = (q[:, 2] > args.jaw_from) & (q[:, 1] > 0.30)
    flat[jaw_m] = jaw_col
    # the eye: a pale rim round a dark centre on each side of the head (a colour, not a highlight)
    for sx in (-1.0, 1.0):
        dd = np.linalg.norm(q - np.array([sx * 0.112, 0.495, 0.26]), axis=1)
        flat[dd < 0.026] = BONE
        flat[dd < 0.015] = jaw_col
    pal += [jaw_col, BONE]
    palette = np.array(pal)
    print("palette: %d tones (%d fields x %d steps, one jaw field, one bone accent); jaw texels %d" % (len(palette), K, args.steps, jaw_m.sum()))
big = np.zeros((S, S, 3))
big[cov] = flat
# dilate the islands outwards so filtering and mipmaps never reach the empty atlas
idx = ndimage.distance_transform_edt(~cov, return_distances=False, return_indices=True)
big = big[idx[0], idx[1]]
if MARGIN < 1.0:
    edge = int(S * MARGIN) + 2
    big[edge:, :] = BONE
    big[:, edge:] = BONE
img = Image.fromarray((np.clip(big, 0, 1) * 255).astype(np.uint8))
if palette is None:
    img = img.resize((args.tex, args.tex), Image.LANCZOS).filter(ImageFilter.GaussianBlur(radius=0.6))
else:
    # no blur on the sheet: the softness comes from filtering when it is drawn. Every texel is
    # put on the nearest palette tone, so the sheet holds exactly the palette.
    small = np.asarray(img.resize((args.tex, args.tex), Image.BOX)).astype(np.float64) / 255.0
    d = ((small[:, :, None, :] - palette[None, None]) ** 2).sum(3)
    small = palette[np.argmin(d, 2)]
    img = Image.fromarray((small * 255 + 0.5).astype(np.uint8))
os.makedirs(args.out, exist_ok=True)
tex_name = "crea_needlejaw_a_%d.png" % args.tex
img.save(os.path.join(args.out, tex_name))
buf = io.BytesIO()
img.save(buf, "PNG")
tones = len(np.unique(np.asarray(img).reshape(-1, 3) // 8, axis=0))
exact = len(np.unique(np.asarray(img).reshape(-1, 3), axis=0))
print("texture %dx%d written, %d distinct colours (%d at 5 bits a channel)" % (args.tex, args.tex, exact, tones))

# ---- 4. weights: closest point on the original, weights interpolated, top four kept
closest, dist, tid = trimesh.proximity.closest_point(src_mesh, V3)
bc = trimesh.triangles.points_to_barycentric(src_mesh.triangles[tid], closest)
Wn = (Wd[F[tid]] * bc[:, :, None]).sum(1)
order = np.argsort(-Wn, 1)[:, :4]
J4 = order
W4 = np.take_along_axis(Wn, order, 1)
W4 = np.clip(W4, 0, None)
W4 /= W4.sum(1, keepdims=True)
print("weights carried over (mean distance %.4f m)" % dist.mean())

# ---- normals of the cut mesh, smooth across the whole surface (positions welded)
tm = trimesh.Trimesh(V2, F2, process=False)
N3 = tm.vertex_normals[vmap]

# ---- second pass: teeth as geometry, each a thin three-sided spike bound rigidly to its jaw bone
if args.teeth:
    names = [j["nodes"][i]["name"] for i in j["skins"][0]["joints"]]
    def jaw_half_width(z, y):
        m = (np.abs(P[:, 2] - z) < 0.03) & (np.abs(P[:, 1] - y) < 0.035)
        return np.abs(P[m, 0]).max() if m.any() else 0.03
    TV, TN, TJ, TW = [], [], [], []
    zs = np.linspace(0.40, 0.97, args.teeth)
    for upper in (True, False):
        for side in (-1.0, 1.0):
            for i, z in enumerate(zs):
                z = z + (0.0 if upper else 0.5 * (zs[1] - zs[0]))
                if z > 0.99:
                    continue
                y0 = 0.432 if upper else 0.418
                taper = 1.0 - 0.45 * (z - 0.40) / 0.6        # shorter toward the tip
                ln = 0.075 * taper
                xw = jaw_half_width(z, y0) * 0.8
                base = np.array([side * xw, y0, z])
                tip = base + np.array([side * 0.55 * ln, (-1 if upper else 1) * 0.8 * ln, 0.15 * ln])
                w = 0.011 * taper
                b0 = base + np.array([0, 0, -w])
                b1 = base + np.array([0, 0, w])
                b2 = base + np.array([-side * w, 0, 0])
                bone = ("head_02" if z < 0.74 else "head_01") if upper else ("jaw_01" if z < 0.74 else "jaw")
                bi = names.index(bone)
                c = (b0 + b1 + b2) / 3.0
                for a, b in ((b0, b1), (b1, b2), (b2, b0)):
                    tri = [a, b, tip]
                    n = np.cross(tri[1] - tri[0], tri[2] - tri[0])
                    if np.dot(n, (a + b) / 2 - c) < 0:   # face outward from the tooth's axis
                        tri = [b, a, tip]
                        n = -n
                    n = n / (np.linalg.norm(n) + 1e-12)
                    TV += tri
                    TN += [n] * 3
                    TJ += [[bi, 0, 0, 0]] * 3
                    TW += [[1.0, 0, 0, 0]] * 3
    TV = np.array(TV)
    nt = len(TV) // 3
    base_i = len(V3)
    V3 = np.vstack([V3, TV])
    N3 = np.vstack([N3, np.array(TN)])
    UV3 = np.vstack([UV3, np.tile([0.975, 0.975], (len(TV), 1))])
    J4 = np.vstack([J4, np.array(TJ)])
    W4 = np.vstack([W4, np.array(TW)])
    F3 = np.vstack([F3, np.arange(base_i, base_i + len(TV)).reshape(-1, 3)])
    print("teeth: %d spikes, %d triangles added" % (nt // 3, nt))

# ---- 5. write the glb: the service's nodes and skin, the new mesh, material and texture
wr = glb_io.Writer()
a_pos = wr.add(V3, 5126, "VEC3", 34962, minmax=True)
a_nrm = wr.add(N3, 5126, "VEC3", 34962)
a_uv = wr.add(UV3, 5126, "VEC2", 34962)
a_j = wr.add(J4, 5123, "VEC4", 34962)
a_w = wr.add(W4, 5126, "VEC4", 34962)
a_i = wr.add(F3.reshape(-1), 5125, "SCALAR", 34963)
ibm = glb_io.accessor(j, binc, j["skins"][0]["inverseBindMatrices"])
a_ibm = wr.add(ibm, 5126, "MAT4")
img_view = wr.add_image(buf.getvalue())
out = {
    "asset": {"version": "2.0", "generator": "figure-route-spike build_model.py"},
    "scene": 0,
    "scenes": j["scenes"],
    "nodes": j["nodes"],
    "skins": [dict(j["skins"][0], inverseBindMatrices=a_ibm)],
    "meshes": [{"name": "needlejaw", "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TEXCOORD_0": a_uv, "JOINTS_0": a_j, "WEIGHTS_0": a_w}, "indices": a_i, "material": 0}]}],
    "materials": [{"name": "needlejaw_skin", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0.0, "roughnessFactor": 1.0}}],
    "textures": [{"source": 0, "sampler": 0}],
    "samplers": [{"magFilter": 9729, "minFilter": 9987}],
    "images": [{"bufferView": img_view, "mimeType": "image/png"}],
}
for n in out["nodes"]:
    if "mesh" in n:
        n["name"] = "needlejaw"
glb_path = os.path.join(args.out, "crea_needlejaw_a.glb")
wr.save(glb_path, out)
print("wrote %s (%d bytes): %d triangles, %d vertices, %d joints" % (glb_path, os.path.getsize(glb_path), len(F3), len(V3), n_joints))
print("smallest width of the mesh box (for shadow_min 0.15 m): %.3f m" % (V3.max(0) - V3.min(0)).min())

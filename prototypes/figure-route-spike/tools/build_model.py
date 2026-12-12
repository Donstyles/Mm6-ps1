# PROTOTYPE - NOT FOR PRODUCTION
# Brings the service's rigged model inside the art bible's figure rules:
#   1. cuts the triangles to a target (quadric edge collapse, pymeshlab),
#   2. unwraps the cut mesh again (xatlas) and bakes the service's colour onto it at a small size,
#   3. flattens that colour into a few plain fields (k-means) with a little soft mottle kept,
#   4. carries the service's skin weights over to the cut mesh (closest point on the original),
#   5. writes a skinned .glb with the service's skeleton and the new mesh and texture.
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
big = np.zeros((S, S, 3))
big[cov] = flat
# dilate the islands outwards so filtering and mipmaps never reach the empty atlas
idx = ndimage.distance_transform_edt(~cov, return_distances=False, return_indices=True)
big = big[idx[0], idx[1]]
img = Image.fromarray((np.clip(big, 0, 1) * 255).astype(np.uint8))
img = img.resize((args.tex, args.tex), Image.LANCZOS).filter(ImageFilter.GaussianBlur(radius=0.6))
os.makedirs(args.out, exist_ok=True)
tex_name = "crea_needlejaw_a_%d.png" % args.tex
img.save(os.path.join(args.out, tex_name))
buf = io.BytesIO()
img.save(buf, "PNG")
tones = len(np.unique(np.asarray(img).reshape(-1, 3) // 8, axis=0))
print("texture %dx%d written, %d distinct colours at 5 bits a channel" % (args.tex, args.tex, tones))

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

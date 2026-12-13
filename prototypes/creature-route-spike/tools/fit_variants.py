# PROTOTYPE - NOT FOR PRODUCTION
# Makes the detail variants of route C from model/needlejaw_c.glb, locally (no service call):
#   1. the mouth: the snout's upper and lower jaws are separate shells in the model; the rig's jaw
#      weights were smeared over both, so the lower jaw shell is given wholly to the bone jaw_01
#      and the upper snout wholly to head (a stiff snout that opens like a hinge, not like rubber)
#   2. the snout is straightened (the 3D service bent it about 24 degrees sideways, from the
#      owner's three-quarter picture where the head turns to the eye): the head and its bones are
#      turned back about the head joint and the result is kept as the new rest pose
#   3. teeth: closed three-sided teeth along both lips of both jaws, rigid on head or jaw_01, so the
#      tooth row is part of the silhouette and not paper triangles
#   4. decimation of the geometry only (quadric edge collapse, pymeshlab), with a budget per region
#      so the head, jaw and the feet keep more of their triangles than the body; the source atlas was
#      too fragmented for a texture-keeping collapse, so a new atlas is unwrapped (xatlas)
#   5. skin weights re-transferred from the full model (closest point on its surface, weights mixed
#      by the point's place in that triangle, the four largest kept), smooth normals
#   6. the texture: colour graded toward the world's palette in Lab (olive, less saturated, the scale
#      pattern's fine contrast lowered), baked onto the new atlas by closest point on the full model,
#      softened, filtered down (Lanczos) and its islands grown outward so filtering does not pull in seams
# Usage (from the repository root):
#   python3 -I prototypes/creature-route-spike/tools/fit_variants.py <src.glb> <out_dir> \
#       name:triangles:texture_px[:teeth_per_row] [...]   e.g. c1:4000:512:14 c2:2000:256:10 c3:1000:256:7
# Writes <out_dir>/needlejaw_<name>.glb and prints the figures.
import copy
import io
import json
import os
import sys

import numpy as np
import pymeshlab
import trimesh
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_io  # noqa: E402

HEAD_BONES = ["head", "head_01", "head_02", "jaw", "jaw_01"]
MOUTH_CUT_Z = 0.53      # forward of this the jaws are two separate shells
HINGE_Z = 0.42          # the mouth corner fades out to here
# share of the triangle budget per region (head and jaw, feet, the rest)
BUDGET = {"head": 0.30, "feet": 0.14}

# the world's palette, measured on textures/paving.png and dressed.png (CIE Lab): chroma about
# 8 to 11, hue about 91 degrees; moss is chroma 21, hue 114. The creature is kept a little more
# coloured than stone (an animal, olive), its hue moved from 83 (yellow-brown, which the warm torch
# turns orange) toward 106 (olive; checked under the torch: the flank renders about hue 40-45, saturation under 0.6, not orange)
TARGET_CHROMA = 12.5
TARGET_HUE = 106.0
TARGET_L = 41.0
BASE_L_KEEP = 0.75      # broad light and dark (pale belly, darker back) kept at this share
DETAIL_L_KEEP = 0.30    # the fine scale pattern's light and dark kept at this share
DETAIL_AB_KEEP = 0.25
BROAD_SIGMA = 7.0       # px at 1024: what counts as broad patches
TOOTH_LEN = 0.016       # metres, the longest (back) tooth; they shorten toward the snout tip
TOOTH_W = 0.0045        # half the tooth's base along the jaw


# ------------------------------------------------------------------ colour
def srgb_to_lab(rgb):
    c = rgb / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ M.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def lab_to_srgb(lab):
    fy = (lab[..., 0] + 16) / 116
    fx = fy + lab[..., 1] / 500
    fz = fy - lab[..., 2] / 200
    f = np.stack([fx, fy, fz], -1)
    xyz = np.where(f > 0.206897, f ** 3, (f - 16 / 116) / 7.787) * np.array([0.95047, 1.0, 1.08883])
    Mi = np.linalg.inv(np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]]))
    c = np.clip(xyz @ Mi.T, 0, 1)
    c = np.where(c <= 0.0031308, 12.92 * c, 1.055 * c ** (1 / 2.4) - 0.055)
    return np.clip(c * 255, 0, 255)


def lab_stats(rgb, mask=None):
    lab = srgb_to_lab(rgb.astype(float))
    if mask is not None:
        lab = lab[mask]
    lab = lab.reshape(-1, 3)
    C = np.hypot(lab[:, 1], lab[:, 2])
    return {"L": float(lab[:, 0].mean()), "sdL": float(lab[:, 0].std()), "chroma": float(C.mean()),
            "hue": float(np.degrees(np.arctan2(lab[:, 2].mean(), lab[:, 1].mean())))}


# ------------------------------------------------------------------ texture helpers
def push_pull(c, m):
    """Fills the pixels outside mask m from the inside (pyramid average), so filters see no gaps."""
    if m.all():
        return c
    h, w = m.shape
    if h <= 2 or w <= 2 or not m.any():
        fill = c[m].mean(0) if m.any() else np.zeros(c.shape[-1])
        out = c.copy()
        out[~m] = fill
        return out
    h2, w2 = h // 2, w // 2
    cm = (c * m[..., None])[:h2 * 2, :w2 * 2].reshape(h2, 2, w2, 2, -1).sum((1, 3))
    mm = m[:h2 * 2, :w2 * 2].reshape(h2, 2, w2, 2).sum((1, 3))
    c2 = cm / np.maximum(mm, 1e-6)[..., None]
    c2 = push_pull(c2, mm > 0)
    up = np.repeat(np.repeat(c2, 2, 0), 2, 1)
    up = np.pad(up, ((0, h - up.shape[0]), (0, w - up.shape[1]), (0, 0)), mode="edge")
    return np.where(m[..., None], c, up)


def masked_blur(c, m, sigma):
    """Blurs inside the islands only (normalised convolution), then fills outside again."""
    w = ndimage.gaussian_filter(m.astype(float), sigma, mode="wrap")
    out = np.stack([ndimage.gaussian_filter(c[..., k] * m, sigma, mode="wrap") for k in range(c.shape[-1])], -1)
    out = out / np.maximum(w, 1e-6)[..., None]
    return push_pull(np.where(m[..., None], out, 0), m)


def island_mask(UV, I, size):
    im = Image.new("L", (size, size), 0)
    dr = ImageDraw.Draw(im)
    for t in I:
        dr.polygon([(float(UV[k, 0] * size), float(UV[k, 1] * size)) for k in t], fill=255)
    m = np.asarray(im) > 0
    return ndimage.binary_dilation(m, iterations=1)


def grade_texture(img, UV, I):
    """Returns the graded texture at its own size (islands filled outward) and figures before."""
    src = np.asarray(img.convert("RGB")).astype(float)
    S = src.shape[0]
    m = island_mask(UV, I, S)
    src = push_pull(np.where(m[..., None], src, 0), m)
    lab = srgb_to_lab(src)
    before = lab_stats(src, m)
    base = masked_blur(lab, m, BROAD_SIGMA)
    detail = lab - base
    # the broad colour: lightness pulled toward the target, chroma scaled, hue turned to olive
    a, b = base[..., 1], base[..., 2]
    C = np.hypot(a, b)
    h = np.arctan2(b, a)
    Cm = np.hypot(a[m], b[m]).mean()
    hm = np.arctan2(b[m].mean(), a[m].mean())
    h2 = h + (np.radians(TARGET_HUE) - hm)
    C2 = C * (TARGET_CHROMA / Cm)
    Lm = base[..., 0][m].mean()
    L2 = TARGET_L + (base[..., 0] - Lm) * BASE_L_KEEP
    out = np.stack([L2 + detail[..., 0] * DETAIL_L_KEEP,
                    C2 * np.cos(h2) + detail[..., 1] * DETAIL_AB_KEEP,
                    C2 * np.sin(h2) + detail[..., 2] * DETAIL_AB_KEEP], -1)
    rgb = lab_to_srgb(out)
    rgb = masked_blur(rgb, m, 1.0)                       # a gentle blur at full size
    return rgb, before


def closest_on_tris(Q, A, B, C):
    """Closest points on triangles (A, B, C) to points Q, all (n, 3); returns points and barycentrics."""
    ab, ac, ap = B - A, C - A, Q - A
    d1, d2 = (ab * ap).sum(1), (ac * ap).sum(1)
    bp = Q - B
    d3, d4 = (ab * bp).sum(1), (ac * bp).sum(1)
    cp = Q - C
    d5, d6 = (ab * cp).sum(1), (ac * cp).sum(1)
    va = d3 * d6 - d5 * d4
    vb = d5 * d2 - d1 * d6
    vc = d1 * d4 - d3 * d2
    den = np.where(np.abs(va + vb + vc) < 1e-20, 1e-20, va + vb + vc)
    v = vb / den
    w = vc / den
    bary = np.stack([1 - v - w, v, w], 1)
    # outside regions: fall back to the edges, clamped
    out = (bary < 0).any(1)
    if out.any():
        best = None
        for (P0, P1, i0, i1) in ((A, B, 0, 1), (B, C, 1, 2), (C, A, 2, 0)):
            e = P1[out] - P0[out]
            t = np.clip(((Q[out] - P0[out]) * e).sum(1) / np.maximum((e * e).sum(1), 1e-20), 0, 1)
            pt = P0[out] + e * t[:, None]
            dd = ((Q[out] - pt) ** 2).sum(1)
            bb = np.zeros((out.sum(), 3))
            bb[np.arange(out.sum()), i0] = 1 - t
            bb[np.arange(out.sum()), i1] = t
            if best is None:
                best = [dd, bb]
            else:
                k = dd < best[0]
                best[0] = np.where(k, dd, best[0])
                best[1] = np.where(k[:, None], bb, best[1])
        bary[out] = best[1]
    pts = bary[:, :1] * A + bary[:, 1:2] * B + bary[:, 2:] * C
    return pts, bary


class Surface:
    """The full model's surface, for closest-point look-ups (candidate triangles from a k-d tree)."""

    def __init__(self, P, F):
        from scipy.spatial import cKDTree
        self.P, self.F = P, F
        self.cent = P[F].mean(1)
        self.tree = cKDTree(self.cent)

    def closest(self, Q, k=12):
        _, cand = self.tree.query(Q, k=k)
        best_d = np.full(len(Q), np.inf)
        best_t = np.zeros(len(Q), int)
        best_b = np.zeros((len(Q), 3))
        for c in range(k):
            t = cand[:, c]
            tri = self.P[self.F[t]]
            pts, bary = closest_on_tris(Q, tri[:, 0], tri[:, 1], tri[:, 2])
            dd = ((Q - pts) ** 2).sum(1)
            better = dd < best_d
            best_d[better], best_t[better], best_b[better] = dd[better], t[better], bary[better]
        return best_t, best_b, np.sqrt(best_d)


def bake(V, F, UVn, surf, UVsrc, Isrc, src_rgb, size):
    """Paints the new atlas (UVn per corner, (nf, 3, 2)) by looking up the full model's graded
    texture at the closest point of its surface to each texel's place on the new surface."""
    img = np.zeros((size, size, 3))
    m = np.zeros((size, size), bool)
    pts_all, pix_all = [], []
    for f in range(len(F)):
        uv = UVn[f] * size
        lo = np.floor(uv.min(0) - 0.5).astype(int)
        hi = np.ceil(uv.max(0) + 0.5).astype(int)
        xs, ys = np.meshgrid(np.arange(max(lo[0], 0), min(hi[0], size)), np.arange(max(lo[1], 0), min(hi[1], size)))
        if xs.size == 0:
            continue
        c = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
        T = np.array([[uv[0, 0] - uv[2, 0], uv[1, 0] - uv[2, 0]], [uv[0, 1] - uv[2, 1], uv[1, 1] - uv[2, 1]]])
        if abs(np.linalg.det(T)) < 1e-12:
            continue
        l12 = np.linalg.solve(T, (c - uv[2]).T).T
        l = np.concatenate([l12, 1 - l12.sum(1, keepdims=True)], 1)
        inside = (l > -0.02).all(1)        # a sliver of overlap so island edges are covered
        if not inside.any():
            continue
        l = np.clip(l[inside], 0, 1)
        l /= l.sum(1, keepdims=True)
        pts_all.append(l @ V[F[f]])
        pix_all.append(np.stack([ys.ravel()[inside], xs.ravel()[inside]], 1))
    Q = np.concatenate(pts_all)
    pix = np.concatenate(pix_all)
    t, bary, dist = surf.closest(Q)
    uvs = (UVsrc[Isrc[t]] * bary[:, :, None]).sum(1)
    S = src_rgb.shape[0]
    x = np.mod(uvs[:, 0] * S - 0.5, S)
    y = np.mod(uvs[:, 1] * S - 0.5, S)
    for k in range(3):
        img[pix[:, 0], pix[:, 1], k] = ndimage.map_coordinates(src_rgb[..., k], [y, x], order=1, mode="wrap")
    m[pix[:, 0], pix[:, 1]] = True
    return img, m, float(np.percentile(dist, 99))


# ------------------------------------------------------------------ the model
def load(path):
    j, b = glb_io.read_glb(path)
    pr = j["meshes"][0]["primitives"][0]
    A = pr["attributes"]
    d = {"j": j, "b": b}
    d["P"] = glb_io.accessor(j, b, A["POSITION"]).astype(np.float64)
    d["UV"] = glb_io.accessor(j, b, A["TEXCOORD_0"]).astype(np.float64)
    Jn = glb_io.accessor(j, b, A["JOINTS_0"]).astype(int)
    Wt = glb_io.accessor(j, b, A["WEIGHTS_0"]).astype(np.float64)
    d["I"] = glb_io.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(int)
    joints = j["skins"][0]["joints"]
    d["joints"] = joints
    d["names"] = [j["nodes"][k]["name"] for k in joints]
    W = np.zeros((len(d["P"]), len(joints)))
    for c in range(4):
        np.add.at(W, (np.arange(len(W)), Jn[:, c]), Wt[:, c])
    d["W"] = W / W.sum(1, keepdims=True)
    # joint places (all rests are pure translations in this rig)
    par = {}
    for i, nd in enumerate(j["nodes"]):
        for c in nd.get("children", []):
            par[c] = i
    d["par"] = par
    pos = {}

    def world(i):
        if i in pos:
            return pos[i]
        nd = j["nodes"][i]
        if "rotation" in nd or "scale" in nd:
            raise ValueError("expected translation-only joints")
        t = np.array(nd.get("translation", [0, 0, 0]), float)
        if "matrix" in nd:
            M = np.array(nd["matrix"]).reshape(4, 4).T
            if not np.allclose(M[:3, :3], np.eye(3)):
                raise ValueError("expected identity matrices")
            t = M[:3, 3]
        p = t + (world(par[i]) if i in par else 0)
        pos[i] = p
        return p
    d["jpos"] = np.array([world(k) for k in joints])
    d["nodepos"] = {i: world(i) for i in range(len(j["nodes"])) if "mesh" not in j["nodes"][i]}
    img_b = glb_io.image_bytes(j, b, 0)
    d["tex"] = Image.open(io.BytesIO(img_b)).convert("RGB")
    img = np.asarray(d["tex"])
    return d


def weld(P):
    key, first, inv = np.unique(np.round(P, 6), axis=0, return_index=True, return_inverse=True)
    return first, inv.ravel()


def reweight_jaw(d):
    P, W, I, names = d["P"], d["W"], d["I"], d["names"]
    hs = [names.index(n) for n in HEAD_BONES]
    head, jaw = names.index("head"), names.index("jaw_01")
    first, inv = weld(P)
    Pw = P[first]
    Fw = inv[I]
    front = np.all(Pw[Fw][:, :, 2] > MOUTH_CUT_Z, axis=1)
    F = Fw[front]
    n = len(Pw)
    A = coo_matrix((np.ones(F.size), (F[:, [0, 1, 2]].ravel(), F[:, [1, 2, 0]].ravel())), shape=(n, n))
    nc, lab = connected_components(A, directed=False)
    used = np.unique(F)
    counts = np.bincount(lab[used], minlength=nc)
    big = np.argsort(counts)[-2:]
    ys = [Pw[used][lab[used] == k][:, 1].mean() for k in big]
    low_comp = big[int(np.argmin(ys))]
    up_comp = big[int(np.argmax(ys))]
    lower_w = np.zeros(n)
    lower_w[used[lab[used] == low_comp]] = 1.0
    # the mouth line at the cut: between the lower shell's top and the upper shell's bottom
    near = np.abs(Pw[:, 2] - MOUTH_CUT_Z - 0.02) < 0.02
    lo_top = np.percentile(Pw[near & (lower_w > 0), 1], 90)
    up_bot = np.percentile(Pw[near & np.isin(lab, [up_comp]) & np.isin(np.arange(n), used), 1], 10)
    y_m = 0.5 * (lo_top + up_bot)
    corner = (Pw[:, 2] > HINGE_Z) & (Pw[:, 2] <= MOUTH_CUT_Z + 0.001)
    s_y = np.clip((y_m - Pw[:, 1]) / 0.03 + 0.5, 0, 1)
    s_z = np.clip((Pw[:, 2] - HINGE_Z) / (MOUTH_CUT_Z - HINGE_Z), 0, 1)
    lower_w[corner] = (s_y * s_y * (3 - 2 * s_y) * s_z)[corner]
    wj = lower_w[inv]
    h = W[:, hs].sum(1)
    W[:, hs] = 0
    W[:, jaw] = h * wj
    W[:, head] += h * (1 - wj)
    d["W"] = W
    print("jaw: lower shell %d vertices, upper %d, mouth line y %.3f" % ((lab[used] == low_comp).sum(), (lab[used] == up_comp).sum(), y_m))
    return d


def straighten(d):
    P, W, names = d["P"], d["W"], d["names"]
    hs = [names.index(n) for n in HEAD_BONES]
    head = names.index("head")
    snout = (P[:, 2] > 0.6) & (P[:, 2] < 0.9) & (W[:, names.index("head")] > 0.9)
    slope = np.polyfit(P[snout, 2], P[snout, 0], 1)[0]
    phi = -np.arctan(slope)
    c, s = np.cos(phi), np.sin(phi)
    R = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    piv = d["jpos"][head]
    h = W[:, hs].sum(1)[:, None]
    d["P"] = h * ((P - piv) @ R.T + piv) + (1 - h) * P
    # the head's bones move with it
    sub = set()
    for k, jn in enumerate(d["joints"]):
        i = jn
        while True:
            if d["j"]["nodes"][i].get("name") == "head":
                sub.add(k)
                break
            if i not in d["par"]:
                break
            i = d["par"][i]
    for k in sub:
        d["jpos"][k] = (d["jpos"][k] - piv) @ R.T + piv
    print("snout straightened by %.1f degrees (slope %.3f), %d bones moved" % (np.degrees(phi), slope, len(sub)))
    return d


def regions(V):
    """Face selection conditions for pymeshlab (x0..z2 are the face's corner coordinates; the
    expression parser has no "not", so the body's condition is spelled out)."""
    head = "((z0 > 0.40) && (z1 > 0.40) && (z2 > 0.40) && (y0 > 0.36) && (y1 > 0.36) && (y2 > 0.36))"
    feet = "((y0 < 0.065) && (y1 < 0.065) && (y2 < 0.065))"
    not_head = "((z0 <= 0.40) || (z1 <= 0.40) || (z2 <= 0.40) || (y0 <= 0.36) || (y1 <= 0.36) || (y2 <= 0.36))"
    not_feet = "((y0 >= 0.065) || (y1 >= 0.065) || (y2 >= 0.065))"
    return {"head": head, "feet": feet, "body": "(%s && %s)" % (not_head, not_feet)}


def decimate(d, target):
    """Geometry only (the service's atlas is cut into hundreds of small islands, which blocks a
    texture-keeping collapse); a new atlas is made and painted afterwards."""
    first, inv = weld(d["P"])
    Pw = d["P"][first]
    Fw = inv[d["I"]]
    ms = pymeshlab.MeshSet()
    ms.add_mesh(pymeshlab.Mesh(vertex_matrix=Pw, face_matrix=Fw.astype(np.int32)))
    cond = regions(Pw)
    counts = {}
    for k in ["head", "feet", "body"]:
        ms.compute_selection_by_condition_per_face(condselect=cond[k])
        counts[k] = ms.current_mesh().selected_face_number()
    want = {"head": int(target * BUDGET["head"]), "feet": int(target * BUDGET["feet"])}
    want["body"] = target - want["head"] - want["feet"]
    for k in ["body", "feet", "head"]:
        ms.compute_selection_by_condition_per_face(condselect=cond[k])
        sel = ms.current_mesh().selected_face_number()
        goal = min(want[k], sel)               # with selected=True the target counts the selection
        ms.meshing_decimation_quadric_edge_collapse(
            targetfacenum=int(goal), qualitythr=0.5, preserveboundary=True, boundaryweight=2.0,
            preservenormal=True, preservetopology=True, optimalplacement=True, planarquadric=True,
            planarweight=0.002, autoclean=True, selected=True)
    ms.set_selection_none()
    m = ms.current_mesh()
    V, F = m.vertex_matrix(), m.face_matrix()
    print("decimated %d -> %d faces (regions before %s, asked %s)" % (len(Fw), len(F), counts, want))
    return V, F, Pw, Fw, first


def make_teeth(d, per_row):
    """Closed little three-sided teeth along both lips of both jaws (they keep the teeth row in the
    silhouette when decimation has worn the model's own teeth away). Returns vertices, faces and the
    bone each tooth hangs on."""
    P, W, names = d["P"], d["W"], d["names"]
    head, jaw = names.index("head"), names.index("jaw_01")
    V, F, B = [], [], []
    for bone, down, mask in ((head, True, (W[:, head] > 0.95) & (P[:, 2] > 0.56)),
                             (jaw, False, (W[:, jaw] > 0.95) & (P[:, 2] > 0.56))):
        Q = P[mask]
        zs = np.linspace(0.585, 0.905, per_row)
        for z in zs:
            sl = Q[np.abs(Q[:, 2] - z) < 0.012]
            if len(sl) < 6:
                continue
            xc = 0.5 * (sl[:, 0].min() + sl[:, 0].max())
            hw = 0.5 * (sl[:, 0].max() - sl[:, 0].min())
            for side in (-1.0, 1.0):
                outer = sl[(sl[:, 0] - xc) * side > 0.45 * hw]
                if len(outer) == 0:
                    continue
                lip = outer[np.argmin(outer[:, 1])] if down else outer[np.argmax(outer[:, 1])]
                ln = TOOTH_LEN * (1.0 - 0.35 * (z - 0.585) / 0.32)
                base_y = lip[1] + (0.004 if down else -0.004)
                bx = lip[0] - side * 0.002
                k = len(V)
                V += [[bx + side * 0.002, base_y, z + TOOTH_W], [bx + side * 0.002, base_y, z - TOOTH_W],
                      [bx - side * 0.006, base_y, z], [bx + side * 0.0015, lip[1] + (-ln if down else ln), z]]
                # outward faces: wound so their normals point away from the tooth's middle
                f = [[k, k + 1, k + 3], [k + 1, k + 2, k + 3], [k + 2, k, k + 3]]
                c = np.mean(np.array(V[k:k + 4]), 0)
                for t in f:
                    pa, pb, pc = (np.array(V[i]) for i in t)
                    if np.dot(np.cross(pb - pa, pc - pa), (pa + pb + pc) / 3 - c) < 0:
                        t[1], t[2] = t[2], t[1]
                F += f
                B.append(bone)
    return np.array(V), np.array(F), np.array(B)


def smooth_normals(V, F):
    N = np.zeros_like(V)
    p = V[F]
    for k in range(3):
        e1 = p[:, (k + 1) % 3] - p[:, k]
        e2 = p[:, (k + 2) % 3] - p[:, k]
        cr = np.cross(e1, e2)
        ang = np.arctan2(np.linalg.norm(cr, axis=1), (e1 * e2).sum(1))
        n = cr / np.maximum(np.linalg.norm(cr, axis=1, keepdims=True), 1e-12)
        np.add.at(N, F[:, k], n * ang[:, None])
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)


def transfer_weights(V, Pw, Fw, Ww):
    tm = trimesh.Trimesh(Pw, Fw, process=False)
    cp, dist, tid = trimesh.proximity.closest_point(tm, V)
    bary = trimesh.triangles.points_to_barycentric(Pw[Fw[tid]], cp)
    bary = np.clip(bary, 0, 1)
    bary /= bary.sum(1, keepdims=True)
    W = (Ww[Fw[tid]] * bary[:, :, None]).sum(1)
    order = np.argsort(-W, axis=1)[:, :4]
    w4 = np.take_along_axis(W, order, 1)
    w4 /= w4.sum(1, keepdims=True)
    return order.astype(np.uint16), w4.astype(np.float32), float(dist.max())


def write(d, pos, N, uv, idx, J4, W4, tex_img, path):
    pos = pos.astype(np.float32)
    j = copy.deepcopy(d["j"])
    for k in ("accessors", "bufferViews", "buffers"):
        j.pop(k, None)
    w = glb_io.Writer()
    pr = j["meshes"][0]["primitives"][0]
    pr["attributes"] = {
        "POSITION": w.add(pos, 5126, "VEC3", 34962, minmax=True),
        "NORMAL": w.add(N.astype(np.float32), 5126, "VEC3", 34962),
        "TEXCOORD_0": w.add(uv.astype(np.float32), 5126, "VEC2", 34962),
        "JOINTS_0": w.add(J4, 5123, "VEC4", 34962),
        "WEIGHTS_0": w.add(W4, 5126, "VEC4", 34962),
    }
    pr["indices"] = w.add(idx.reshape(-1, 1).astype(np.uint32), 5125, "SCALAR", 34963)
    # joints: new places, translation-only rests, inverse binds to match
    jp = d["jpos"]
    jidx = {n: k for k, n in enumerate(d["joints"])}
    for k, ni in enumerate(d["joints"]):
        p = d["par"].get(ni)
        pp = jp[jidx[p]] if p in jidx else (d["nodepos"][p] if p is not None else np.zeros(3))
        j["nodes"][ni]["translation"] = (jp[k] - pp).tolist()
    ibm = np.zeros((len(jp), 4, 4), np.float32)
    for k in range(len(jp)):
        M = np.eye(4)
        M[:3, 3] = -jp[k]
        ibm[k] = M.T
    j["skins"][0]["inverseBindMatrices"] = w.add(ibm.reshape(-1, 16), 5126, "MAT4")
    b = io.BytesIO()
    tex_img.save(b, "PNG", optimize=True)
    j["images"] = [{"mimeType": "image/png", "bufferView": w.add_image(b.getvalue())}]
    j["materials"][0]["doubleSided"] = False
    j["asset"]["generator"] = "creature-route-spike tools/fit_variants.py (prototype)"
    w.save(path, j)
    return len(idx), len(pos)


def main():
    import xatlas
    src, out_dir = sys.argv[1], sys.argv[2]
    specs = [s.split(":") for s in sys.argv[3:]]
    os.makedirs(out_dir, exist_ok=True)
    d = load(src)
    d = reweight_jaw(d)
    d = straighten(d)
    graded, before = grade_texture(d["tex"], d["UV"], d["I"])
    surf = Surface(d["P"], d["I"])
    figures = {}
    for spec in specs:
        name, tris, px = spec[0], int(spec[1]), int(spec[2])
        per_row = int(spec[3]) if len(spec) > 3 else 10
        TV, TF, TB = make_teeth(d, per_row)
        V, F, Pw, Fw, first = decimate(d, tris - len(TF))
        J4w, W4w, dmax = transfer_weights(V, Pw, Fw, d["W"][first])
        # the teeth: each wholly on its jaw's bone
        tj = np.zeros((len(TV), 4), np.uint16)
        tw = np.zeros((len(TV), 4), np.float32)
        tj[:, 0] = np.repeat(TB, 4)
        tw[:, 0] = 1.0
        F = np.concatenate([F, TF + len(V)])
        V = np.concatenate([V, TV])
        J4w = np.concatenate([J4w, tj])
        W4w = np.concatenate([W4w, tw])
        Nw = smooth_normals(V, F)
        bake_px = px * 2
        atlas = xatlas.Atlas()
        atlas.add_mesh(V.astype(np.float32), F.astype(np.uint32), Nw.astype(np.float32))
        co = xatlas.ChartOptions()
        co.max_iterations = 2
        po = xatlas.PackOptions()
        po.resolution = bake_px
        po.padding = 4
        po.bilinear = True
        po.bruteForce = True
        po.rotate_charts = True
        atlas.generate(co, po)
        vmap, idx, uv = atlas[0]
        uv = uv.astype(np.float64)
        img, m, gap = bake(V[vmap], idx.astype(int), uv[idx], surf, d["UV"], d["I"], graded, bake_px)
        img = masked_blur(push_pull(np.where(m[..., None], img, 0), m), m, 0.8)
        small = np.asarray(Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).resize((px, px), Image.LANCZOS)).astype(float)
        m2 = np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((px, px), Image.BOX)) > 127
        small = push_pull(np.where(m2[..., None], small, 0), m2)
        tex = Image.fromarray(np.clip(small, 0, 255).astype(np.uint8))
        tex.save(os.path.join(out_dir, "tex_%s.png" % name))
        path = os.path.join(out_dir, "needlejaw_%s.glb" % name)
        nt, nv = write(d, V[vmap], Nw[vmap], uv, idx.reshape(-1, 3), J4w[vmap], W4w[vmap], tex, path)
        after = lab_stats(small, m2)
        figures[name] = {"triangles": int(nt), "vertices": int(nv), "texture": px, "teeth": len(TB), "atlas_charts": int(atlas.chart_count),
                         "kb": os.path.getsize(path) // 1024, "weight_gap_m": round(dmax, 4), "bake_gap_m": round(gap, 4),
                         "texture_after": {k: round(v, 1) for k, v in after.items()}}
        print(name, figures[name])
    print("texture before %s" % {k: round(v, 1) for k, v in before.items()})
    json.dump({"figures": figures, "texture_before": before}, open(os.path.join(out_dir, "figures.json"), "w"), indent=1)


if __name__ == "__main__":
    main()

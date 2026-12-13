# PROTOTYPE - NOT FOR PRODUCTION
# The texture pass: repaints the Needlejaw's skin as a few bold, flat-ish shapes (a late-1990s
# hand-painted creature skin) instead of the downsampled photo texture, on the model's own UVs.
# Owner, on the fit pass: "i like the animations. problem is the texture is just mush. absolutely
# not readable".
#
# Each texel is painted from where it sits on the model in 3D (its rest place, smooth normal and
# which bones carry it), so both sides of a UV seam get the same colour. Zones, from the owner's two
# pictures (side and three-quarter): a pale cream belly, throat and under-jaw; an olive flank; a dark
# olive back with big dark saddle bands across the back and rings on the tail; a light crest of
# scutes along the spine and tail with dark notches; brown legs going darker to the feet and dark
# claws; a dark line along both lips; a dark red mouth inside; bone-white teeth; an amber eye with a
# black pupil and a light rim. A faint broad mottle only, no fine noise.
#
# Painted at 4 times the output size and filtered down (Lanczos), then grown outward past the island
# edges (push-pull) so mipmaps and seams do not bleed the background in.
#
# Run (from the repository root; numpy, scipy and Pillow):
#   python3 -I prototypes/creature-route-spike/tools/paint_skin.py \
#       prototypes/creature-route-spike/model/needlejaw_c2.glb <out_dir> 512 256 [--glb <new glb path> --glb_px 512]
# Writes <out_dir>/skin_<px>.png for each size (and the new GLB with the chosen size's skin swapped in).
import io
import json
import os
import struct
import sys

import numpy as np
from PIL import Image
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_io  # noqa: E402

# ---- the palette (sRGB 0..255): olive, as the fit pass graded it, but with strong value steps
BELLY = (186, 178, 148)       # cream belly, throat, under-jaw
FLANK = (102, 100, 72)        # olive flank
BACK = (62, 62, 44)           # dark olive back
BAND = (34, 34, 26)           # the saddle bands and tail rings
LEG = (80, 72, 52)            # brown-olive legs
FOOT = (52, 47, 32)           # feet
CLAW = (28, 26, 22)           # claws and soles
CREST = (140, 134, 98)        # the light scutes along the spine and tail
LIPLINE = (22, 17, 13)        # dark line along both lips
MOUTH = (66, 30, 26)         # mouth inside
TOOTH = (238, 230, 196)       # teeth
IRIS = (222, 168, 52)         # amber eye
PUPIL = (8, 6, 5)
EYE_RIM = (226, 216, 172)     # light ring round the eye
SOCKET = (30, 28, 20)         # dark outline outside the rim

# ---- the zones (metres in the model's space: +z forward, +y up, ground at y 0)
BELLY_NY = -0.22              # a face turned further down than this is belly
BACK_NY = 0.36                # a face turned further up than this is back
EDGE = 0.06                   # the soft width of the zone edges (in normal y)
BODY_BANDS = [0.15, -0.04, -0.23]   # saddle bands across the back (z of their middles)
BODY_BAND_W = 0.060           # their width along the body at the spine
NECK_BAND = (0.335, 0.040)    # one band on the back of the neck (z, width)
TAIL_RINGS = [-0.53, -0.68, -0.83]
TAIL_RING_W = 0.048
CREST_W = 0.016               # the crest stripe's half width at the spine
CREST_Z = (-0.97, -0.05)      # the crest runs from the hips' front to the tail tip
SCUTE = 0.045                 # one light scute and its dark notch along the crest
LIP_W = 0.0075                # the lip line's width above or below the lip edge
EYE = (0.488, 0.566)          # the eye's z and y on the head (its x is found on the surface)
EYE_R = (0.017, 0.012, 0.0055)   # rim, iris and pupil radii (m)
SOCKET_R = 0.0215
FOOT_Y = 0.065                # below this a leg is foot
CLAW_Y = 0.016                # below this, claws and soles
LEG_TOP = 0.16                # leg-weighted surface above this is painted as body
MOTTLE = 0.05                 # broad value mottle, share either way
SEED = 3

LEG_BONES = ("clavicle", "frontLwr", "frontLeg", "frontHorselink", "frontToe",
             "rearLeg", "rearLwr", "rearHorselink", "rearFoot", "rearToe")


def push_pull(c, m):
    """Fills the pixels outside mask m from the inside (pyramid average); copied from fit_variants.py."""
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


def load(path):
    j, b = glb_io.read_glb(path)
    pr = j["meshes"][0]["primitives"][0]
    A = pr["attributes"]
    P = glb_io.accessor(j, b, A["POSITION"]).astype(np.float64)
    UV = glb_io.accessor(j, b, A["TEXCOORD_0"]).astype(np.float64)
    Jn = glb_io.accessor(j, b, A["JOINTS_0"]).astype(int)
    Wt = glb_io.accessor(j, b, A["WEIGHTS_0"]).astype(np.float64)
    I = glb_io.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(int)
    names = [j["nodes"][k]["name"] for k in j["skins"][0]["joints"]]
    W = np.zeros((len(P), len(names)))
    for c in range(4):
        np.add.at(W, (np.arange(len(P)), Jn[:, c]), Wt[:, c])
    W /= W.sum(1, keepdims=True)
    # welded normals (the atlas splits vertices at seams)
    key, inv = np.unique(np.round(P, 6), axis=0, return_inverse=True)
    inv = inv.ravel()
    Nw = smooth_normals(key, inv[I])
    N = Nw[inv]
    # teeth: the tiny closed parts (4 corners each) the fit pass added
    nv = len(key)
    Fw = inv[I]
    adj = coo_matrix((np.ones(Fw.size), (Fw.ravel(), np.roll(Fw, 1, 1).ravel())), shape=(nv, nv))
    ncomp, lab = connected_components(adj, directed=False)
    size = np.bincount(lab)
    tooth_w = (size[lab] <= 6).astype(float)[inv]
    g = lambda names_in: W[:, [k for k, n in enumerate(names) if n.startswith(names_in)]].sum(1)
    groups = {
        "jaw": W[:, names.index("jaw_01")] + W[:, names.index("jaw")],
        "head": W[:, names.index("head")] + W[:, names.index("head_01")] + W[:, names.index("head_02")],
        "leg": g(LEG_BONES),
        "tail": g(("tail",)),
        "tooth": tooth_w,
    }
    print("teeth found: %d parts" % int((size <= 6).sum()))
    return j, b, P, UV, I, N, groups


def profile(z, y, mask, bins, fn):
    """fn (min or max) of y over the vertices in mask, per z bin, filled across empty bins."""
    out = np.full(len(bins) - 1, np.nan)
    k = np.digitize(z[mask], bins) - 1
    for i in range(len(out)):
        s = y[mask][k == i]
        if len(s):
            out[i] = fn(s)
    ok = ~np.isnan(out)
    mid = 0.5 * (bins[1:] + bins[:-1])
    return mid, np.interp(mid, mid[ok], out[ok])


def mottle(P, rng, n=6, scale=12.0):
    v = np.zeros(len(P))
    for _ in range(n):
        d = rng.normal(size=3)
        d /= np.linalg.norm(d)
        v += np.sin(P @ d * scale * rng.uniform(0.7, 1.4) + rng.uniform(0, 6.3))
    return v / np.sqrt(n * 0.5)


def ss(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def paint(P, N, G, prof, rng):
    """Colour (n, 3) for texels at places P, normals N, bone group shares G (dict of (n,))."""
    n = len(P)
    x, y, z = P[:, 0], P[:, 1], P[:, 2]
    ny = N[:, 1]
    C = lambda c: np.tile(np.array(c, float), (n, 1))
    mix = lambda a, b, t: a * (1 - t[:, None]) + b * t[:, None]
    wav = 0.045 * np.sin(z * 31.0 + 0.7) + 0.03 * np.sin(z * 67.0 + 2.1)   # a wavy zone edge, not a ruler line
    # body: belly / flank / back by how the face turns
    col = mix(C(FLANK), C(BELLY), ss(BELLY_NY + EDGE + wav, BELLY_NY - EDGE + wav, ny))
    col = mix(col, C(BACK), ss(BACK_NY - EDGE + wav, BACK_NY + EDGE + wav, ny))
    # the saddle bands: widest at the spine, narrowing down the flank, stopping above the belly
    xc = np.interp(z, prof["mid"], prof["xc"])
    side = np.abs(x - xc)
    down = ss(0.75, -0.15, ny)                              # 0 on the spine, 1 low on the flank
    band = np.zeros(n)
    for bz in BODY_BANDS:
        wz = BODY_BAND_W * (1.0 - 0.6 * down) + 0.012 * np.sin(side * 70.0 + bz * 40) + 0.008 * np.sin(y * 90.0 + bz * 13)
        band = np.maximum(band, ss(wz, wz - 0.012, np.abs(z - bz)))
    nz, nw = NECK_BAND
    band = np.maximum(band, ss(nw * (1.0 - 0.7 * down), nw * (1.0 - 0.7 * down) - 0.012, np.abs(z - nz)))
    band *= ss(BELLY_NY + 0.10, BELLY_NY + 0.30, ny) * (G["leg"] < 0.5)
    # tail rings go further round (stop only underneath)
    ring = np.zeros(n)
    for tz in TAIL_RINGS:
        ring = np.maximum(ring, ss(TAIL_RING_W, TAIL_RING_W - 0.012, np.abs(z - tz)))
    ring *= ss(-0.55, -0.35, ny) * (z < -0.44)
    col = mix(col, C(BAND), np.maximum(band, ring))
    # legs: brown-olive above, dark feet, darker claws and soles (only well below the body)
    legt = np.clip(G["leg"] * 1.6 - 0.3, 0, 1) * ss(LEG_TOP, LEG_TOP - 0.05, y)
    lc = mix(C(LEG), C(FOOT), ss(FOOT_Y + 0.02, FOOT_Y - 0.02, y))
    lc = mix(lc, C(CLAW), ss(CLAW_Y + 0.006, CLAW_Y - 0.004, y))
    col = mix(col, lc, legt)
    # the crest: a light stripe of scutes along the spine and tail, each ending in a dark notch
    on_crest = (ss(CREST_W, CREST_W * 0.55, side) * ss(0.45, 0.70, ny)
                * ss(CREST_Z[0], CREST_Z[0] + 0.02, z) * ss(CREST_Z[1], CREST_Z[1] - 0.04, z))
    ph = np.mod(z / SCUTE, 1.0)
    scute = np.where(ph < 0.72, 1.0, 0.0)
    col = mix(col, mix(C(BAND), C(CREST), scute), on_crest)
    # the broad mottle (value only)
    col *= (1.0 + MOTTLE * mottle(P, rng))[:, None]
    # ---- the head
    head = np.clip(G["head"], 0, 1)
    jaw = np.clip(G["jaw"], 0, 1)
    snout = ss(0.50, 0.54, z)
    # upper jaw shell: dark lip line just above its lowest edge, dark red roof underneath
    up_min = np.interp(z, prof["mid"], prof["head_ymin"])
    lip_u = ss(LIP_W, LIP_W * 0.6, y - up_min) * (ny > -0.75)
    roof = ss(-0.45, -0.70, ny) * snout
    hc = mix(col, C(LIPLINE), lip_u * snout)
    hc = mix(hc, C(MOUTH), roof)
    col = mix(col, hc, head * (jaw < 0.5))
    # lower jaw shell: pale underneath, olive sides, dark lip line at its top edge, mouth inside on top
    lo_max = np.interp(z, prof["mid"], prof["jaw_ymax"])
    jc = mix(C(FLANK), C(BELLY), ss(0.05, -0.25, ny))
    lip_l = ss(LIP_W, LIP_W * 0.6, lo_max - y) * (ny < 0.75)
    jc = mix(jc, C(LIPLINE), lip_l * snout)
    jc = mix(jc, C(MOUTH), ss(0.45, 0.70, ny) * snout)
    jc *= (1.0 + 0.5 * MOTTLE * mottle(P, rng))[:, None]
    col = mix(col, jc, jaw)
    # the mouth corner, behind the separate shells: one dark line back to the hinge
    corner = ss(0.43, 0.46, z) * ss(0.54, 0.52, z) * ss(0.012, 0.006, np.abs(y - (0.5 * (up_min + lo_max)))) * ss(-0.2, 0.2, np.abs(N[:, 0]))
    col = mix(col, C(LIPLINE), corner * np.clip(head + jaw, 0, 1))
    # the eye: rim, iris, pupil (a vertical slit, a little taller than wide)
    for sgn in (-1.0, 1.0):
        e = prof["eye"][sgn]
        d = P - e
        r = np.sqrt(d[:, 2] ** 2 + d[:, 1] ** 2 + d[:, 0] ** 2)
        facing = ss(0.1, 0.35, N[:, 0] * sgn)
        col = mix(col, C(SOCKET), ss(SOCKET_R, SOCKET_R * 0.85, r) * facing)
        col = mix(col, C(EYE_RIM), ss(EYE_R[0], EYE_R[0] * 0.8, r) * facing)
        col = mix(col, C(IRIS), ss(EYE_R[1], EYE_R[1] * 0.8, r) * facing)
        rp = np.sqrt((d[:, 2] * 1.7) ** 2 + d[:, 1] ** 2 * 0.8 + d[:, 0] ** 2)
        col = mix(col, C(PUPIL), ss(EYE_R[2] * 1.1, EYE_R[2] * 0.75, rp) * facing)
    # teeth last
    col = mix(col, C(TOOTH), np.clip(G["tooth"], 0, 1))
    return np.clip(col, 0, 255)


def raster(UV, I, size):
    """Per pixel: triangle index and barycentrics (pixels within about a pixel of a triangle count)."""
    tri = np.full((size, size), -1, int)
    bar = np.zeros((size, size, 3))
    best = np.full((size, size), -np.inf)
    for f, t in enumerate(I):
        uv = UV[t] * size
        lo = np.floor(uv.min(0) - 1).astype(int).clip(0, size - 1)
        hi = np.ceil(uv.max(0) + 1).astype(int).clip(0, size - 1)
        xs, ys = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1))
        c = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
        T = np.array([[uv[0, 0] - uv[2, 0], uv[1, 0] - uv[2, 0]], [uv[0, 1] - uv[2, 1], uv[1, 1] - uv[2, 1]]])
        if abs(np.linalg.det(T)) < 1e-9:
            continue
        l12 = np.linalg.solve(T, (c - uv[2]).T).T
        l = np.concatenate([l12, 1 - l12.sum(1, keepdims=True)], 1)
        # how far outside, in pixels (roughly): the most negative barycentric times the triangle's height
        area2 = abs(np.linalg.det(T))
        edge = np.array([np.linalg.norm(uv[(k + 1) % 3] - uv[(k + 2) % 3]) for k in range(3)])
        hgt = area2 / np.maximum(edge, 1e-9)
        score = (l * hgt).min(1)
        ok = score > -1.0
        px, py = xs.ravel()[ok], ys.ravel()[ok]
        sc = score[ok]
        better = sc > best[py, px]
        px, py, sc = px[better], py[better], sc[better]
        lb = np.clip(l[ok][better], 0, None)
        lb /= lb.sum(1, keepdims=True)
        best[py, px] = sc
        tri[py, px] = f
        bar[py, px] = lb
    return tri, bar, best > 0


def swap_texture(src, dst, png_bytes, note):
    """Copies the glb with its one image replaced (every other buffer view and accessor as it was)."""
    j, b = glb_io.read_glb(src)
    img_view = j["images"][0]["bufferView"]
    out = bytearray()
    views = []
    for k, bv in enumerate(j["bufferViews"]):
        data = png_bytes if k == img_view else b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]
        while len(out) % 4:
            out.append(0)
        nb = dict(bv)
        nb["byteOffset"] = len(out)
        nb["byteLength"] = len(data)
        out += data
        views.append(nb)
    while len(out) % 4:
        out.append(0)
    j["bufferViews"] = views
    j["buffers"] = [{"byteLength": len(out)}]
    j["asset"]["generator"] = note
    js = json.dumps(j, separators=(",", ":")).encode()
    while len(js) % 4:
        js += b" "
    with open(dst, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(out)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A))
        f.write(js)
        f.write(struct.pack("<II", len(out), 0x004E4942))
        f.write(bytes(out))


def main():
    src, out_dir = sys.argv[1], sys.argv[2]
    rest = sys.argv[3:]
    glb_out, glb_px = None, None
    if "--glb" in rest:
        k = rest.index("--glb")
        glb_out = rest[k + 1]
        del rest[k:k + 2]
    if "--glb_px" in rest:
        k = rest.index("--glb_px")
        glb_px = int(rest[k + 1])
        del rest[k:k + 2]
    sizes = [int(s) for s in rest]
    os.makedirs(out_dir, exist_ok=True)
    j, b, P, UV, I, N, G = load(src)
    # profiles along the body for the zones
    bins = np.arange(-1.0, 1.02, 0.01)
    body = (G["leg"] < 0.3) & (G["head"] + G["jaw"] < 0.3) & (G["tooth"] < 0.5)
    mid, ymin_b = profile(P[:, 2], P[:, 1], body, bins, np.min)
    _, xmin_b = profile(P[:, 2], P[:, 0], body | (G["head"] + G["jaw"] > 0.5), bins, np.min)
    _, xmax_b = profile(P[:, 2], P[:, 0], body | (G["head"] + G["jaw"] > 0.5), bins, np.max)
    upper = (G["head"] > 0.5) & (G["jaw"] < 0.5) & (G["tooth"] < 0.5)
    lower = (G["jaw"] > 0.5) & (G["tooth"] < 0.5)
    _, head_ymin = profile(P[:, 2], P[:, 1], upper & (P[:, 2] > 0.44), bins, np.min)
    _, jaw_ymax = profile(P[:, 2], P[:, 1], lower, bins, np.max)
    sm = lambda v: np.convolve(np.pad(v, 3, mode="edge"), np.ones(7) / 7.0, mode="valid")   # a smooth lip, not a saw
    prof = {"mid": mid, "xc": 0.5 * (xmin_b + xmax_b), "head_ymin": sm(head_ymin), "jaw_ymax": sm(jaw_ymax), "eye": {}}
    # the eye: on the head's surface at (EYE z, EYE y), each side
    hv = (G["head"] > 0.5) & (G["tooth"] < 0.5) & (np.abs(P[:, 2] - EYE[0]) < 0.03) & (np.abs(P[:, 1] - EYE[1]) < 0.02)
    xc_e = np.interp(EYE[0], mid, prof["xc"])
    for sgn in (-1.0, 1.0):
        s = hv & ((P[:, 0] - xc_e) * sgn > 0)
        k = np.argmax((P[s, 0] - xc_e) * sgn)
        e = P[s][k].copy()
        e[1], e[2] = EYE[1], EYE[0]
        prof["eye"][sgn] = e
        print("eye %+d at %s" % (sgn, np.round(e, 4)))
    big = max(sizes) * 4
    tri, bar, inside = raster(UV, I, big)
    m = tri >= 0
    ti = tri[m]
    bb = bar[m]
    Pp = (P[I[ti]] * bb[:, :, None]).sum(1)
    Np = (N[I[ti]] * bb[:, :, None]).sum(1)
    Np /= np.maximum(np.linalg.norm(Np, axis=1, keepdims=True), 1e-9)
    Gp = {k: (v[I[ti]] * bb).sum(1) for k, v in G.items()}
    # a tooth face takes the tooth colour whole (its corners are all teeth)
    Gp["tooth"] = (G["tooth"][I[ti]].min(1) > 0.5).astype(float)
    rng = np.random.default_rng(SEED)
    col = np.zeros((big, big, 3))
    col[m] = paint(Pp, Np, Gp, prof, rng)
    col = push_pull(col, m)
    img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8))
    img.save(os.path.join(out_dir, "skin_paint_%d.png" % big))
    for px in sizes:
        small = np.asarray(img.resize((px, px), Image.LANCZOS)).astype(float)
        m2 = np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((px, px), Image.BOX)) > 127
        small = push_pull(np.where(m2[..., None], small, 0), m2)
        Image.fromarray(np.clip(small, 0, 255).astype(np.uint8)).save(os.path.join(out_dir, "skin_%d.png" % px))
        print("wrote skin_%d.png" % px)
    if glb_out:
        px = glb_px or sizes[0]
        bio = io.BytesIO()
        Image.open(os.path.join(out_dir, "skin_%d.png" % px)).save(bio, "PNG", optimize=True)
        swap_texture(src, glb_out, bio.getvalue(), "creature-route-spike tools/paint_skin.py (prototype), %d px skin" % px)
        print("wrote", glb_out, os.path.getsize(glb_out) // 1024, "KB")


if __name__ == "__main__":
    main()

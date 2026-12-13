# PROTOTYPE - NOT FOR PRODUCTION
# The moody skin pass on C2. Owner, on the painted skin: "in the distance it looks great, up close it
# looks comic like. what happened to our moody ps1 dark fantasy graphics?"
#
# Keeps paint_skin.py's big value shapes (paler belly, darker back, saddle bands, tail rings, eye,
# teeth), and makes them belong to a dark, grimy world up close:
#   - a darker, desaturated earth palette (bands brown-black, near the art bible's Iron #302820;
#     belly a dull, darkened Mortar; teeth bone; eye a dim amber with a small glint)
#   - every zone edge frayed by 3D noise, bands broken into blotches where they meet the base
#   - the full model's photo texture baked onto C2's UVs and its fine light and dark (scales,
#     wrinkles) laid over the painted zones; for the heavy strength part of its colour too
#   - dirt: in creases (from the mesh's concavity), under the jaw and throat, low on the belly, round
#     the feet, broken up by noise
# Three strengths, A light, B middle, C heavy (closest to the old photo look, bands still there).
#
# Run (from the repository root; numpy, scipy, Pillow, pymeshlab and trimesh for fit_variants' bake):
#   python3 -I prototypes/creature-route-spike/tools/paint_moody.py \
#       prototypes/creature-route-spike/model/needlejaw_c2.glb prototypes/creature-route-spike/model/needlejaw_c.glb \
#       <out_dir> [--glb_dir prototypes/creature-route-spike/model]
# Writes <out_dir>/moody_<a|b|c>_512.png and, with --glb_dir, needlejaw_c2_moody_<a|b|c>.glb there.
import io
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fit_variants as fv  # noqa: E402
import paint_skin as ps  # noqa: E402
from paint_skin import ss  # noqa: E402

PX = 512
BIG = 2048
BAKE = 1024

# ---- the moody palette (sRGB): earth tones a step darker and duller than paint_skin's
BELLY = (138, 128, 102)
FLANK = (86, 82, 63)
BACK = (58, 54, 41)
BAND = (44, 36, 28)           # brown-black, near Iron #302820
LEG = (70, 62, 47)
FOOT = (48, 42, 33)
CLAW = (36, 32, 27)
CREST = (100, 94, 74)
LIPLINE = (30, 24, 20)
GUM = (88, 40, 34)            # mouth inside: only seen when the jaw opens
TOOTH = (176, 166, 138)       # bone, not white
IRIS = (138, 98, 44)          # dim amber
PUPIL = (14, 10, 8)
EYE_RIM = (104, 94, 72)
SOCKET = (34, 28, 22)
GLINT = (196, 186, 156)       # one small glint (the owner asked; the art bible bars painted light)
DIRT = (50, 42, 32)

# ---- the three strengths: photo detail gain, photo colour share, bands laid on again over it, dirt
# share, grime, edge fray (m)
STRENGTH = {
    "a": {"detail": 0.55, "photo": 0.00, "band_keep": 0.00, "dirt": 0.40, "grime": 0.10, "fray": 0.012},
    "b": {"detail": 1.00, "photo": 0.15, "band_keep": 0.35, "dirt": 0.60, "grime": 0.16, "fray": 0.018},
    "c": {"detail": 1.45, "photo": 0.38, "band_keep": 0.70, "dirt": 0.80, "grime": 0.22, "fray": 0.024},
}
DETAIL_SIGMA = 4.0            # px at the source's 1024: finer than this counts as scale and wrinkle
SEED = 11


def fbm(P, rng, scales=(18.0, 45.0, 110.0), n=7):
    """Cheap 3D noise: random-direction sine sums at a few scales, about -1..1."""
    v = np.zeros(len(P))
    amp = 1.0
    tot = 0.0
    for sc in scales:
        v += amp * ps.mottle(P, rng, n=n, scale=sc)
        tot += amp
        amp *= 0.55
    return v / tot / 1.2


def concavity(P, I, N):
    """Per vertex, how far it sits in a crease (positive in a hollow), smoothed, 0..1."""
    key, inv = np.unique(np.round(P, 6), axis=0, return_inverse=True)
    inv = inv.ravel()
    F = inv[I]
    nv = len(key)
    acc = np.zeros((nv, 3))
    cnt = np.zeros(nv)
    for a, b in ((0, 1), (1, 2), (2, 0), (1, 0), (2, 1), (0, 2)):
        np.add.at(acc, F[:, a], key[F[:, b]])
        np.add.at(cnt, F[:, a], 1)
    lap = acc / np.maximum(cnt, 1)[:, None] - key
    Nw = np.zeros((nv, 3))
    np.add.at(Nw, inv, N)
    Nw /= np.maximum(np.linalg.norm(Nw, axis=1, keepdims=True), 1e-9)
    c = (lap * Nw).sum(1)
    for _ in range(2):
        acc = np.zeros(nv)
        np.add.at(acc, F[:, 0], c[F[:, 1]] + c[F[:, 2]])
        np.add.at(acc, F[:, 1], c[F[:, 2]] + c[F[:, 0]])
        np.add.at(acc, F[:, 2], c[F[:, 0]] + c[F[:, 1]])
        cn = np.zeros(nv)
        np.add.at(cn, F.ravel(), 2)
        c = 0.5 * c + 0.5 * acc / np.maximum(cn, 1)
    c = np.clip(c / np.percentile(np.abs(c), 95), -1, 1)
    return np.clip(c, 0, 1)[inv]


def photo_on_c2(full_glb, P, I, UV):
    """The full model's photo texture and its fine detail (light minus a soft blur of it), baked onto
    C2's UVs at BAKE px by closest point on the full model's (jaw-reweighted, straightened) surface."""
    d = fv.straighten(fv.reweight_jaw(fv.load(full_glb)))
    src = np.asarray(d["tex"]).astype(float)
    S = src.shape[0]
    lum = src.mean(2, keepdims=True)
    m_src = fv.island_mask(d["UV"], d["I"], S)
    soft = fv.masked_blur(fv.push_pull(np.where(m_src[..., None], lum, 0), m_src), m_src, DETAIL_SIGMA)
    hp = lum - soft
    surf = fv.Surface(d["P"], d["I"])
    rgb_b, m, gap = fv.bake(P, I, UV[I], surf, d["UV"], d["I"], src, BAKE)
    hp_b, _, _ = fv.bake(P, I, UV[I], surf, d["UV"], d["I"], np.repeat(hp, 3, 2), BAKE)
    rgb_b = ps.push_pull(np.where(m[..., None], rgb_b, 0), m)
    hp_b = ps.push_pull(np.where(m[..., None], hp_b, 0), m)
    print("photo baked onto C2 at %d px (99th percentile surface gap %.4f m), detail spread %.1f" % (BAKE, gap, hp_b[m][:, 0].std()))
    up = lambda a: np.stack([np.asarray(Image.fromarray(a[..., k].astype(np.float32), "F").resize((BIG, BIG), Image.BILINEAR)) for k in range(a.shape[-1])], -1)
    return up(rgb_b), up(hp_b[..., :1])[..., 0]


def paint_moody(P, N, G, prof, st, photo, hp, conc):
    n = len(P)
    x, y, z = P[:, 0], P[:, 1], P[:, 2]
    ny = N[:, 1]
    C = lambda c: np.tile(np.array(c, float), (n, 1))
    mix = lambda a, b, t: a * (1 - t[:, None]) + b * t[:, None]
    rng = np.random.default_rng(SEED)
    nz1 = fbm(P, rng)                                     # edge fray
    nz2 = fbm(P, rng, scales=(9.0, 24.0, 60.0))           # broad blotches
    nz3 = fbm(P, rng, scales=(60.0, 150.0, 320.0))        # fine grime
    fray = st["fray"]
    wav = 0.045 * np.sin(z * 31.0 + 0.7) + 0.03 * np.sin(z * 67.0 + 2.1) + 0.12 * nz1 * (fray / 0.018)
    # belly / flank / back, the edges frayed
    col = mix(C(FLANK), C(BELLY), ss(ps.BELLY_NY + 0.05 + wav, ps.BELLY_NY - 0.05 + wav, ny))
    col = mix(col, C(BACK), ss(ps.BACK_NY - 0.05 + wav, ps.BACK_NY + 0.05 + wav, ny))
    # saddle bands and tail rings: the edges frayed, broken into blotches where they meet the base
    xc = np.interp(z, prof["mid"], prof["xc"])
    side = np.abs(x - xc)
    down = ss(0.75, -0.15, ny)
    dmin = np.full(n, 9.0)
    for bz in ps.BODY_BANDS:
        wz = ps.BODY_BAND_W * (1.0 - 0.6 * down) + 0.012 * np.sin(side * 70.0 + bz * 40) + 0.008 * np.sin(y * 90.0 + bz * 13)
        dmin = np.minimum(dmin, np.abs(z - bz) - wz)
    nzb, nwb = ps.NECK_BAND
    dmin = np.minimum(dmin, np.abs(z - nzb) - nwb * (1.0 - 0.7 * down))
    dmin += fray * nz1 + 0.6 * fray * nz3
    band = ss(0.010, -0.010, dmin) * ss(ps.BELLY_NY + 0.05, ps.BELLY_NY + 0.35, ny + 0.1 * nz2) * (G["leg"] < 0.5)
    dr = np.full(n, 9.0)
    for tz in ps.TAIL_RINGS:
        dr = np.minimum(dr, np.abs(z - tz) - ps.TAIL_RING_W)
    dr += fray * nz1 + 0.6 * fray * nz3
    ring = ss(0.010, -0.010, dr) * ss(-0.6, -0.3, ny + 0.1 * nz2) * (z < -0.44)
    bm = np.maximum(band, ring)
    bm *= 0.8 + 0.2 * np.clip(nz2 + 0.5, 0, 1)            # not one clean tone inside a band
    col = mix(col, C(BAND), bm)
    # legs and feet
    legt = np.clip(G["leg"] * 1.6 - 0.3, 0, 1) * ss(ps.LEG_TOP + 0.02 * nz1, ps.LEG_TOP - 0.05, y)
    lc = mix(C(LEG), C(FOOT), ss(ps.FOOT_Y + 0.02 + 0.01 * nz1, ps.FOOT_Y - 0.02, y))
    lc = mix(lc, C(CLAW), ss(ps.CLAW_Y + 0.006, ps.CLAW_Y - 0.004, y))
    col = mix(col, lc, legt)
    # the crest, duller and broken
    on_crest = (ss(ps.CREST_W, ps.CREST_W * 0.55, side + 0.004 * nz1) * ss(0.45, 0.70, ny)
                * ss(ps.CREST_Z[0], ps.CREST_Z[0] + 0.02, z) * ss(ps.CREST_Z[1], ps.CREST_Z[1] - 0.04, z))
    scute = np.where(np.mod(z / ps.SCUTE + 0.15 * nz1, 1.0) < 0.72, 1.0, 0.0)
    col = mix(col, mix(C(BAND), C(CREST), scute), on_crest * 0.85)
    # the head: lip lines and the mouth inside (gums only show when it opens)
    head = np.clip(G["head"], 0, 1)
    jaw = np.clip(G["jaw"], 0, 1)
    snout = ss(0.50, 0.54, z)
    up_min = np.interp(z, prof["mid"], prof["head_ymin"])
    lip_u = ss(ps.LIP_W, ps.LIP_W * 0.5, y - up_min + 0.002 * nz1) * (ny > -0.75)
    hc = mix(col, C(LIPLINE), 0.85 * lip_u * snout)
    hc = mix(hc, C(GUM), ss(-0.45, -0.70, ny) * snout)
    col = mix(col, hc, head * (jaw < 0.5))
    lo_max = np.interp(z, prof["mid"], prof["jaw_ymax"])
    jc = mix(C(FLANK), C(BELLY), ss(0.05 + 0.1 * nz1, -0.25 + 0.1 * nz1, ny))
    jc = mix(jc, C(LIPLINE), 0.85 * ss(ps.LIP_W, ps.LIP_W * 0.5, lo_max - y + 0.002 * nz1) * (ny < 0.75) * snout)
    # the mouth floor: seen from above through the lips even when shut, so dark, gum red only deep inside
    jc = mix(jc, C(GUM) * 0.25 + C(LIPLINE) * 0.75, ss(0.45, 0.70, ny) * snout)
    col = mix(col, jc, jaw)
    corner = ss(0.43, 0.46, z) * ss(0.54, 0.52, z) * ss(0.012, 0.006, np.abs(y - 0.5 * (up_min + lo_max))) * ss(-0.2, 0.2, np.abs(N[:, 0]))
    col = mix(col, C(LIPLINE), 0.85 * corner * np.clip(head + jaw, 0, 1))
    # ---- the grime layers (before the eye and teeth, which stay clean enough to read)
    skin = 1.0 - np.clip(G["tooth"], 0, 1)
    # the photo's colour, brought down to this palette's value and saturation, for the heavy strength
    if st["photo"] > 0:
        pl = photo.mean(1, keepdims=True)
        pdull = (pl + 0.45 * (photo - pl)) * 0.80
        col = mix(col, pdull, st["photo"] * skin * (1.0 - 0.7 * bm))   # the bands keep their dark at 8 m
    # the bands laid on again over the photo colour, so they still read at 8 m
    col = mix(col, C(BAND), st["band_keep"] * bm * skin)
    # the photo's fine light and dark: scales, wrinkles, folds
    col += (st["detail"] * hp * skin)[:, None]
    # dirt: creases, under the jaw and throat, low on the belly, round the feet; patchy
    dirt = np.clip(1.8 * conc, 0, 1)
    dirt = np.maximum(dirt, ss(-0.2, -0.7, ny) * np.clip(head + jaw + (z > 0.25) * (z < 0.47), 0, 1))
    dirt = np.maximum(dirt, 0.7 * ss(-0.5, -0.9, ny))
    dirt = np.maximum(dirt, ss(0.11, 0.03, y))
    dirt *= np.clip(0.55 + 0.6 * nz2, 0, 1)
    col = mix(col, C(DIRT), st["dirt"] * dirt * skin)
    # fine grime: value only, dark-biased
    col *= (1.0 + st["grime"] * np.minimum(nz3, 0.4) - 0.3 * st["grime"] * np.clip(nz2, 0, 1))[:, None]
    # ---- the eye: socket, dull rim, dim amber iris, slit pupil, one small glint
    for sgn in (-1.0, 1.0):
        e = prof["eye"][sgn]
        dd = P - e
        r = np.sqrt((dd ** 2).sum(1))
        facing = ss(0.1, 0.35, N[:, 0] * sgn)
        col = mix(col, C(SOCKET), ss(ps.SOCKET_R, ps.SOCKET_R * 0.7, r + 0.002 * nz1) * facing)
        col = mix(col, C(EYE_RIM), 0.8 * ss(ps.EYE_R[0], ps.EYE_R[0] * 0.8, r) * facing)
        col = mix(col, C(IRIS), ss(ps.EYE_R[1], ps.EYE_R[1] * 0.8, r) * facing)
        rp = np.sqrt((dd[:, 2] * 1.7) ** 2 + dd[:, 1] ** 2 * 0.8 + dd[:, 0] ** 2)
        col = mix(col, C(PUPIL), ss(ps.EYE_R[2] * 1.1, ps.EYE_R[2] * 0.75, rp) * facing)
        g = e + np.array([0.0, 0.0045, 0.0035])
        col = mix(col, C(GLINT), ss(0.0028, 0.0018, np.sqrt(((P - g) ** 2).sum(1))) * facing)
    # teeth: bone, a little dirtier toward the gum
    tooth = np.clip(G["tooth"], 0, 1)
    tc = C(TOOTH) * (1.0 + 0.06 * nz3)[:, None]
    col = mix(col, tc, tooth)
    return np.clip(col, 0, 255)


def main():
    c2, full, out_dir = sys.argv[1:4]
    glb_dir = None
    if "--glb_dir" in sys.argv:
        glb_dir = sys.argv[sys.argv.index("--glb_dir") + 1]
    os.makedirs(out_dir, exist_ok=True)
    j, b, P, UV, I, N, G = ps.load(c2)
    # profiles and the eye, as paint_skin.py makes them
    bins = np.arange(-1.0, 1.02, 0.01)
    body = (G["leg"] < 0.3) & (G["head"] + G["jaw"] < 0.3) & (G["tooth"] < 0.5)
    hj = body | (G["head"] + G["jaw"] > 0.5)
    mid, _ = ps.profile(P[:, 2], P[:, 1], body, bins, np.min)
    _, xmin_b = ps.profile(P[:, 2], P[:, 0], hj, bins, np.min)
    _, xmax_b = ps.profile(P[:, 2], P[:, 0], hj, bins, np.max)
    upper = (G["head"] > 0.5) & (G["jaw"] < 0.5) & (G["tooth"] < 0.5)
    lower = (G["jaw"] > 0.5) & (G["tooth"] < 0.5)
    _, head_ymin = ps.profile(P[:, 2], P[:, 1], upper & (P[:, 2] > 0.44), bins, np.min)
    _, jaw_ymax = ps.profile(P[:, 2], P[:, 1], lower, bins, np.max)
    sm = lambda v: np.convolve(np.pad(v, 3, mode="edge"), np.ones(7) / 7.0, mode="valid")
    prof = {"mid": mid, "xc": 0.5 * (xmin_b + xmax_b), "head_ymin": sm(head_ymin), "jaw_ymax": sm(jaw_ymax), "eye": {}}
    hv = (G["head"] > 0.5) & (G["tooth"] < 0.5) & (np.abs(P[:, 2] - ps.EYE[0]) < 0.03) & (np.abs(P[:, 1] - ps.EYE[1]) < 0.02)
    xc_e = np.interp(ps.EYE[0], mid, prof["xc"])
    for sgn in (-1.0, 1.0):
        s = hv & ((P[:, 0] - xc_e) * sgn > 0)
        e = P[s][np.argmax((P[s, 0] - xc_e) * sgn)].copy()
        e[1], e[2] = ps.EYE[1], ps.EYE[0]
        prof["eye"][sgn] = e
    conc_v = concavity(P, I, N)
    photo_img, hp_img = photo_on_c2(full, P, I, UV)
    tri, bar, _ = ps.raster(UV, I, BIG)
    m = tri >= 0
    ti, bb = tri[m], bar[m]
    Pp = (P[I[ti]] * bb[:, :, None]).sum(1)
    Np = (N[I[ti]] * bb[:, :, None]).sum(1)
    Np /= np.maximum(np.linalg.norm(Np, axis=1, keepdims=True), 1e-9)
    Gp = {k: (v[I[ti]] * bb).sum(1) for k, v in G.items()}
    Gp["tooth"] = (G["tooth"][I[ti]].min(1) > 0.5).astype(float)
    cp = (conc_v[I[ti]] * bb).sum(1)
    for name, st in STRENGTH.items():
        col = np.zeros((BIG, BIG, 3))
        col[m] = paint_moody(Pp, Np, Gp, prof, st, photo_img[m], hp_img[m], cp)
        col = ps.push_pull(col, m)
        img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8))
        small = np.asarray(img.resize((PX, PX), Image.LANCZOS)).astype(float)
        m2 = np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((PX, PX), Image.BOX)) > 127
        small = ps.push_pull(np.where(m2[..., None], small, 0), m2)
        out = Image.fromarray(np.clip(small, 0, 255).astype(np.uint8))
        path = os.path.join(out_dir, "moody_%s_%d.png" % (name, PX))
        out.save(path)
        sk = small[m2]
        print("%s: mean %s, value spread %.1f" % (name, np.round(sk.mean(0)).astype(int).tolist(), sk.mean(1).std()))
        if glb_dir:
            bio = io.BytesIO()
            out.save(bio, "PNG", optimize=True)
            g = os.path.join(glb_dir, "needlejaw_c2_moody_%s.glb" % name)
            ps.swap_texture(c2, g, bio.getvalue(), "creature-route-spike tools/paint_moody.py (prototype), strength %s, %d px" % (name, PX))
            print("wrote", g, os.path.getsize(g) // 1024, "KB")


if __name__ == "__main__":
    main()

# PROTOTYPE - NOT FOR PRODUCTION
# UI scale spike: reads the crops and JSON the "crisp" test wrote and measures text edges,
# 1-unit line widths, texture error and shimmer, against way d (the kit's own native pixels).
# Usage: python3 -I analyse.py <out dir> <way> [<way> ...]
import json
import sys
import os
import numpy as np
from PIL import Image

OUT = sys.argv[1]
WAYS = sys.argv[2:]
INK_L = 0.2126 * 0.12 + 0.7152 * 0.08 + 0.0722 * 0.05


def lum(a):
    a = a[..., :3].astype(np.float64) / 255.0
    return a @ np.array([0.2126, 0.7152, 0.0722])


def ink_map(L):
    bg = np.percentile(L, 90)
    return np.clip((bg - L) / max(bg - INK_L, 1e-3), 0, 1)


def text_metrics(L, r):
    x, y, w, h = [int(round(v)) for v in r]
    h = int(round(h * 12.0 / 14.0))  # the reading line only (units 12 to 24), not the hand line
    reg = L[y:y + h, x:x + w]
    ink = ink_map(reg)
    on = ink > 0.2
    pf = float(((ink > 0.2) & (ink < 0.8)).sum()) / max(on.sum(), 1)
    rows = np.where(ink.max(axis=1) > 0.5)[0]
    hgt = int(rows[-1] - rows[0] + 1) if len(rows) else 0
    gx = np.abs(np.diff(ink, axis=1))
    top = np.sort(gx.ravel())[-max(1, int(on.sum() * 0.1)):]
    return pf, hgt, float(top.mean()), ink


def line_metrics(L, rects, vertical=True):
    widths, partial = [], 0
    for r in rects:
        x, y, w, h = r
        if vertical:
            yy = int(y + h / 2)
            x0, x1 = int(np.floor(x)) - 1, int(np.ceil(x + w)) + 1
            prof = L[yy, x0:x1]
        else:
            xx = int(x + w / 2)
            y0, y1 = int(np.floor(y)) - 1, int(np.ceil(y + h)) + 1
            prof = L[y0:y1, xx]
        bg = 0.85
        ink = np.clip((bg - prof) / (bg - INK_L), 0, 1)
        widths.append(int((ink > 0.5).sum()))
        partial += int(((ink > 0.15) & (ink < 0.85)).sum())
    return widths, partial


SRC = None


def tex_metrics(L_rgb, r, filt_name):
    global SRC
    if SRC is None:
        SRC = Image.open(os.path.join(OUT, "src_portrait.png")).convert("RGB")
    x, y, w, h = r
    xi, yi, wi, hi = int(round(x)), int(round(y)), int(round(w)), int(round(h))
    ref = np.asarray(SRC.resize((wi, hi), Image.BOX)).astype(np.float64)
    got = L_rgb[yi:yi + hi, xi:xi + wi, :3].astype(np.float64)
    if got.shape != ref.shape:
        return None, None
    rms = float(np.sqrt(((got - ref) ** 2).mean()))
    # The checker patch is units 10..16 by 15..21 of 30 by 36: an even grey when filtered right.
    cx0, cx1 = int(xi + wi * 11 / 30), int(xi + wi * 15 / 30)
    cy0, cy1 = int(yi + hi * 16 / 36), int(yi + hi * 20 / 36)
    patch = lum(L_rgb[cy0:cy1, cx0:cx1])
    return rms, float(patch.std() * 255)


def shimmer(L, chk, idx):
    means = []
    for c in chk:
        x, y, w, h = c[idx]
        inset = w * 0.15
        reg = L[int(y + inset):int(y + h - inset), int(x + inset):int(x + w - inset)]
        means.append(reg.mean() * 255)
    return max(means) - min(means)


def load(way):
    p = os.path.join(OUT, "crisp_%s.json" % way)
    return json.load(open(p)) if os.path.exists(p) else []


ref = {(tuple(r["win"]), r["s"]): r for r in load("d")}
ref_txt = {}


def text_diff(ink_a, ink_b):
    best = 9.0
    h = min(ink_a.shape[0], ink_b.shape[0]) - 4
    w = min(ink_a.shape[1], ink_b.shape[1]) - 4
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            a = ink_a[2:2 + h, 2:2 + w]
            b = ink_b[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
            best = min(best, float(np.abs(a - b).mean()))
    return best
for key, r in ref.items():
    im = np.asarray(Image.open(os.path.join(OUT, r["tag"] + ".png")).convert("RGB"))
    ref_txt[key] = text_metrics(lum(im), r["read_px"])

print("ANALYSE|columns: way|s|text partial-pixel share (d=native)|text height px (d)|"
      "edge steepness (d)|row A widths|row A partial px|row B widths|horiz A widths|horiz B widths|"
      "portrait rms mip/nomip|checker std mip/nomip|shimmer mip/nomip|oversampling")
summary = {}
for way in WAYS:
    for r in load(way):
        key = (tuple(r["win"]), r["s"])
        im = np.asarray(Image.open(os.path.join(OUT, r["tag"] + ".png")).convert("RGB"))
        L = lum(im)
        pf, hgt, edge, ink = text_metrics(L, r["read_px"])
        d = ref_txt.get(key)
        tdiff = text_diff(ink, d[3]) if d else 9.0
        wa, pa = line_metrics(L, r["rowA"])
        wb, pb = line_metrics(L, r["rowB"])
        ha, _ = line_metrics(L, r["hA"], False)
        hb, _ = line_metrics(L, r["hB"], False)
        rm, cm = tex_metrics(im, r["port_mip"], "mip")
        rn, cn = tex_metrics(im, r["port_nomip"], "nomip")
        sm = shimmer(L, r["chk"], 0)
        sn = shimmer(L, r["chk"], 1)
        row = dict(way=way, win=r["win"], s=r["s"], pf=pf, hgt=hgt, edge=edge,
                   d_pf=d[0] if d else None, d_hgt=d[1] if d else None, d_edge=d[2] if d else None,
                   wa=wa, pa=pa, wb=wb, ha=ha, hb=hb, rm=rm, rn=rn, cm=cm, cn=cn, sm=sm, sn=sn,
                   ovs=r["oversampling"], win_ok=r["win_ok"], tdiff=tdiff)
        summary.setdefault(way, []).append(row)
        print("ROW|%s|%dx%d|s=%s|tdiff=%.3f|win_ok=%s|pf=%.3f(d %.3f)|h=%d(d %d)|edge=%.2f(d %.2f)|A=%s p%d|B=%s|hA=%s|hB=%s|"
              "rms=%.1f/%.1f|chk=%.1f/%.1f|shim=%.1f/%.1f|ovs=%.3f" % (
                  way, r["win"][0], r["win"][1], r["s"], tdiff, r["win_ok"], pf, d[0] if d else -1, hgt,
                  d[1] if d else -1, edge, d[2] if d else -1, "".join(map(str, wa)), pa,
                  "".join(map(str, wb)), "".join(map(str, ha)), "".join(map(str, hb)),
                  rm or -1, rn or -1, cm or -1, cn or -1, sm, sn, r["oversampling"]))

# Verdicts per way and scale, over the seven windows.
print()
for way, rows in summary.items():
    for s in sorted(set(r["s"] for r in rows)):
        rs = [r for r in rows if r["s"] == s]
        crisp = all(r["d_pf"] is not None and r["pf"] <= r["d_pf"] + 0.05 and abs(r["hgt"] - r["d_hgt"]) <= 1
                    for r in rs)
        evenA = all(len(set(r["wa"])) == 1 for r in rs)
        evenB = all(len(set(r["wb"])) == 1 for r in rs)
        evenH = all(len(set(r["ha"])) == 1 for r in rs)
        blurA = max(r["pa"] for r in rs)
        print("VERDICT|%s|s=%s|text_crisp=%s|diff vs native %.3f|pf %.3f vs d %.3f|h %s vs d %s|rowA_even=%s (%s)|rowA_partial_max=%d|rowB_even=%s (%s)|horizA_even=%s|"
              "rms mip %.1f nomip %.1f|checker std mip %.1f nomip %.1f|shimmer mip %.1f nomip %.1f" % (
                  way, s, "PASS" if crisp else "FAIL", max(r["tdiff"] for r in rs), np.median([r["pf"] for r in rs]),
                  np.median([r["d_pf"] or 0 for r in rs]), sorted(set(r["hgt"] for r in rs)),
                  sorted(set(r["d_hgt"] for r in rs if r["d_hgt"] is not None)),
                  "PASS" if evenA else "FAIL", "".join(map(str, rs[0]["wa"])), blurA,
                  "PASS" if evenB else "FAIL", "".join(map(str, rs[0]["wb"])), "PASS" if evenH else "FAIL",
                  np.median([r["rm"] or 0 for r in rs]), np.median([r["rn"] or 0 for r in rs]),
                  np.median([r["cm"] or 0 for r in rs]), np.median([r["cn"] or 0 for r in rs]),
                  max(r["sm"] for r in rs), max(r["sn"] for r in rs)))

# Totals over the verdict lines above: text crisp, row B (hairline rule) even.
n_pass = n_fail = 0
for way, rows in summary.items():
    for s in sorted(set(r["s"] for r in rows)):
        rs = [r for r in rows if r["s"] == s]
        ok_text = all(r["d_pf"] is not None and r["pf"] <= r["d_pf"] + 0.05 and abs(r["hgt"] - r["d_hgt"]) <= 1 for r in rs)
        ok_b = all(len(set(r["wb"])) == 1 for r in rs)
        n_pass += ok_text + ok_b
        n_fail += (not ok_text) + (not ok_b)
print("TOTAL|analyse|checks=text crisp and 1-unit hairlines even, per way and scale|pass=%d|fail=%d" % (n_pass, n_fail))

# PROTOTYPE - NOT FOR PRODUCTION
# Small jobs on the service's .glb files, with no 3D package:
#   info <glb>                     triangles, vertices, joints, textures, size, animations
#   rotate <in> <out> <degrees>    turns the mesh about the up axis (before rigging: the rigger wants
#                                  the animal facing +Z); also centres it on x and z, feet at y 0
#   facing <glb>                   guesses which way the long axis and the head point (the head end
#                                  is the end whose cross-section is smallest at the tip)
#   shrink <in> <out> <px>         resizes every embedded texture to px (filtered, Lanczos)
# Usage: python3 -I tools/glb_prep.py <job> ...   (run from a folder that holds no downloads)
import io
import json
import os
import struct
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_io  # noqa: E402


def _views(j, binc):
    out = []
    for bv in j["bufferViews"]:
        s = bv.get("byteOffset", 0)
        out.append(bytearray(binc[s:s + bv["byteLength"]]))
    return out


def _save(path, j, views):
    binc = bytearray()
    for i, v in enumerate(views):
        while len(binc) % 4:
            binc.append(0)
        j["bufferViews"][i]["byteOffset"] = len(binc)
        j["bufferViews"][i]["byteLength"] = len(v)
        binc += v
    while len(binc) % 4:
        binc.append(0)
    j["buffers"] = [{"byteLength": len(binc)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    while len(js) % 4:
        js += b" "
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(binc)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A))
        f.write(js)
        f.write(struct.pack("<II", len(binc), 0x004E4942))
        f.write(bytes(binc))


def _acc_rw(j, views, idx):
    """Returns (array copy, writer) for a float accessor stored tightly in its view."""
    a = j["accessors"][idx]
    bv = j["bufferViews"][a["bufferView"]]
    n = {"VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    stride = bv.get("byteStride", 0) or 4 * n
    off = a.get("byteOffset", 0)
    raw = views[a["bufferView"]]
    arr = np.zeros((a["count"], n), np.float32)
    for k in range(a["count"]):
        arr[k] = np.frombuffer(raw, np.float32, n, off + k * stride)

    def write(new):
        new = new.astype(np.float32)
        for k in range(a["count"]):
            raw[off + k * stride: off + k * stride + 4 * n] = new[k].tobytes()
        if "min" in a:
            a["min"] = new.min(0).tolist()
            a["max"] = new.max(0).tolist()
    return arr, write


def info(path):
    j, binc = glb_io.read_glb(path)
    tris = 0
    verts = 0
    for m in j.get("meshes", []):
        for p in m["primitives"]:
            verts += j["accessors"][p["attributes"]["POSITION"]]["count"]
            if "indices" in p:
                tris += j["accessors"][p["indices"]]["count"] // 3
            else:
                tris += j["accessors"][p["attributes"]["POSITION"]]["count"] // 3
    from PIL import Image
    texs = []
    for i in range(len(j.get("images", []))):
        im = Image.open(io.BytesIO(glb_io.image_bytes(j, binc, i)))
        texs.append("%dx%d %s" % (im.size[0], im.size[1], j["images"][i].get("mimeType", "")))
    joints = len(j["skins"][0]["joints"]) if j.get("skins") else 0
    anims = [(a.get("name"), len(a["channels"])) for a in j.get("animations", [])]
    lo = np.array([np.inf] * 3)
    hi = -lo
    for m in j.get("meshes", []):
        for p in m["primitives"]:
            a = j["accessors"][p["attributes"]["POSITION"]]
            if "min" in a:
                lo = np.minimum(lo, a["min"])
                hi = np.maximum(hi, a["max"])
    mats = [(m.get("name"), list(m.get("pbrMetallicRoughness", {}).keys()) + [k for k in m if k.endswith("Texture")]) for m in j.get("materials", [])]
    print("%s: %d triangles, %d vertices, %d joints, textures %s, %.2f MB" % (
        os.path.basename(path), tris, verts, joints, texs, os.path.getsize(path) / 1e6))
    print("  bounds min %s max %s" % (np.round(lo, 3).tolist(), np.round(hi, 3).tolist()))
    print("  materials %s" % mats)
    print("  nodes %s" % [(n.get("name"), [k for k in n if k in ("rotation", "translation", "scale", "matrix")]) for n in j["nodes"]][:8])
    if anims:
        print("  animations %s" % anims)
    return tris


def facing(path):
    j, binc = glb_io.read_glb(path)
    P = np.concatenate([glb_io.accessor(j, binc, p["attributes"]["POSITION"]) for m in j["meshes"] for p in m["primitives"]])
    xz = P[:, [0, 2]] - P[:, [0, 2]].mean(0)
    w, v = np.linalg.eigh(np.cov(xz.T))
    ax = v[:, np.argmax(w)]
    t = xz @ ax
    lo, hi = np.percentile(t, 1), np.percentile(t, 99)
    # the top of the body near each end: the end whose highest point near the tip is higher and
    # thinner is the jaw for this creature; report both so a person can decide
    def end_stats(sel):
        q = P[sel]
        return q[:, 1].max(), np.ptp(xz[sel] @ np.array([-ax[1], ax[0]]))
    a_end = end_stats(t < lo + 0.12 * (hi - lo))
    b_end = end_stats(t > hi - 0.12 * (hi - lo))
    ang = np.degrees(np.arctan2(ax[0], ax[1]))
    print("long axis (x, z) %s, %.0f degrees from +Z; length %.3f, height %.3f" % (np.round(ax, 3).tolist(), ang, hi - lo, np.ptp(P[:, 1])))
    print("  end toward -axis: top %.3f, width %.3f | end toward +axis: top %.3f, width %.3f" % (a_end + b_end))
    return ax, a_end, b_end


def rotate(src, dst, deg):
    j, binc = glb_io.read_glb(src)
    views = _views(j, binc)
    r = np.radians(float(deg))
    R = np.array([[np.cos(r), 0, np.sin(r)], [0, 1, 0], [-np.sin(r), 0, np.cos(r)]], np.float32)
    allp = []
    writers = []
    for m in j["meshes"]:
        for p in m["primitives"]:
            A = p["attributes"]
            arr, wr = _acc_rw(j, views, A["POSITION"])
            allp.append(arr @ R.T)
            writers.append(wr)
            for key in ("NORMAL", "TANGENT"):
                if key in A:
                    a2, w2 = _acc_rw(j, views, A[key])
                    a2[:, :3] = a2[:, :3] @ R.T
                    w2(a2)
    cat = np.concatenate(allp)
    shift = np.array([-(cat[:, 0].min() + cat[:, 0].max()) / 2, -cat[:, 1].min(), -(cat[:, 2].min() + cat[:, 2].max()) / 2], np.float32)
    for arr, wr in zip(allp, writers):
        wr(arr + shift)
    for n in j["nodes"]:
        for k in ("rotation", "translation", "scale", "matrix"):
            if k in n and "mesh" in n:
                print("warning: node %s has %s, left as it is" % (n.get("name"), k))
    _save(dst, j, views)
    print("rotated %s degrees about up, shifted by %s -> %s" % (deg, np.round(shift, 3).tolist(), dst))


def shrink(src, dst, px):
    from PIL import Image
    j, binc = glb_io.read_glb(src)
    views = _views(j, binc)
    for i, img in enumerate(j.get("images", [])):
        im = Image.open(io.BytesIO(bytes(views[img["bufferView"]])))
        if max(im.size) <= px:
            continue
        mode = "RGBA" if im.mode in ("RGBA", "LA") else "RGB"
        im = im.convert(mode).resize((px, px), Image.LANCZOS)
        b = io.BytesIO()
        if img.get("mimeType") == "image/jpeg" and mode == "RGB":
            im.save(b, "JPEG", quality=92)
        else:
            im.save(b, "PNG", optimize=True)
            img["mimeType"] = "image/png"
        views[img["bufferView"]] = bytearray(b.getvalue())
        print("texture %d -> %d px (%d KB)" % (i, px, len(b.getvalue()) // 1024))
    _save(dst, j, views)


if __name__ == "__main__":
    job = sys.argv[1]
    if job == "info":
        for pth in sys.argv[2:]:
            info(pth)
    elif job == "facing":
        facing(sys.argv[2])
    elif job == "rotate":
        rotate(sys.argv[2], sys.argv[3], sys.argv[4])
    elif job == "shrink":
        shrink(sys.argv[2], sys.argv[3], int(sys.argv[4]))

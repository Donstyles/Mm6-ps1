# PROTOTYPE - NOT FOR PRODUCTION
# Minimal client for the model service (meshy.ai), reached through the session's proxy, which
# puts the real key in place of "Bearer dummy". Every task is logged as one JSON line (settings,
# id, credits, seconds) so the README's credits table can be built from the log.
# Nothing personal is sent: the client calls itself generic-client/1.0.
import base64
import json
import mimetypes
import os
import time
import urllib.error
import urllib.request

API = "https://api.meshy.ai/openapi"
# The owner's hard cap for this spike: 200 credits from a balance of 1,577. No paid task starts if
# the balance could fall below this floor.
FLOOR = 1377
# After the spike the owner put Meshy credits off limits until they say otherwise: every paid task is
# refused unless MESHY_OWNER_SAID_YES=1 is set in the environment by someone the owner has told.
SPEND_SWITCH = "MESHY_OWNER_SAID_YES"
COST = {"text-to-image": 9, "image-to-image": 12, "image-to-3d": 30, "multi-image-to-3d": 30, "rigging": 5,
        "rigging/check": 1, "animations": 30}
HDR = {"Authorization": "Bearer dummy", "User-Agent": "generic-client/1.0", "Content-Type": "application/json"}


def _req(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(API + path, data=data, headers=HDR, method=method)
    try:
        with urllib.request.urlopen(r, timeout=120) as f:
            return json.loads(f.read() or b"{}")
    except urllib.error.HTTPError as e:
        raise RuntimeError("%s %s -> %d %s" % (method, path, e.code, e.read()[:800].decode("utf8", "replace")))


def balance():
    return _req("GET", "/v1/balance")["balance"]


def data_uri(path):
    mt = mimetypes.guess_type(path)[0] or "application/octet-stream"
    if path.endswith(".glb"):
        mt = "model/gltf-binary"
    return "data:%s;base64,%s" % (mt, base64.b64encode(open(path, "rb").read()).decode())


def _short(payload):
    out = {}
    for k, v in payload.items():
        if isinstance(v, str) and v.startswith("data:"):
            out[k] = "<data uri, %d chars>" % len(v)
        elif isinstance(v, list):
            out[k] = [("<data uri>" if isinstance(x, str) and x.startswith("data:") else x) for x in v]
        else:
            out[k] = v
    return out


def run(kind, payload, log_path, label, every=5.0, timeout=1800):
    """Creates a task on /v1/<kind>, waits for it, logs it and returns the task object."""
    if os.environ.get(SPEND_SWITCH) != "1":
        raise RuntimeError("refused: Meshy credits are off limits until the owner says otherwise (set %s=1 only then)" % SPEND_SWITCH)
    b0 = balance()
    cost = COST.get(kind, 30)
    if kind == "animations":
        cost = 3 * max(1, len(payload.get("action_ids", [1])))
    if b0 - cost < FLOOR:
        raise RuntimeError("refused: balance %d less up to %d credits would fall below the cap's floor %d" % (b0, cost, FLOOR))
    t0 = time.time()
    tid = _req("POST", "/v1/" + kind, payload)["result"]
    print("[%s] %s task %s" % (label, kind, tid), flush=True)
    task = {}
    while time.time() - t0 < timeout:
        time.sleep(every)
        task = _req("GET", "/v1/%s/%s" % (kind, tid))
        st = task.get("status")
        if st in ("SUCCEEDED", "FAILED", "CANCELED", "EXPIRED"):
            break
        print("[%s] %s %s%%" % (label, st, task.get("progress")), flush=True)
    secs = time.time() - t0
    b1 = balance()
    line = {"label": label, "kind": kind, "id": tid, "settings": _short(payload), "status": task.get("status"),
            "consumed_credits": task.get("consumed_credits"), "balance_before": b0, "balance_after": b1,
            "seconds": round(secs, 1), "when": time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime(t0)),
            "error": task.get("task_error")}
    with open(log_path, "a") as f:
        f.write(json.dumps(line) + "\n")
    print("[%s] %s in %.0f s, credits %s (balance %s -> %s)" % (label, task.get("status"), secs,
          task.get("consumed_credits"), b0, b1), flush=True)
    if task.get("status") != "SUCCEEDED":
        raise RuntimeError("task %s %s: %s" % (tid, task.get("status"), task.get("task_error")))
    return task


def download(url, dest_dir, name):
    """Saves one download into its own new, empty folder (untrusted data)."""
    os.makedirs(dest_dir, exist_ok=True)
    if os.listdir(dest_dir):
        raise RuntimeError("download folder is not empty: " + dest_dir)
    path = os.path.join(dest_dir, os.path.basename(name))
    r = urllib.request.Request(url, headers={"User-Agent": "generic-client/1.0"})
    with urllib.request.urlopen(r, timeout=300) as f, open(path, "wb") as o:
        o.write(f.read())
    print("saved", path, os.path.getsize(path), "bytes", flush=True)
    return path

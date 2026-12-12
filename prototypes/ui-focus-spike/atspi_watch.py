# PROTOTYPE - NOT FOR PRODUCTION
# AT-SPI listener: prints what a Linux screen reader (Orca) would be told about focus by the Godot window.
# Run with /usr/bin/python3.12 inside the same D-Bus session as godot (see xrun_acc.sh).
import sys, time
import pyatspi
from gi.repository import GLib

T0 = time.time()
DURATION = float(sys.argv[1]) if len(sys.argv) > 1 else 20.0


def desc(acc):
    try:
        states = acc.getState().getStates()
        st = ",".join(sorted(pyatspi.stateToString(s) for s in states
                             if pyatspi.stateToString(s) in ("focused", "focusable", "enabled", "sensitive", "checked", "checkable", "showing", "visible")))
        return "name=%r role=%s states=[%s] desc=%r" % (acc.name, acc.getRoleName(), st, acc.description)
    except Exception as e:  # the object may be gone already
        return "gone(%s)" % e


def on_event(ev):
    if ev.type.startswith("object:state-changed:focused") and ev.detail1 != 1:
        return
    app = ""
    try:
        app = ev.host_application.name
    except Exception:
        pass
    print("ATSPI|t=%.2f|%s|app=%s|%s" % (time.time() - T0, ev.type, app, desc(ev.source)), flush=True)


def dump(acc, depth=0, out=None):
    if depth > 8 or acc is None:
        return
    print("TREE|" + "  " * depth + desc(acc), flush=True)
    for i in range(acc.childCount):
        try:
            dump(acc.getChildAtIndex(i), depth + 1)
        except Exception as e:
            print("TREE|" + "  " * (depth + 1) + "child error %s" % e)


def finish():
    desk = pyatspi.Registry.getDesktop(0)
    for i in range(desk.childCount):
        app = desk.getChildAtIndex(i)
        if app is not None:
            print("APP|%r children=%d" % (app.name, app.childCount), flush=True)
            if "spike" in (app.name or "").lower() or "godot" in (app.name or "").lower():
                dump(app)
    pyatspi.Registry.stop()
    return False


pyatspi.Registry.registerEventListener(on_event, "object:state-changed:focused", "focus:")
GLib.timeout_add(int(DURATION * 1000), finish)
print("ATSPI|listening", flush=True)
pyatspi.Registry.start()

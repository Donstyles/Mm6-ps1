// PROTOTYPE - NOT FOR PRODUCTION
// Sends a real X11 focus change and a real WM_DELETE_WINDOW to the Godot window, for probe P6.
// Usage: xpoke <delay_ms_before_focus> <delay_ms_before_close>
#include <X11/Xlib.h>
#include <X11/Xatom.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static Window found = 0;
static void walk(Display *d, Window w, Atom proto) {
  Window r, p, *kids; unsigned int n;
  Atom *protos; int np;
  if (XGetWMProtocols(d, w, &protos, &np) && np > 0) { if (!found) found = w; XFree(protos); }
  if (XQueryTree(d, w, &r, &p, &kids, &n)) { for (unsigned i = 0; i < n; i++) walk(d, kids[i], proto); if (kids) XFree(kids); }
}
int main(int argc, char **argv) {
  int focus_ms = atoi(argv[1]), close_ms = atoi(argv[2]);
  Display *d = NULL;
  for (int i = 0; i < 100 && !d; i++) { d = XOpenDisplay(NULL); if (!d) usleep(100000); }
  if (!d) { fprintf(stderr, "xpoke: no display\n"); return 1; }
  Atom proto = XInternAtom(d, "WM_PROTOCOLS", False), del = XInternAtom(d, "WM_DELETE_WINDOW", False);
  for (int i = 0; i < 200 && !found; i++) { walk(d, DefaultRootWindow(d), proto); if (!found) usleep(50000); }
  if (!found) { fprintf(stderr, "xpoke: no window\n"); return 1; }
  fprintf(stderr, "xpoke: window 0x%lx\n", found);
  XSetInputFocus(d, found, RevertToParent, CurrentTime); XFlush(d);
  usleep(focus_ms * 1000);
  Window other = XCreateSimpleWindow(d, DefaultRootWindow(d), 0, 0, 10, 10, 0, 0, 0);
  XMapWindow(d, other); XSync(d, False); usleep(100000);
  XSetInputFocus(d, other, RevertToParent, CurrentTime); XFlush(d);
  fprintf(stderr, "xpoke: focus moved away\n");
  usleep(300000);
  XSetInputFocus(d, found, RevertToParent, CurrentTime); XFlush(d);
  fprintf(stderr, "xpoke: focus given back\n");
  usleep(close_ms * 1000);
  XEvent e; memset(&e, 0, sizeof e);
  e.xclient.type = ClientMessage; e.xclient.window = found; e.xclient.message_type = proto;
  e.xclient.format = 32; e.xclient.data.l[0] = del; e.xclient.data.l[1] = CurrentTime;
  XSendEvent(d, found, False, NoEventMask, &e); XFlush(d);
  fprintf(stderr, "xpoke: WM_DELETE_WINDOW sent\n");
  usleep(1500000);
  XCloseDisplay(d); return 0;
}

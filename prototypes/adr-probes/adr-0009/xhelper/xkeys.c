// PROTOTYPE - NOT FOR PRODUCTION
// Real X11 input for probe B: keys, focus away and back, relative mouse motion, a click.
// XTest prototypes declared here (no header in the container); linked against libXtst.so.6.
#include <X11/Xlib.h>
#include <X11/keysym.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
extern int XTestFakeKeyEvent(Display*, unsigned int, Bool, unsigned long);
extern int XTestFakeRelativeMotionEvent(Display*, int, int, unsigned long);
extern int XTestFakeButtonEvent(Display*, unsigned int, Bool, unsigned long);
static Window found = 0;
static void walk(Display *d, Window w) {
  Window r, p, *kids; unsigned int n; Atom *protos; int np;
  if (XGetWMProtocols(d, w, &protos, &np) && np > 0) { if (!found) found = w; XFree(protos); }
  if (XQueryTree(d, w, &r, &p, &kids, &n)) { for (unsigned i = 0; i < n; i++) walk(d, kids[i]); if (kids) XFree(kids); }
}
static void key(Display *d, KeySym s, int down) { XTestFakeKeyEvent(d, XKeysymToKeycode(d, s), down, CurrentTime); XFlush(d); }
static void say(const char *m) { fprintf(stderr, "xkeys: %s\n", m); }
int main(void) {
  Display *d = NULL;
  for (int i = 0; i < 100 && !d; i++) { d = XOpenDisplay(NULL); if (!d) usleep(100000); }
  if (!d) { say("no display"); return 1; }
  for (int i = 0; i < 200 && !found; i++) { walk(d, DefaultRootWindow(d)); if (!found) usleep(50000); }
  if (!found) { say("no window"); return 1; }
  usleep(1500000);
  XSetInputFocus(d, found, RevertToParent, CurrentTime); XSync(d, False); usleep(500000);
  say("W down"); key(d, XK_w, 1); usleep(400000);
  Window other = XCreateSimpleWindow(d, DefaultRootWindow(d), 0, 0, 10, 10, 0, 0, 0);
  XMapWindow(d, other); XSync(d, False); usleep(100000);
  say("focus away (W still down)"); XSetInputFocus(d, other, RevertToParent, CurrentTime); XFlush(d); usleep(500000);
  say("W up while away"); key(d, XK_w, 0); usleep(300000);
  say("D down while away"); key(d, XK_d, 1); usleep(300000);
  say("focus back (D still down)"); XSetInputFocus(d, found, RevertToParent, CurrentTime); XFlush(d); usleep(500000);
  say("D up"); key(d, XK_d, 0); usleep(300000);
  say("physical Y key (keycode of y on the current map) down/up"); 
  XTestFakeKeyEvent(d, 29, 1, CurrentTime); XFlush(d); usleep(100000); XTestFakeKeyEvent(d, 29, 0, CurrentTime); XFlush(d); usleep(300000);
  say("left shift, right shift"); key(d, XK_Shift_L, 1); key(d, XK_Shift_L, 0); usleep(100000); key(d, XK_Shift_R, 1); key(d, XK_Shift_R, 0); usleep(300000);
  say("hold A 1.2 s (auto-repeat)"); key(d, XK_a, 1); usleep(1200000); key(d, XK_a, 0); usleep(300000);
  say("relative motion 10 x (+7,0) fast"); for (int i = 0; i < 10; i++) { XTestFakeRelativeMotionEvent(d, 7, 0, CurrentTime); XFlush(d); usleep(2000); } usleep(500000);
  say("left click"); XTestFakeButtonEvent(d, 1, 1, CurrentTime); XTestFakeButtonEvent(d, 1, 0, CurrentTime); XFlush(d); usleep(500000);
  say("done"); return 0;
}

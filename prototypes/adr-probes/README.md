<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR probes

The small probe scripts behind the measured claims in the architecture decision records
(`docs/architecture/adr-NNNN-*.md`, "Last Verified"). They were written in a scratch folder that a
reboot can clear; this folder keeps them so the evidence can be run again.

Throwaway code. The game never uses it, and it is never migrated into `src/`.

**Question:** can each measured claim in a record be run again?

**Status:** concluded for the records listed below. A probe is rerun only when a record's claim is
doubted or the engine version changes.

## Running a probe

```
cd <repo root>
godot --headless --path prototypes/adr-probes/adr-NNNN --import     # once, for folders whose probes use class_name
timeout 60 godot --headless --path prototypes/adr-probes/adr-NNNN -s <probe>.gd
```

Add `--fixed-fps 60` where the record says so (most do), `--audio-driver Dummy` where sound is
involved (none of these probes use sound), and any `-- args` the folder's README names. Running
creates `.godot/` and `*.uid` files; delete them afterwards (they are not kept in git).
Each folder's README says which probes were run from this copy and whether they printed what the
record cites.

| Record | Folder | Probe scripts |
|---|---|---|
| ADR-0001 how places are made | `adr-0001/` | 6 (p1 to p5, plus `fi/p4.gd`) |
| ADR-0002 rendering path | `adr-0002/probe-0002b/` | 1 (the renderer setting keys and their defaults) |
| ADR-0003 what a save can identify | `adr-0003/` | 2 |
| ADR-0004 frame order, modes and clocks | `adr-0004/` | 10 (P1, P2, P4, P4b, P5 to P10) plus 9 helper classes and a C helper |
| ADR-0005 state and dependency injection | `adr-0005/` | 11 probes, 1 check script (`spine_grep.sh`), fixtures; reviewer's probe in `review/` |
| ADR-0006 event architecture | `adr-0006/` | 10 (P1 to P9, P1b) plus fixtures; reviewer's probes in `review/` (2) |
| ADR-0007 data, configuration and text | `adr-0007/` | 15 probes (`*_probe.gd`, `names_final.gd`) plus fixture classes, a main scene and an export preset |
| ADR-0008 scene management and area loading | `adr-0008/` | 7 probes, a data generator and a library; reviewer's probe in `review/` |
| ADR-0009 input | `adr-0009/` | 6 (A to F) plus 20 interface stubs and a C helper |
| ADR-0010 collision bodies and navigation | `adr-0010/` | 13 probes (P1 to P8, plus P9 deep water, P10 navigation window, P11 far goal walked in legs, P12 wall seams, P13 lunge and push carry-over, and the bridge and skirt run) in one project: `main.gd`, `mover.gd`, `geom.gd`, `inc9.gd`, `winmove.gd`, `leg.gd`, `wallseams.gd`, `lunge.gd`, and their logs |
| ADR-0011 the interface layer | `adr-0011/` | 7 scripts for P1 to P8 (P4 has none; P3 needs Xvfb, P4 and part of P8 need `--editor`) plus fixtures; reviewer's probe in `review/` |
| ADR-0012 sound | `adr-0012/` | 11 test scripts (Q1 to Q13) plus a rig library and a main scene (README by the record's author); reviewer's probe in `review/` |
| ADR-0013 performance budgets and the reference machine | `adr-0013/` | 2 (P1, P2); reviewer's memory probe in `review/` |
| ADR-0014 figures, light, shadow and animation | `adr-0014/` | 5 probes (P1 to P3 render, needs Xvfb; P4 and P5 headless) in `spike/` (overlay on `prototypes/figure-route-spike/`) and `jolt/`; reviewer's probe in `review/` || Lead programmer's review probes ('LP probe' in `architecture.md`) | `lp-review/` | 3 probes behind the two facts (`main6`, `p9`, `p10`), `p11` and 8 more small scripts, 12 fixtures, 2 kept outputs |
| ADR-0015 settings and the options file | `adr-0015/` | 6 scripts (F1 to F11; F4 and F8 partly outside the scripts) plus a user-folder project in `udir/` |
| ADR-0017 the party view | `adr-0017/` | 2 (`main.gd`, `near.gd`) |
| ADR-0018 the play modules' contracts | `adr-0018/` | 2 (`p1.gd`, with five small class files and its kept output; `p2/`, four small scripts on typed arrays and the `untyped_declaration` warning) |

Note: `prototypes/adr-0001-probes/` is an earlier, separate copy of ADR-0001's probes that the
record names; `adr-0001/` here is the scratch-folder set it was made from.

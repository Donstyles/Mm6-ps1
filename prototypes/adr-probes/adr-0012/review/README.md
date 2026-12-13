<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0012 reviewer's probe

`p.gd` and its `project.godot`: the review's quick check of `AudioServer` (method list, Dummy driver, a bus looked
up by a missing name, a tiny `pitch_scale`, volume in dB). Run
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0012/review -s p.gd`. Ran from this copy:
driver `Dummy`, missing bus gives `Master`, `bus_count` back to 1. Not kept: `.godot/`.

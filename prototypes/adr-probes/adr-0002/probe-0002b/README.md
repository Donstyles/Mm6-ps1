<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0002 probe 0002b: the renderer setting keys

Throwaway code. Nothing here is built into the game.

Prints the renderer setting keys ADR-0002's Migration Plan names and their defaults in
Godot 4.7.2, so the acceptance story sets the right ones.

Run from the repository root:

    timeout 60 godot --headless --path prototypes/adr-probes/adr-0002/probe-0002b -s p.gd

What it showed on 2026-12-13 (official 4.7.2 Linux build, headless): both
`rendering/renderer/rendering_method` and `rendering/renderer/rendering_method.mobile` exist,
and the second defaults to `mobile`, so the acceptance story must set both to
`gl_compatibility`.

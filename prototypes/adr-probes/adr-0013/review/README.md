<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0013 reviewer's memory probe
`n.tscn` and `n.gd` print `OS.get_static_memory_usage()`, the build kind and `Performance.MEMORY_STATIC` after allocating 100,000 strings; `m.gd` is the same as a script run.
It shows static memory reads 0 under the release template and about 32 MB under the debug template (Godot 4.7.2, agents' container).
To repeat: export `export_presets.cfg`'s preset with each template (`--export-debug L` and `--export-release L`), run each binary headless. Exports (73 MB each) are not kept.

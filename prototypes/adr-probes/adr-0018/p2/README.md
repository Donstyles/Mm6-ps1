<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# probe-0018b: does a warning catch an untyped array before play? (ADR-0018, finding A6)

Godot 4.7.2.stable.official.ed1daf0bf, Linux, headless, 2026-12-13.
Run: `godot --headless --path . --import`, then `timeout 60 godot --headless --path . -s <t>.gd`.
`all_warnings/` is the same with every `unsafe_*` warning at Error too.

| Test | Result |
|---|---|
| t1 `var a = []` with `untyped_declaration` = Error | Refused at parse: "Variable "a" has no static type. (Warning treated as error.)" |
| t2 `var a: Array = []` passed to `apply(changes: Array[ModifierChange])` through the abstract base | Parses. Run-time SCRIPT ERROR "does not have the same element type". Same with every `unsafe_*` warning at Error (`all_warnings/`) |
| t3 `var a: Array[ModifierChange] = []` | Runs, true |
| t4 a literal `[ModifierChange.new()]` written in the call | Runs, true (the literal takes the parameter's type) |

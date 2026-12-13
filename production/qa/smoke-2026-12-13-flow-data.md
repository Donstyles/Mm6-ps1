# Smoke check: Game flow's shipped data (frame-loop story 010)

Date: 2026-12-13. Result: PASS.

- `bash tests/run.sh`: all suites green, including `tests/unit/flow/flow_shipped_modes_test.gd`.
- `assets/data/flow/` loads through `FlowSchema` with every other module's schema: no report entry.
- Six modes: boot, loading, exploring, pause, defeat, notice, with rule 11's values.

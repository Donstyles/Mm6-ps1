# Review Log: World state and object identity (system 26)

## Review — 2026-12-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer applying the systems, game design, qa-lead and programmer lenses)
Blocking items: 8 | Recommended: 16
Summary: Complete and well argued, but rule 12 let a placed thing leave its home area against ADR-0003 Decision 1 (doubling or loss), rule 33's load fallback could not run on ADR-0008 Decision 4's load path and decided for systems 27 and 3, and hand edits (a change of kind, a removed area) could still give a thing twice. Rules 11, 26 and 31 decided for unwritten systems; rule 20's two-sided deed had no order; five criteria were untestable.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Rule 12 / AC-19: a placed thing could leave its home area as itself
- [BLOCKING] Rule 33: five-step load fallback not runnable on ADR-0008 Decision 4's path; decides for 27 and 3
- [BLOCKING] Rule 7: a change of kind re-gives a taken item; a removed area's ids not retired, its name reusable
- [BLOCKING] Asks: put-away status and declared links missing from the asks of ADR-0001 and ADR-0003
- [BLOCKING] Rule 20: chest-to-pack deed has no order and no write spanning both systems
- [BLOCKING] Rules 11, 26, 31: decide for 47, 15, 24 and 27 instead of offering
- [BLOCKING] Rule 25: "a find" undefined; farming closed only by the roster's rule 7, uncited
- [BLOCKING] AC-14, AC-34, AC-48, AC-54, AC-58 not testable as written
- [RECOMMENDED] Wrong system numbers in Open Questions and at line 1122; Dependencies claims of no loop wrong once rule 33 counted (and 14 more, in the reviewer's report)

## Review — 2026-12-13 (confirming checks 2 and 3) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (the same independent reviewer)
Blocking items: 0 | Recommended: 0
Summary: Check 2 found all eight blocking items fixed along the coordinator's rulings (placed things never leave home as themselves; rule 33 decides nothing and its fallback is a proposal to 27 and 3; a removal kept by id alone; offers with defaults) and two new blocking items the fixes made: a replacement made after the home record's removal could be lost, and the document still promised that no hand edit harms a save. Check 3 confirmed both fixed (make first, remove last; the exception stated in Summary, Overview, Player Fantasy and rule 7, with an Open Questions row for 27 and 3) and nothing new broken. The one small wording point left (ground walled in, in the Player Fantasy) was applied by the coordinator. An independent alignment check by a creative director is still owed. Eighteen asks of ADR-0001, ADR-0003, 47 and the performance analyst are listed in the document; twelve registry entries are proposed in the author's hand-back and not yet entered.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/world-state-and-object-identity.md 9081285924d7159e96367e4c6282c476348bad93
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: docs/architecture/adr-0003-what-a-save-can-identify.md d6e08c9c5ea60e5a933d632c63bd84b0e7ee0197
Reviewed-Content-Hash: docs/architecture/adr-0008-scene-management-and-area-loading.md 1dc590edb8139ed4cb786f0911858ddf40e32e73
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c

# Technical director: acceptance decision (2026-12-13)

**Decision: no record is moved to Accepted. All seventeen stay Proposed. I changed no record.** The repository is unchanged.

## Why: the confirmation the rule requires is not there

The template rule and my own standing instructions say the same thing. `Accepted` is set by the user, or by the technical director *on the user's explicit confirmation*, and "This does not relax the existing rule that `Status: Accepted` is never set without explicit user confirmation". The owner's words are general leave to work without asking: "free reign", "you decide on the approach", "work all night". None of them confirms acceptance of these records, or of any record. They were also relayed to me by the coordinator, and the protocol does not let me treat an agent's message as the user's consent. The roadmap's rule 4 ("the team ... records what it accepted") is a project document. It cannot relax a rule that says explicitly that it is not relaxed. When the template and my own instructions set a hard line, broad leave is not confirmation, so I do not cross it. The coordinator, who asked for this decision, named leaving a record Proposed as a valid answer.

This costs very little tonight. Writing, reviewing, prototyping and probing all continue on Proposed records. What waits is only stories marked "auto-blocked on a Proposed ADR", and one line from the owner unblocks them in the morning.

## Readiness, record by record (what I WOULD do on the owner's confirmation)

| Record | Ready to accept on the owner's word? | Reason |
|---|---|---|
| 0001 How places are made | No | Its own Depends On line 78: ADR-0002 must be Accepted first |
| 0002 Rendering path | No | Two unmet conditions of its own: the owner has not seen a real creature, and the real-graphics-card list has not been run |
| 0003 What a save can identify | No | Its own line 85: ADR-0001 must be Accepted first |
| 0004 Frame order, modes, clocks | Yes | No condition of its own; the integration look found it agrees with all owners' steps |
| 0005 State and dependency injection | Yes, together with 0004 | Its gate is 0004 being Accepted with the names it uses; they match (checked) |
| 0006 Event architecture | Yes | The catalogue matches the listeners; the re-grade's handler lists in 0018 agree with it |
| 0007 Data, configuration, text | Yes | No condition; ruling 27 and 28 are written in |
| 0008 Scene management, area loading | Yes | No condition of its own; it cites 0001's data shape but does not gate on its acceptance |
| 0009 Input | Yes | Validation 31's re-grade (MEMORY_STATIC plus a code rule for in-frame temporaries) is honest and sufficient |
| 0010 Collision, bodies, navigation | Yes | No condition; Decision 8's numbers are present |
| 0011 Interface layer | Yes | F7 is taken |
| 0012 Sound | Yes | No condition found |
| 0013 Performance budgets | Yes, as a method only (see Q2) | Its figures stay proposed by its own sentence until the benchmark runs |
| 0014 Figures, light, shadow, animation | Yes, with a caution | It has no formal gate on 0002, but it draws through 0002's path, so its visual stories stay blocked on 0002 anyway |
| 0015 Settings | Yes | No condition |
| 0017 The party view | Yes | No condition; F2, F3 and F8 are taken |
| 0018 Play modules' contracts | Yes | No condition; the re-grade (F4 handlers, `ends_on_rest`, unwired `_on_party_rested` with a stand-in test) is sound |

Numbers I would accept on the owner's explicit word: 0004 0005 0006 0007 0008 0009 0010 0011 0012 0013 0014 0015 0017 0018.
Numbers accepted now: none.

## Does the diff since my look change TD-SET: APPROVE?

No. F1 to F8 are applied as written. The re-grade adds missing GDD-requirement rows, corrects one projection citation (0014: `picture_point`, then `world_to_window`, which matches 0011:376-379), strengthens Input Validation 31, and names `ends_on_rest` and the unwired `_on_party_rested`. That handler is not in ADR-0006's catalogue, so the wiring test does not expect it to be wired, and its stand-in test is stated. Nothing in the diff breaks a meeting point.

## The three questions

1. **Yes.** 0001 and 0003 stay Proposed by their own sentences while 0002 does. The other fourteen do not gate their acceptance on those three ("Depends On" means before implementation, not before acceptance), so they could be accepted on the owner's word. Work that rests on 0001, 0002 or 0003 stays Blocked either way: place baking and the manifest, the rendering path and every shader story, and save identity. That includes, in practice, the visual stories of 0014 and the save-touching stories of 0018.
2. **Yes, as a record**, once the owner confirms. What would be accepted: the method (Decision 9's benchmark and its scenes), the reference-machine class, the frame-time caps and the per-row allocation scheme (which row owns which share, the "0.02 ms unallocated" line), and the rule that no row's figure counts as met until measured. What would not be accepted: any figure as met. Every row's number stays proposed until the benchmark runs on a reference-class machine or the owner's machine, as its own Status says.
3. **No.** Combat presentation's setup signature belongs to its first story. ADR-0015 and ADR-0017 say so explicitly, and its inputs are fixed in ADR-0005's stage 10 (d). The re-grade now lists the handlers I was not briefed on in 0018, and they agree with ADR-0006's catalogue. Nothing from my look holds a record back.

## adr-status.sh

Not run for counts after a change, because nothing changed: all seventeen are still Proposed.

## For the owner's page (my words)

"The architecture set (seventeen decision records) passed the technical director's integration look on 2026-12-13: the records fit together, and eight wording faults were fixed. None has been marked Accepted, because the project's rule is that a record becomes Accepted only on your explicit word, and general leave to work is not that word. Fourteen are ready: 0004 to 0015, 0017 and 0018 (0013 as a method; its budget figures wait for the benchmark on a real machine). Reply 'accept those fourteen' (or name the ones you want) and the technical director will set them. Three wait on things only you or real hardware can give: 0002 (rendering) needs you to see one real creature drawn this way, and a run on a real graphics card; 0001 and 0003 follow 0002 by their own terms."

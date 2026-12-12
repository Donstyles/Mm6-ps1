## Gate Check: Systems Design → Technical Setup

**Date**: 2026-12-12
**Checked by**: the gate-check skill's checklist, run by the coordinating agent; the director
panel was four separate agents (creative director, technical director, producer, art
director) who did not write the documents they judged.
**Settings**: `modes.rigor: full` (all four directors; every artifact required; all 8 sections
of each system document).
**Text judged**: commit `0c4266d` on `claude/gallant-darwin-x4h757`.

### Required Artifacts: 3/3 present

- [x] The systems index exists with the MVP systems enumerated:
  `design/gdd/systems-index.md`, "Systems Enumeration" (line 239): 13 systems carry the MVP
  tier (counted by search in that table).
- [x] Every MVP system document exists in `design/gdd/` and passes its own design review. All
  13 files are there, each with `Status: Approved`, and the last entry of each review log
  reads APPROVED (listed by a script on this commit):
  1 Input and bindings; 2 Party movement and camera; 6 Game flow; 7 Heroes and party; 8 Hero
  actions; 9 Hits, damage and defence; 10 Conditions; 12 Creature behaviour; 13 Creature
  roster and threat reading; 29 Interface foundation; 30 HUD; 31 Combat presentation and
  feedback; 36 Sound playback and mix.
- [x] A cross-document review report exists: `design/gdd/gdd-cross-review-2026-12-12.md`,
  `Focus: full`, 13 of 13 documents read.

### Quality Checks: 6/6 passing

- [x] All MVP documents pass individual review with the 8 required sections and no MAJOR
  REVISION NEEDED: `gdd-structure-check.sh` reports 8 sections present, none absent and none
  a placeholder, for each of the 13. Each was reviewed twice in full by reviewers who did not
  write it, then given a closing check and a stamp after each later round of rulings.
- [x] The cross-document review's verdict is not FAIL and both of its passes ran: the standing
  verdict is PASS. The first run read every document whole and ended FAIL; the second, third
  and fourth read what had changed since the run before and ended PASS. So the standing PASS
  is the first full reading plus three readings of changes, not four full readings.
- [x] Every cross-document issue the review flagged is resolved: rulings R1 to R96
  (`design/gdd/reviews/cross-document-rulings-2026-12-12.md`). The fourth run's one blocking
  issue and seven warnings are answered by R94 and R95. No issue is carried as accepted.
- [x] System dependencies are mapped and agree in both directions: the index's "Dependency
  Map" (line 404) and "Contracts each design document must state"; the review's area
  "References, dependencies, ownership" ended its fourth run with nothing blocking, and its
  one warning is answered by R95.
- [x] The MVP tier is defined: the index's "Priority Tiers" (line 313).
- [x] No stale reference between documents is flagged: the same area of the fourth run, and
  R93 and R94 for the interface documents; none is open.

### Director Panel Assessment

Each director was asked more than once on 2026-12-12, after each round of fixes. Last answers:

Creative Director:  READY (at the second asking, after ruling R92 put a price on the bow's
                    draw, which was their one concern)
Technical Director: READY
Producer:           CONCERNS (third asking). One thing to do before the stage advances: commit
                    the four review-log stamps made after R96. Done in commit `0c4266d`,
                    checked in the git log; the producer was not asked a fourth time. Two
                    things carried: the estimate for Milestone 1 looks optimistic, and the
                    architecture document and the rendering record's haze change were not yet
                    committed.
Art Director:       CONCERNS (third asking). Nothing to fix now; three things carried: no
                    creature is approved and the first one loses its trait seen head-on; four
                    answers are the owner's; the art bible is not yet one text and one
                    portrait needs a second look.

### Blockers

None.

### Recommendations

- **Nobody has played this game's fight.** Carried from the gate before. The go or no-go is the
  real combat room at Milestone 3.
- **What the stamps do and do not show.** After ruling R96 only four documents were stamped
  again: Party movement and camera, whose text changed, and the three the registry lists as
  readers of `body_radius`. The other ten logs' stamps of shared files (the registry, the
  rulings file, the index and, for some, Party movement and camera or the art bible) are older
  than those files; `review-receipts.sh check` says so on this commit. Their own documents are unchanged
  since their last stamp. R96 was read across all the documents by one reviewer, not three.
- **A disagreement survived four cross-checks.** R96 (the party's body had two shapes) was
  found by an engine test. It stood in unchanged text from the start, and every run after the
  first read only what had changed. More like it may exist. The architecture review at the
  next gate reads every system document against the decision records, which is the next full
  reading these documents get.
- **Three systems the decision records lean on have no document**: 3 World structure and area
  loading, 26 the world's lasting state, 27 Saving. They are not MVP-tier, so this gate does
  not ask for them; each record says what it assumes of them.

### Verdict: CONCERNS

Every required artifact is present with real content and all six quality checks pass. Two
directors returned CONCERNS, so the gate cannot read PASS. Neither named anything to fix
before the stage advances that is still undone.

Chain-of-Verification: 5 questions checked — verdict unchanged

1. Which checks were verified by reading a file or running a tool, and which inferred?
   [TOOL ACTION] On this commit a script listed, for each of the 13 documents, the sections
   `gdd-structure-check.sh` finds (8 each, none absent or placeholder), the `Status` line
   (Approved) and the last heading of its review log (APPROVED); the MVP rows of the index's
   enumeration were counted (13); the cross-review report's head lines were read
   (`Focus: full`, standing verdict PASS). "Agree in both directions" rests on the
   cross-document reviewers' reading, not on a tool.
2. Is any stamp older than the text it vouches for? [TOOL ACTION] `review-receipts.sh check`
   was run on all fourteen logs: no log's own document has changed since its last stamp; ten
   logs carry older stamps of shared files, as written under Recommendations. This did not
   change the verdict because the documents those ten reviews approved are byte-identical.
3. Do the artifacts have real content and not just headings? The 13 documents are between
   about 100 KB and 200 KB each and were read in full by two reviewers apiece; the structure
   check reports no placeholder section.
4. Could a director's CONCERNS in truth be a NOT READY? Each concern was sorted by its
   director into "do before the stage advances" or "carried". The producer's one "before"
   item is done and checked. The art director's three are about art not yet made, not about
   these documents.
5. Which single check is least certain? That no contradiction remains between documents. R96
   shows the cross-checks can miss one. The verdict stays CONCERNS, not FAIL, because every
   contradiction found has been ruled on and the next full reading is planned.

### Accepted Risks

The skill asks for the user's explicit yes before a stage is advanced on CONCERNS, and for
each risk to be accepted by the user. The owner was not asked one by one. Each risk below was
accepted by the coordinating agent under the owner's standing instruction, in their words:
"Stop asking so many questions man. You have free reign. You know what I want." The owner can
strike any of them, or the advance itself; they are also listed on
`production/decisions-for-the-owner.md`.

1. **No creature is approved, and the first one loses its trait seen head-on** (art
   director). Tracked: `production/roadmap.md`, Milestone 1; the rendering record's Status
   waits for the owner's own word on the creature.
2. **Five questions are the owner's to answer** (art director): the shadow's softness, the
   torch pictures, the gorge pictures, the redrawn map, whether a hero can die. Tracked: the
   top of `production/decisions-for-the-owner.md`. The choice in use stands until they answer.
3. **The art bible is a draft with amendments, and Tobin's `ailing` face reads close to his
   resting face** (art director). Tracked: the roadmap's "Open" list; the first is done in
   Milestone 1 before the next gate, the second is checked in the HUD's frame at Milestone 2.
4. **The estimate for Milestone 1, four to six working sessions, looks optimistic** (producer).
   Tracked: the roadmap's "Estimates"; checked again at the middle of Milestone 1.
5. **The architecture document and the rendering record's last change were not committed when
   the producer looked** (producer). Both are Milestone 1 work. The rendering record's change
   was committed afterwards (`418fefc`); the architecture document is with its two reviewers
   and is committed when they have answered. Tracked in the roadmap's Milestone 1 row.
6. **Ten review logs carry stamps of shared files that are older than those files**
   (coordinating agent). The documents they approved are unchanged. Tracked: this report.

### Stage

`project.stage` moves from Systems Design to Technical Setup on this verdict, under the
standing instruction quoted above. Milestone 1's work was begun before this gate was judged,
as the roadmap says.

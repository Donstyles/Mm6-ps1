# Story 020: Hits registers six stats for heroes and creatures, and the starting kit gives the first party its armour and footing

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 24 and formula 10: `might`, `keenness`, `slip`, `armour`, `footing` and `ward_bodily` are added to Heroes and party's catalogue for heroes and for creatures; three hero bases come from attribute edges. Until Items exists, the starting kit puts flat modifiers labelled "Starting kit" on each hero by calling; where the table says 0, no modifier is added; when a stand-in for Items is present, no kit is added.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 24; formula 10; AC-37, AC-38)
**Requirement**: `TR-hits-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0018 Key Interfaces: `register_stats(rows)` once per module's stats file at stage 9, then `close_catalogue()`; Decision 9: build parts bound in order, modifier sources first (Hits' starting kit, label key), then Conditions, then granting systems; `Hits.build_part()` is the kit. ADR-0007: the kit table is data.
**ADR Version**: ADR-0018 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: Accepted, both. The save-touching half of the build (`PartyBuildTask` from a save) is Blocked on ADR-0003 per the manifest; this story builds only the new-game party. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: typed arrays of `ModifierChange` built by the caller (ADR-0018 G3).

**Control Manifest Rules (Feature, Heroes and party)**:
- Required: a `ModifierChange` names a text key label; an empty label is refused. (ADR-0018 G7)
- Required: build parts are bound in order: modifier sources, Conditions, granting systems. (ADR-0018 D9, G9)

---

## Acceptance Criteria

*From Hits AC-37 (rule 24, formula 10, with Heroes and party) and AC-38 (rule 24):*

- [ ] **GIVEN** the first party when "party ready" is announced, **THEN** the final values are: Aldith `might` 2, `keenness` 0, `slip` -4, `armour` 4, `footing` 45; Corm 4, 0, 0, 3, 30; Wenna 0, 4, 4, 2, 20; Tobin -2, 0, 0, 0, 15; and every `ward_bodily` is 0. **WHEN** Corm's natural Brawn is raised to 22, **THEN** his `might` is 6. **WHEN** a test source adds a flat +3 to Corm's `armour`, **THEN** a blow of 10 that does not roll quality costs him 4.
- [ ] **GIVEN** the first party, **WHEN** Heroes and party lists Aldith's `armour`, **THEN** one modifier of +4 labelled "Starting kit" is listed. **THEN** Wenna has no modifier on `footing`. **GIVEN** a system standing in for Items, equipment and inventory is present at start-up, **THEN** no hero has a "Starting kit" modifier.

---

## Implementation Notes

- `src/gameplay/hits/starting_kit_part.gd` (a `PartyBuildPart`), the kit table in `assets/data/hits/hits_starting_kit.json`; the label key `hits.kit.label` in Hits' text table.
- Accounts are emptied in Hits' `party_ready` answer (ADR-0018 Decision 9); test it here.

---

## Out of Scope

- Items, equipment and inventory (22) replacing the kit.

---

## Files

- `src/gameplay/hits/starting_kit_part.gd`, `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_schema.gd`
- `assets/data/hits/hits_starting_kit.json`
- `tests/integration/hits/hits_stats_and_kit_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_stats_and_kit_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-001-hits-data-and-kinds-checked-at-load.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: heroes-and-party (no stories yet): `register_stats`, `bind_build_parts`, the build task and `party_ready`. Cannot be built until they exist.
- Unlocks: none

### Carried in from story 001 (2026-12-13)

- AC-29's first half: `ward_fire` (and every `ward_<kind>`) ends at 0 for heroes and creatures, and `hits_stats.json` ships, through heroes-and-party's `StatDef` and `register_stats`.
- ADR-0018 Decision 7's refusal of a kind whose two `ward_<id>` rows are missing. It needs a cross-table check in `src/core/data/` (owed to data-and-text before this story).

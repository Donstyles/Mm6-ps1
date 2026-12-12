# Smoke Test: Critical Paths

**Purpose**: the checks to run in under 15 minutes before any QA hand-off.
**Run via**: `/smoke-check` (which reads this file).
**Update**: add an entry when a core system is built.

## Core stability (always)

1. The game starts to the title without an error in the log.
2. A new game can be started from the title.
3. The title and every menu answer every input without freezing.

## Core mechanic (update per milestone)

4. [Primary mechanic: fill in when the first core system is built.]

## Data integrity

5. A save completes without error (once saving exists).
6. A load restores the saved state (once saving exists).

## Performance

7. No visible frame-rate drop at the target resolution on the reference machine (60 fps).
8. No memory growth over five minutes of play (once the core loop exists).

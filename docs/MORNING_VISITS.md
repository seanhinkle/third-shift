# Morning visits and changing dialogue

This is the next playable content step after M2 and the shared cast rig. The White Horse and Super-K choices open their own scenes, with the bartender/clerk, an optional conversation, a purchase and a free exit. First-three-day diner and venue dialogue changes the repeated routine. **All new lines and interior staging are fictional drafts for Sean's feedback.** They establish no real staff history, exact historical floorplan or fixed plant-closure event.

## Playing the visits

After collecting shift pay, choose home, White Horse or Super-K. Entering either business is free and does not change focus or health. Talk once, buy something and leave, or go home without buying. The conversation remains visible until another choice; its disabled button says `Already talked`.

| Purchase | Money | Focus | Health | Next screen |
| --- | --- | --- | --- | --- |
| White Horse drink | -$4 | -10 | -4 | Bedroom |
| Super-K bottle, consumed at home | -$6 | -8 | -5 | Bedroom |
| Conversation or leaving without buying | $0 | 0 | 0 | Same venue / bedroom |

These are the existing prototype prices/effects, now applied at purchase instead of at route selection. They are not historical estimates. A player with no money can still visit, talk and leave. Drinking has no added gameplay bonus in this pass. Model-owned shift pay/scoring remain unchanged.

## Content and presentation

- [daily.json](../data/daily.json) contains the screen choices and optional `variants` arrays. Day one uses the base lines; days two and three use authored overrides. Later days hold the final variant, rather than resetting the decline. Variants change descriptions/responses, not prices or stats.
- A self-transition is permitted only for a free, stat-neutral choice with `once_per_visit: true`. Configuration validation also requires a free exit, so the player cannot become trapped behind a conversation.
- [characters.json](../data/characters.json) binds BAR to the existing `joan` rig and STORE to `ray`. Names remain working proposals.
- [locations.json](../data/locations.json) contains background paths, portrait positions/sizes and foreground rectangles. [location_scene.gd](../scripts/location_scene.gd) draws an aspect-preserving background, the shared actor and the same-image foreground over the actor. This keeps the counter/register in front without flattening a person into the scenery.
- White Horse retains black spindle chairs, dull red seats, rust-brown flooring, dense warm twinkle lights and a cluttered dark back-bar. Super-K uses a fictional checkout interior with the selected pink/teal canopy visible through the entrance. [Art provenance](../art/locations/README.md) records the source boards and exact prompts. The original boards and cast sheets remain unchanged.

The actor uses existing talk/listen/smoke timing and reduced motion. Dialogues and game effects are owned by the daily model; the location renderer never spends money or advances a day. The second mouse press of a double-click is ignored so a purchase/exit does not immediately select the bedroom's sleep button.

## Checkpoints

| Phase | ID | Meaning |
| --- | --- | --- |
| HOME | 0 | Evening house |
| COMMUTE | 1 | Route to work |
| DINER | 2 | Before-shift stop |
| SHIFT | 3 | Safe pre-shift checkpoint |
| MORNING | 4 | Shift settled; choose a destination |
| REST | 5 | Bedroom |
| BAR | 6 | White Horse visit |
| STORE | 7 | Super-K visit |

The new phase IDs are appended. **Version 1 checkpoints in IDs 0-5 still load with their original day, cash, condition, feedback and last-shift summary.** Already-paid old bar/store visits remain in REST; they are not charged again or reopened. The next deliberate action writes version 2.

Version 2 adds `used_choices`, an array containing only once-per-visit choices used in the current venue. Reloading after chat keeps that chat disabled. Changing phase clears the array. Validation rejects duplicates, unrelated IDs, purchases marked as used, malformed arrays, missing v2 state and unpaid morning visits before modifying the current game. Earlier builds cannot read the new visit phases; retain a backup if deliberately downgrading.

## Verification

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tests/test_morning_visits.gd
```

The focused suite exercises real shifts, both purchases/free exits, repeat input, stat isolation, JSON/file reload after chat, v1 migration in every old phase, malformed v2 state, valid free-exit configuration, four-day dialogue behavior, correct speakers and modal/double-click handling. Existing daily/assembly/animation suites remain part of CI.

The browser walkthrough branches from a genuine paid morning checkpoint to test both destinations without a runtime time-skip: entry, chat, reload, rejected repeat, free exit, restored purchase, exact debit and the next day. Native visual review uses a separate test fixture with saving disabled:

```sh
mkdir -p build/morning-review
godot --path . --script res://tests/render_morning_visits.gd --fixed-fps 12 --write-movie build/morning-review/morning-visits.avi
```

Review three diner days, both venues, foreground masking, purchases, used-chat feedback and reset confirmation. Human pacing, enjoyment and dialogue feedback remain open; this pass does not implement full relationships, upgrades, promotions, accidents or endings.

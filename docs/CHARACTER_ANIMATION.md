# Character animation

First runtime portrait pass, 2026-12-20, following Sean's positive feedback on the [nine character designs](../art/characters/README.md) and request for consistent, sensible animation. This delivers shared portrait motion for all nine people. Full-body walking, work cycles, coffee-pouring and glass-wiping need separate drawn assets later.

## The visual contract

Every portrait uses the same **64 x 64 logical pixel grid**, with a fixed torso and a head split at y=44. Display at integer multiples: current destination cards use 64px portraits, the diner, smoke break and cast preview use 128px portraits. Nearest sampling and a small alpha cutoff keep edges hard. The atlas image is stable across all frames: hair, clothing and facial identity are never regenerated per frame.

Two lossless RGBA atlases hold the cast: four portraits in a 2 x 2 layout and five in a 3 x 2 layout with one unused cell. Source atlas cells differ in texel dimensions; the shared logical grid controls the displayed pixels. This is a first runtime adaptation of the concepts, not a claim that the large concept sheets are finished sprite sheets. Exact prompts and input-sheet names are in [runtime-atlas-prompts.json](../art/characters/runtime-atlas-prompts.json).

Character IDs are stable (`player`, `patty`, `joan`, `leon`, `danny`, `ruth`, `linda`, `frank`, `ray`). Names and exact ages remain proposals. All nine can be previewed; only characters already relevant to current screens are shown in the game. The factory coworkers and foreman do not acquire invented scenes or backstories through this pass.

## Small, separate responsibilities

| File | Owns |
| --- | --- |
| [characters.json](../data/characters.json) | Atlas regions, face anchors, phase offsets, cigarette habits and screen/destination bindings |
| [character_animations.json](../data/character_animations.json) | Shared clip durations, head offsets, mouth shapes, smoke stages and blink timing |
| [character_motion.gd](../scripts/character_motion.gd) | An instance-local, deterministic presentation clock; loop/action transitions |
| [character_portrait.gd](../scripts/character_portrait.gd) | One view with its own shader material, bounded speech bursts and habitual smoke scheduling |
| [portrait.gdshader](../assets/characters/portrait.gdshader) | Fixed-grid source sampling, local eyelid/mouth pixels and cigarette/smoke effects |
| [character_preview.tscn](../scenes/character_preview.tscn) | A standalone cast workbench, without campaign saves or gameplay simulation |

The actor has no stats, rewards or dialogue ownership. No animation completion awards pay, advances a day or spends focus/health. Existing daily/shift models remain the authority for those effects. Cosmetic actions are not serialized into the campaign save.

## States and timing

| State | Behavior |
| --- | --- |
| `idle` | Slow one-pixel head/breath movement and occasional blink |
| `listen` | Mostly still, with a small nod and blink |
| `talk` | Limited mouth shapes and a small head movement; a timed speech burst returns to listening |
| `tired` | Low head position and a longer blink |
| `smoke` | A 2.6-second one-shot: settle, inhale/ember, hold, exhale; returns to the requested base state |

Repeated requests for the current loop do not restart it. A smoke action finishes before a requested loop resumes; a repeated action trigger cannot restart an inhale. Durations use seconds and preserve leftover frame time at transitions. No shader `TIME` clock runs behind the controller: pause also stops the visual effects. Actor phase offsets prevent the whole cast blinking together.

Patty and Joan keep a cigarette in their usual poses and periodically smoke during normal game display. The player has one during the actual smoke-break presentation. In the workbench, manual clip selection disables automatic smoke interruptions so actors can be compared consistently. Demonstrating the smoke clip on another character in the workbench does not establish a story habit.

**M** toggles reduced motion for the current session in the game and preview. It holds a neutral pose, closes the mouth, removes blinks/moving smoke and leaves a steady cigarette where relevant. It does not change gameplay clocks or stats. Focus loss and the existing shift pause freeze presentation; portraits are hidden behind pause/reset overlays. This session preference does not modify campaign saves.

## Preview and verify

Open the preview scene in Godot and press F6, or run:

```sh
godot --path . --scene res://scenes/character_preview.tscn
```

Use **1 idle, 2 talk, 3 listen, 4 tired, 5 smoke; Space pause; M reduce motion; Esc return to the game**. All nine use the same component and clip definitions. Compare the head pivot, face alignment, outline and skin readability before approving an asset change.

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tests/test_character_animation.gd
```

The focused checks cover frame-rate agreement, safe state requests, single-shot interruption/return, leftover time, independent clocks/materials, face/atlas bounds, cast bindings, speech timeout, reduced motion, actual diner/morning integration, focus/pause behavior and isolation from campaign data. Run the existing four gameplay suites too, as documented in the root README. The GitHub playtest workflow includes the animation checks.

Browser visual review also exposed a misleading save-failure status despite successful reload. The bridge now returns explicit text acknowledgments after reading back the written snapshot. The browser walkthrough checks checkpoint data and matching success feedback at four phases, plus a separate context with denied storage to preserve the genuine failure warning. The saved data format is unchanged.

For native visual review on a machine with a rendering display:

```sh
mkdir -p build/character-review
godot --path . --script res://tests/render_character_review.gd --fixed-fps 12 --write-movie build/character-review/character-preview.avi
```

The deterministic review script captures all five cast states, a forced blink-alignment view, reduced motion, the diner, morning choices, smoke break and paused break. It uses disposable scene instances with campaign saving disabled. Dummy headless rendering is suitable for the behavioral tests, not image review. Generated captures/movies stay under ignored `build/`.

## Adding or replacing art

1. Keep the approved character's face, hair, clothing blocks and skin ramp. Make one stable source portrait with clear space around the head; exclude smoke and movable props.
2. Update that character's atlas region and eye/mouth anchors in the cast data. Keep anchors in the 64px head area and the common torso pivot. Changing a working display name must not change its ID.
3. Use the existing states first. Add a shared clip only when a new visible action needs it; avoid per-character copies of the playback code.
4. Inspect the workbench at 1x and 2x, force a blink, check speech and smoke at the mouth, pause mid-action, and test reduced motion. Check the actor against the actual location background too.
5. Run the focused and gameplay checks, update prompt/source provenance, and review the change through a scoped PR.

Full-body assets should follow the same identity/palette and fixed-pivot discipline, with independently authored role actions. Keep the current portrait renderer small rather than stretching it into a skeletal character system or adding gameplay events to cosmetic clips.

## Morning-visit integration

The [morning-visit extension](MORNING_VISITS.md) now uses the same bartender/clerk rigs in actual venue scenes. Background/actor/foreground composition is data-driven; conversation and purchase state stay in the daily model. This later extension introduces backwards-compatible version 2 checkpoints for current-visit conversations, independently of the earlier browser acknowledgment correction.

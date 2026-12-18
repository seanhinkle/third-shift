# Third Shift: design brief

## Sean's concept

This section records the game Sean described. Detailed numbers, employer, diner story, and specific endings remain open.

### Setting and tone

- Flint, Michigan; a car plant; the player works an assembly line on third shift.
- Timeless with a late-1980s/early-1990s feel. Flint is already in decline, but the plant still functions.
- The worker lives in a modest detached house: cheap and worn, with dated finishes, but structurally intact and serviceable. Ownership or rental status remains open.
- Pixel art, with Papers, Please as a visual reference for restrained presentation and readable work interactions.
- Grounded working-life routine, strange remarks, dark humor, accidents, and possible horror. Supernatural elements are unspecified.

### Daily loop

| Time | Activity |
| --- | --- |
| Evening | Wake up in the house and choose preparations that affect stats |
| Before the overnight shift | Optional stop at a 24/7 diner for breakfast and coffee |
| Overnight | Work the main assembly minigame and optionally take smoke breaks |
| Morning after work | Choose the liquor store, bar, or home |
| Daytime | Sleep and begin the next cycle |

The diner waitress should support many different interactions. Sean will expand those conversations and the after-work choices later.

### Main assembly task

The player bolts an engine part onto another component as work arrives at the station.

Measure accuracy and completed volume separately. **Pure production volume is the most important performance measure.** High volume combined with high accuracy earns an extra reward. Preserve this priority when choosing a formula.

### Stats and choices

Health, focus, and money are part of the current concept. A cigarette and coffee are an example of a preparation that boosts focus at a health cost. Other choices and their exact effects remain to be designed.

During work, smoke breaks boost focus to help accuracy. The character says small remarks, including:

- "OH god I needed this"
- "Sharks are the king of the sea"

Keep these lines and future dialogue in editable data.

### Progression and consequences

- Earn money, gain promotions, and buy upgrades.
- Build branching endings, most involving the player's early death.
- Include accidents in which coworkers can lose fingers and the player is sent home early.
- Repeat the daily loop as choices accumulate.

## Initial prototype assumptions

These are implementation starting points, not additional story canon. Keep them tunable and record changes in the relevant task or pull request.

- Fixed location screens, beginning with a single assembly station.
- Godot 4.x with GDScript; select and pin an exact stable release at implementation.
- A short timed shift and one optional smoke break.
- A component with four bolts; a hold/release wrench interaction with an accuracy window.
- Focus affects the accuracy affordance; a smoke break advances the same shift clock, restores focus, and costs health.
- Main production reward plus an additional quality reward that requires both a production quota and a quality threshold.
- Basic placeholder graphics before final pixel art.

## Open decisions

Shift length; quotas and scoring numbers; long-term stat recovery; treatment of defective parts; upgrade types; promotion structure; accident probabilities; diner and bar stories; exact endings; final base resolution and palette.

Use the current prototype to answer mechanical questions. Sean directs story and tone.

## Visual baseline

Sean approved the Flint-inspired factory studies and the modest-house exterior and kitchen studies. See [ART_DIRECTION.md](docs/ART_DIRECTION.md) for the photo references, atmosphere, palette, composition rules and example images. Final production assets and base resolution remain to be developed.

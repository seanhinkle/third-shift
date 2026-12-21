# Third Shift: design brief

## Sean's concept

This section records the game Sean described. Detailed numbers, employer, diner story, and specific endings remain open.

### Setting and tone

- Flint, Michigan; a car plant; the player works an assembly line on third shift.
- Timeless with a late-1980s/early-1990s feel. Flint is already in decline, but the plant still functions.
- Ongoing industrial decline is a central theme: plants closing, jobs disappearing, layoffs, reduced shifts and a town losing opportunities.
- The worker lives in a modest detached house: cheap and worn, with dated finishes, but structurally intact and serviceable. Ownership or rental status remains open.
- Sean selected **Khirfan's Super-K at 2013 W Bristol Rd**, superseding the earlier Blue Collar choice. He approved the look of the [Super-K board](art/boards/07-super-k.png): pink curved awning, teal trim and the real shop's documented appearance. The board remains a direction study; exact 1990s details and the interior layout require further reference. See the [location references](docs/LOCATION_REFERENCES.md).
- Sean selected **White Horse Tavern, 621 W Court St, Flint**, as the basis for the morning bar and approved the corrected photo-led board's appearance. Sean wants its shabby dive-bar character: chipped black spindle chairs with red vinyl seats, flat rust-brown flooring, crowded black tables, warm twinkle-light strings and the horse-topped roadside sign. Room arrangement, patrons and exact period details remain art/story proposals. See the [White Horse board](art/boards/08-white-horse.png).
- Pixel art, with Papers, Please as a visual reference for restrained presentation and readable work interactions.
- Sean also named **Disco Elysium** and **The Excavation of Hob's Barrow** as thematic influences, and suggested optional clickable details that can animate or affect a scene. The [research and interaction proposals](docs/ENVIRONMENTAL_INTERACTIONS_RESEARCH.md) explore observation, private thoughts, changing familiar places and small remembered consequences. Specific objects and mechanics remain proposals.
- Sean explicitly requested these environmental interactions in the home too. Include domestic objects in the first proposed scene-interaction pass, preserving the modest, worn-but-functional house and the existing preparation/rest choices; see the [home interaction proposals](docs/ENVIRONMENTAL_INTERACTIONS_RESEARCH.md#home-interactions--requested-expansion).
- Grim factory life: widespread drinking at work, hangovers, fatigue, emotional numbness and corner-cutting. Production continues while workers wear down.
- Bitter, strange and often bleak humor. Injuries, routine and pressure to keep the line moving belong to the same everyday world. Supernatural elements remain unspecified.

Sean's tone clarification: drinking on shift is central to his intended portrayal of the crew, and he wants the game to be grim. Character writing should foreground damaged habits, detachment and the cost of getting through another shift. Specific drinking mechanics, individual backstories and new incidents remain to be designed.

### Decline across repeated shifts

Sean wants the sense that everything is going downhill to run through the game. The player's plant operates at the start while closures and job losses reshape the wider area. The daily route, work routine and familiar faces should carry that deterioration as later content develops.

Possible expressions are fictional proposals: closure rumors becoming notices, work moving elsewhere, a coworker removed from the roster, emptier parking lots, and businesses along the route shutting their doors. The diner and smoke-break conversations can pick up the same news from different angles. Specific characters, closures, causes and dates remain open.

Promotions, money and upgrades can still improve the player's immediate circumstances. They take place inside a shrinking world, with the security of the job and the future increasingly uncertain. Choices retain their local consequences; personal output does not determine the fate of the whole city.

The pace of decline and its role in endings remain to be designed. A short demo can reveal an already ongoing downturn through a few changing details. This is narrative direction for upcoming content.

### Daily loop

| Time | Activity |
| --- | --- |
| Evening | Wake up in the house and choose preparations that affect stats |
| Before the overnight shift | Optional stop at a 24/7 diner for breakfast and coffee |
| Overnight | Work the main assembly minigame and optionally take smoke breaks |
| Morning after work | Choose the liquor store, bar, or home |
| Daytime | Sleep and begin the next cycle |

The diner waitress should support many different interactions. Sean will expand those conversations and the after-work choices later.

### Character casting

Sean requested a mixed Black and white cast, with the factory workers more mixed. The diner waitress and bartender are white. The waitress is in her 50s, smokes cigarettes constantly and is warmly talkative in a familiar Midwestern way. The bartender can have a similar manner.

The [first character-design pass](art/characters/README.md) proposes nine people: player, waitress, bartender, four line coworkers, foreman and fictional Super-K clerk. Names, exact ages, the bartender being a woman, individual appearances and the future foreman role remain proposals. All sheets are drafts awaiting Sean's feedback; these sheets do not lock personal backstories. Runtime adaptations and draft service dialogue are described below.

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


## M2 implemented prototype assumptions (not additional story canon)

The first daily loop starts on evening of day one with a small wallet and provisional health/focus values. The home preparation, optional diner, and morning routes use editable choices in `data/daily.json`. The chosen dialogue and prices are invented test content, not historical estimates.

- Home: coffee and toast; coffee and cigarette; or leave without breakfast.
- Commute: stop at a 24/7 diner or drive directly to the plant.
- Diner: the existing waitress rig, breakfast/coffee/leave and three authored daily variants. Deeper relationships and remembered conversation branches remain future work.
- Work: the existing M1 assembly station receives campaign health/focus. Shift results update the campaign once when acknowledged.
- Morning: go straight home, visit White Horse, or visit Super-K. Entry is free. Each venue offers one optional conversation, an existing-price purchase or a free exit to the bedroom. Costs and condition effects apply only when buying. A later comfort/story/relationship benefit remains open.
- Rest: sleep restores limited focus/health; day and wallet carry forward. The campaign does not end at zero health yet.
- Saves: phase-level checkpoints; quitting during the line restarts that shift from its initial stats. No mid-shift save or additional earnings. Exact story beats, historical accuracy, habit/long-term health consequences, promotion and endings remain open.

The daily screens are distinct original pixel-cluster placeholders based on the approved Flint art direction. No final production art or external assets are claimed. See the [daily-loop playtest](docs/DAILY_PLAYTEST.md).

## Morning-visit content extension - draft

[White Horse and Super-K visits](docs/MORNING_VISITS.md) now use the shared bartender/clerk rigs and original room backgrounds. One optional free conversation is remembered for the current visit; a purchase leads home, and leaving without buying remains available. The first three authored days vary diner and venue lines, with tired warmth, drinking around shift work and decline in the surrounding town. These are editable fictional proposals, not new confirmed backstories, historical claims or a fixed closure plot. Costs/effects remain the earlier prototype values. Version 1 saves migrate without changing their values; version 2 adds current-visit conversation state. Assembly, volume priority and scoring are unchanged.

## Curated scene details — implemented prototype

Sean requested a long idea list, a separate interest director and coordinator integration. The [72-item catalogue](docs/INTERACTION_IDEAS.md) and [selection record](docs/INTERACTION_DIRECTION.md) preserve that process. The first eight add home fridge/papers, bedroom curtains, diner stool/bell, one bar light strand/coaster stack and a store bottle label. Their small physical changes, responses and earned later-day cues are playable. They remain fictional authored drafts; other candidate props/story outcomes are not implemented. Scene details do not change the production/stat/economy rules or add fixed backstories.

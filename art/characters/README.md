# Third Shift: first character designs

Nine original character direction sheets, prepared 2026-12-19 for [task #24](https://github.com/seanhinkle/third-shift/issues/24). **All nine are first-pass drafts for Sean's feedback.** Each sheet contains three full-body views, three expression portraits, props and local color swatches.

## Sean's casting direction

- A mix of Black and white characters, with a more mixed factory workforce.
- The diner waitress and bartender are white.
- The waitress is in her 50s, smokes cigarettes constantly and is warmly talkative in a familiar Midwestern way.
- The bartender can have a similar manner. This pass proposes another woman in her 50s, with a different face, silhouette and outfit.

The exact ages below, working names, individual worker details and the bartender being a woman are proposals. The player has no fixed personal name. Foreman is a proposed future role; the clerk is fictional, not a portrait of a real Super-K employee or owner. These sheets do not establish personal histories or new dialogue canon.

## Cast at a glance

| Sheet / working name | Role | Proposed casting | Design cues |
| --- | --- | --- | --- |
| [01 - Player](01-player.png) | Player line worker | White man, 38 | Messy dark curls, moustache, navy jacket, tired eyes, steel lunch pail |
| [02 - Patty](02-patty-waitress.png) | Diner waitress | White woman, 55 | Greying brown perm, cream blouse, maroon apron, coffee pot and habitual cigarette |
| [03 - Joan](03-joan-bartender.png) | White Horse bartender | White woman, 58 | Bleached feathery bob, rounder/heavier build, burgundy plaid, black clothes, cigarette and bar towel |
| [04 - Leon](04-leon-line-worker.png) | Line coworker | Black man, 46 | Broad build, receding close hair, greying beard, faded blue coveralls, deadpan face |
| [05 - Danny](05-danny-line-worker.png) | Line coworker | White man, 28 | Lanky, sandy mullet, faint moustache, loose grey sweatshirt, blue vest, rough-morning squint |
| [06 - Ruth](06-ruth-line-worker.png) | Line coworker | Black woman, 39 | Short natural curls, solid build, clear glasses, shop-green overshirt, wry smile |
| [07 - Linda](07-linda-line-worker.png) | Line coworker | White woman, 47 | Taller/angular, grey-brown ponytail, weathered face, red plaid, navy jacket, wary glance |
| [08 - Frank](08-frank-foreman.png) | Shift foreman | Black man, 54 | Salt-and-pepper hair/moustache, pale blue-grey shirt, dark trousers, clipboard and restrained expression |
| [09 - Ray](09-ray-store-clerk.png) | Fictional Super-K clerk | Black man, 42 | Lean silhouette, narrow moustache, low reading glasses, olive/teal overshirt, receipt pad and keys |

The factory group is three Black and three white characters, including the player and foreman. The full proposed cast is four Black and five white characters. This is a manageable first roster, not a cap on future characters.

## Acting and wear

Use the [Flint art direction](../../docs/ART_DIRECTION.md): a functioning plant in decline, cheap ordinary clothing, grim routine, fatigue, hangovers, detachment and bitter humor. Avoid clean promotional poses. Smile and amusement are brief parts of the same worn people.

Patty keeps a conversation going while pouring coffee; her cigarette appears in her normal poses, and the full ashtray supports the constant habit. Joan's welcome is more direct and dry, with a cigarette hand, bar towel and listening lean. Keep them distinct when reduced to portraits.

Factory acting can use a heavy-eyed pause, a rough-morning squint, a shrug or a hand rubbed across the face. Sean's on-shift drinking direction still applies to future writing and animation. Exact individual habits and scenes remain open. No competence hierarchy or fixed backstory is assigned by these sheets.

## Production handoff

- These are large concept sheets, not finished animation frames or a common native pixel grid. The generated images have small differences in scale, outline and texture.
- Choose the game's base resolution, redraw selected silhouettes and portraits on one consistent grid, and check dark skin and navy clothes against the actual locations.
- Keep each character's main hair shape, face, clothing blocks and prop hand consistent across views. Props in the lower strip are a reference, not a requirement to hold everything at once.
- Suggested next animation studies: tired idle, talk/listen, glance, smoke, and the relevant coffee-pour, glass-wipe or work gesture. Those studies are not implemented here.
- Earlier generic figures in location studies are placeholders; use this cast guide for new character-specific art after feedback.
- Exact prompts, casting constraints, dimensions and file hashes are in [prompts-and-cast.json](prompts-and-cast.json). No real-person likenesses or employee reference photos were used.

The sheets live under `art/`, excluded from Godot import by `art/.gdignore`. No runtime sprites, dialogue, mechanics or historical staffing claims are added by this art pass.

## Runtime motion pass

Sean liked the cast and requested consistent animation. The [first portrait-motion pass](../../docs/CHARACTER_ANIMATION.md) adapts these designs into two compact runtime atlases and one shared 64px rig, with idle, talk/listen, fatigue and smoke. The full cast is available in a standalone preview. Full-body movement and role actions remain future assets; these large sheets stay as concept references.

## Sheets

### Player

![Player line worker: three views, expressions and props](01-player.png)

### Patty - diner waitress

![Patty: smoking diner waitress in her 50s, with coffee pot and warm expressions](02-patty-waitress.png)

### Joan - White Horse bartender

![Joan: older smoking bartender in burgundy plaid with dry welcoming expressions](03-joan-bartender.png)

### Leon - line coworker

![Leon: stocky Black line worker in faded coveralls with deadpan expressions](04-leon-line-worker.png)

### Danny - line coworker

![Danny: lanky white line worker with sandy hair and loose work clothes](05-danny-line-worker.png)

### Ruth - line coworker

![Ruth: Black line worker with short curls, clear glasses and shop-green overshirt](06-ruth-line-worker.png)

### Linda - line coworker

![Linda: white line worker with tied-back greying hair and worn plaid work clothes](07-linda-line-worker.png)

### Frank - shift foreman

![Frank: Black shift foreman with salt-and-pepper hair, clipboard and tired expressions](08-frank-foreman.png)

### Ray - Super-K clerk

![Ray: fictional Black store clerk with low reading glasses and receipt pad](09-ray-store-clerk.png)

# Third Shift

Working title for a grim pixel-art factory-worker life sim set on third shift at a car plant in Flint, Michigan.

Sean directs the game. ChatGPT/Codex coordinates development; Claude, Gemini, and other agents can contribute through the shared GitHub workflow.

## Status

The daily loop connects the original M1 assembly station to a repeatable day: evening at home, optional diner visit, timed shift, morning destination and daytime sleep. White Horse and Super-K now have their own visits with optional conversation, a purchase or a free exit; service dialogue varies over the first three authored days. Day, money, focus and health persist across days and safe saved checkpoints. The approved art studies remain a visual baseline. A first shared portrait-animation pass now appears in the diner, smoke break and morning destination cards; the full cast has a standalone preview. Human gameplay enjoyment and balance testing remain pending for both milestones.

Engine pinned for this implementation: **Godot 4.8 stable** (standard GDScript build; tested on 4.8.stable.official.6b1d9928d).

The first optional room-detail pass adds eight clickable props across the house, diner, bedroom, White Horse and Super-K. Open a fridge, spread papers, steady a stool, ring a bell, change one light strand, build a coaster tower, turn a bottle label and open/close curtains. Some actions earn a later-day reaction. These are authored prototype interactions; see the [selection and implementation record](docs/INTERACTION_DIRECTION.md).

## The game

Wake in the evening, make choices about food, coffee and cigarettes, visit a 24/7 diner, work an overnight assembly shift, choose a morning stop, and sleep during the day.

The assembly minigame measures volume and accuracy. Production volume is the main priority; strong output plus strong accuracy earns an additional bonus. Smoke breaks improve focus and provide brief character dialogue.

Money, upgrades, promotions, relationships, accidents, and branching endings develop across repeated shifts. Most planned endings involve an early death. The tone is grim: widespread drinking on shift, hangovers, exhaustion, corner-cutting, bitter humor and growing unease. The plant keeps producing while people wear down. Plant closures, layoffs and disappearing jobs are central story themes for future content: personal progress happens inside a town with shrinking opportunities.

## Project documents

- [Design brief](DESIGN.md): Sean's concept and clearly marked prototype assumptions.
- [Roadmap](ROADMAP.md): small, playable milestones.
- [Character designs](art/characters/README.md): nine first-pass cast sheets with views, expressions, props and proposed names.
- [Character animation](docs/CHARACTER_ANIMATION.md): shared portrait states, runtime art contract and cast preview.
- [Morning visits](docs/MORNING_VISITS.md): White Horse/Super-K scenes, changing dialogue, purchases, free exits and old-save migration.
- [Location boards and mood board](art/boards/README.md): nine visual boards with dated references and prompt provenance.
- [Art direction](docs/ART_DIRECTION.md): Flint references, the confirmed era, palette, and five approved concept studies.
- [Diner and party-store references](docs/LOCATION_REFERENCES.md): period evidence, photo dates, two draft concepts, and proposed next art tasks.
- [Flint worker-life research](docs/FLINT_WORKER_LIFE_RESEARCH.md): Rivethead, period worker/labor sources, access notes, and clearly labeled ideas for future content.
- [Full 72-idea catalogue](docs/INTERACTION_IDEAS.md) and [interest-director selection](docs/INTERACTION_DIRECTION.md): implemented first eight, later candidates and cuts/merges.
- [Environmental interaction research](docs/ENVIRONMENTAL_INTERACTIONS_RESEARCH.md): Disco Elysium/Hob's Barrow influences and original proposals for small clickable details across the daily locations.
- [Balance notes](docs/BALANCE_NOTES.md): proposed economy, timing and tuning.
- [Assembly playtest plan](docs/PLAYTEST_PLAN.md): M1 repeatable cases and checks.
- [Daily-loop playtest plan](docs/DAILY_PLAYTEST.md): M2 choices, save checkpoints and complete-cycle testing.
- [Shared agent instructions](AGENTS.md): coordination and engineering rules.
- [Agent onboarding](docs/AGENT_ONBOARDING.md): Claude, Gemini, and other tools; includes copy/paste prompts.
- [Project knowledge map](docs/GRAPHIFY.md): optional Graphify navigation for documentation and supported tooling, with explicit Godot coverage limits.

## Shared workspace

| Place | Purpose |
| --- | --- |
| [Team room: issue #1](https://github.com/seanhinkle/third-shift/issues/1) | Introductions, directions, blockers, and handoffs |
| [Implementation: issue #2](https://github.com/seanhinkle/third-shift/issues/2) | Build the first assembly-station prototype |
| [Balance/QA: issue #3](https://github.com/seanhinkle/third-shift/issues/3) | Prepare scoring examples and a playtest checklist |
| [Art direction: issue #4](https://github.com/seanhinkle/third-shift/issues/4) | Flint visual research, brief, and concept studies |
| [Daily loop: issue #7](https://github.com/seanhinkle/third-shift/issues/7) | M2 campaign and persistent stats |
| [Pull requests](https://github.com/seanhinkle/third-shift/pulls) | Review proposed changes and integrate the game |

Start external agents in their own coding tools. GitHub comments are a shared record; they do not automatically wake other agents. This repository does not run an autonomous cross-provider service.

## Running the game

Sean's hosted test copy: **[Play Third Shift privately](https://third-shift-playtest.recentzebra512.chatgpt.site)**. Click **Talk to Codex / F8** for screenshot-linked feedback; resume our ChatGPT conversation to have the coordinator read and reply. See [private playtest instructions](docs/PRIVATE_PLAYTEST.md). The default release excludes this test harness.

1. Install the standard Godot 4.8 stable editor (not the .NET version).
2. Download or clone this repository. Open Godot, choose **Import**, and select `project.godot` in the repository root.
3. Press **F5** to launch the daily routine. Select preparations and a route to work, then clock in when ready.

From a terminal, with the Godot executable available:

```sh
godot --headless --editor --path . --import --quit
godot --path .
```

### Daily routine

Choose a numbered option with the mouse or number keys (1–3). Preparations and meals have visible focus, health and money effects; you can always take a free route. At the plant, click Clock In or press Enter. Choose Continue to Morning when the shift result is shown to collect the earnings and move on. Morning choices lead home or into White Horse/Super-K. Talk, buy something or leave without buying; the visit then leads to the bedroom. Sleep starts the next evening.

The game saves progress at safe daily checkpoints. Reopening at the plant replays the shift from its pre-work state, rather than saving unfinished bolts or giving earnings twice. After acknowledging shift results, it resumes from the paid morning. Venue checkpoints also remember a used conversation, so reloading cannot repeat it. Original version 1 saves still load; new checkpoints use version 3 with bounded prop state and the existing venue phase IDs. Versions 1 and 2 still migrate without changing campaign values. The New Game action requires confirmation. All daily content and tuning live in `data/daily.json` (currently at most three options per location); assembly balance still lives in `data/balance.json`.

For standalone M1 practice without changing daily progress, open `scenes/station.tscn` in the Godot editor and press **F6**, or run `godot --path . --scene res://scenes/station.tscn`.

### Look around the rooms

Hover and click an object, or click **Look around / I** for the same actions in a keyboard list. Use 1–3 or Tab/arrows and Enter in that list. The response panel leaves the room visible; Enter repeats its visible action and Esc leaves it. You can leave the coaster stack before adding another. S toggles quiet prop sounds while a detail panel is open; M retains reduced motion. Details are free and do not alter stats or earnings. The list/modal owns its keys while open; normal preparation/purchase/sleep choices return when it closes. Assembly keeps its own controls.

### Assembly controls

| Action | Keyboard | Mouse |
| --- | --- | --- |
| Clock in / continue / practice restart | Enter | Clock In / Continue to Morning / Play Another Shift |
| Choose a bolt | 1–4 (next empty bolt is automatically selected) | Aim at any empty bolt |
| Tighten | Hold Space; release in the green torque window | Click and hold a bolt; release in the green window |
| Smoke break (once per shift; idle wrench) | B | Take a Smoke Break |
| Pause / resume | P or Esc; Enter resumes | Pause / Resume |

All four bolts must be fastened to ship one part. A too-short hold does not fasten a bolt; other off-target holds ship with lower accuracy. Focus determines the width of the torque window. The break uses shift time and health to restore focus. Quota and the quality threshold are both required for the bonus.

### Verification

Run the following from the project root (after import above):

```sh
godot --headless --path . --script res://tests/test_shift_model.gd
godot --headless --path . --script res://tests/test_station_input.gd
godot --headless --path . --script res://tests/test_daily_model.gd
godot --headless --path . --script res://tests/test_daily_loop.gd
godot --headless --path . --script res://tests/test_character_animation.gd
godot --headless --path . --script res://tests/test_morning_visits.gd
godot --headless --path . --script res://tests/test_playtest_bridge.gd
godot --headless --path . --script res://tests/test_scene_details.gd
godot --headless --path . --quit-after 10
```

Verification on Godot 4.8.stable.official.6b1d9928d: **1,145 checks, zero failures** across 192 shift-model, 26 station-input, 498 daily-model, 46 daily-scene, 62 character-animation, 209 morning-visit 14 private-playtest bridge and 98 scene-detail checks. Editor import/startup and native visual review support the result. The suites include real model-owned shift settlement, original v1 save migration, new venue reloads, free exits, purchase safety and four-day dialogue behavior. Browser tests exercise the full day and both venue routes separately. These checks do not establish human enjoyment or final balance; see the [daily playtest plan](docs/DAILY_PLAYTEST.md).

### Character animation preview

Open `scenes/character_preview.tscn` and press F6, or run `godot --path . --scene res://scenes/character_preview.tscn`. The whole cast shares idle, talk, listen, tired and smoke states. Use 1-5 to compare them, Space to pause, M to reduce motion and Esc to return to the game. The preview does not load or write a campaign save; returning to the game resumes its normal checkpoint flow. M also toggles reduced motion during normal play. See the [animation guide](docs/CHARACTER_ANIMATION.md).

The animation checks are included in the verification total above. Native OpenGL review captures cover the cast states, facial alignment, diner, morning destinations, smoke break and pause. These are engineering/visual checks; human enjoyment and art feedback remain open.

### Browser playtest


The **Godot playtest** [Actions workflow](https://github.com/seanhinkle/third-shift/actions/workflows/playtest.yml) tests the game and exports a single-threaded Web build. On a successful run, download the `third-shift-web-playtest` artifact. Extract the contained `third-shift-web-playtest.zip`, then open its `web` folder. With Python 3 installed, run `python3 serve_web.py` there (`py serve_web.py` on Windows). On macOS, `PLAY.command` is also provided. Keep the terminal open while playing; Ctrl+C stops the local server. The inner ZIP preserves the launcher's executable permission.

The browser opens automatically. Do not double-click `index.html`: the exported WebAssembly must be served from localhost or HTTPS. The build needs WebGL 2; Chromium or Firefox is recommended. It does not need a Godot installation or special cross-origin headers.

Browser checkpoints use local storage so a quick reload preserves the latest choice. Keep the same localhost port (or hosted origin) to resume; clearing site data removes browser progress. If storage is unavailable, the game reports the save failure. Desktop builds retain their atomic file checkpoints.

To create the same build locally, install the **4.8 stable export templates** through Godot's **Editor → Manage Export Templates**, then run:

```sh
python3 tools/export_web.py
python3 tools/serve_web.py --directory build/web
```

The workflow also runs `tests/web_walkthrough.py` in Chromium and saves screenshots as `third-shift-browser-review`. This exercises home preparation, the diner, assembly, break, pause, two window sizes, morning, sleep, checkpoint reload and the next shift with a free route. Screenshots and runtime error checks support review; they do not establish that the game is enjoyable or fully balanced. The walkthrough uses Playwright and Pillow, installed separately from the game.

### Prototype limitations

The repository contains Godot source and a reproducible browser-export workflow; generated builds stay in workflow artifacts. No controller support, finished full-body sprites/audio, explorable maps, deep diner relationships, promotion system or endings yet. The venue visits offer draft dialogue and an optional purchase; drinking still gives no mechanical advantage over going home. Full relationships and later relief systems remain open. Daily health does not yet trigger illness or death. Numbers are playtest proposals rather than a historical wage model. Edit `data/balance.json` for iterative tuning (the station currently has four bolt targets).

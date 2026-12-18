# Third Shift

Working title for a pixel-art factory-worker life sim set on third shift at a car plant in Flint, Michigan.

Sean directs the game. ChatGPT/Codex coordinates development; Claude, Gemini, and other agents can contribute through the shared GitHub workflow.

## Status

M2 connects the original M1 assembly station to a repeatable day: evening at home, optional diner visit, timed shift, morning destination and daytime sleep. Day, money, focus and health persist across days and safe saved checkpoints. The approved art studies remain a visual baseline, not finished game assets. Human gameplay and visual testing remain pending for both milestones.

Engine pinned for this implementation: **Godot 4.8 stable** (standard GDScript build; tested on 4.8.stable.official.6b1d9928d).

## The game

Wake in the evening, make choices about food, coffee and cigarettes, visit a 24/7 diner, work an overnight assembly shift, choose a morning stop, and sleep during the day.

The assembly minigame measures volume and accuracy. Production volume is the main priority; strong output plus strong accuracy earns an additional bonus. Smoke breaks improve focus and provide brief character dialogue.

Money, upgrades, promotions, relationships, accidents, and branching endings develop across repeated shifts. Most planned endings involve an early death. The tone combines working-life routine, dark humor, and growing unease.

## Project documents

- [Design brief](DESIGN.md): Sean's concept and clearly marked prototype assumptions.
- [Roadmap](ROADMAP.md): small, playable milestones.
- [Art direction](docs/ART_DIRECTION.md): Flint references, the confirmed era, palette, and five approved concept studies.
- [Balance notes](docs/BALANCE_NOTES.md): proposed economy, timing and tuning.
- [Assembly playtest plan](docs/PLAYTEST_PLAN.md): M1 repeatable cases and checks.
- [Daily-loop playtest plan](docs/DAILY_PLAYTEST.md): M2 choices, save checkpoints and complete-cycle testing.
- [Shared agent instructions](AGENTS.md): coordination and engineering rules.
- [Agent onboarding](docs/AGENT_ONBOARDING.md): Claude, Gemini, and other tools; includes copy/paste prompts.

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

1. Install the standard Godot 4.8 stable editor (not the .NET version).
2. Download or clone this repository. Open Godot, choose **Import**, and select `project.godot` in the repository root.
3. Press **F5** to launch the daily routine. Select preparations and a route to work, then clock in when ready.

From a terminal, with the Godot executable available:

```sh
godot --headless --editor --path . --import --quit
godot --path .
```

### Daily routine

Choose a numbered option with the mouse or number keys (1–3). Preparations and meals have visible focus, health and money effects; you can always take a free route. At the plant, click Clock In or press Enter. Choose Continue to Morning when the shift result is shown to collect the earnings and move on. Morning choices lead to the bedroom; sleep starts the next evening.

The game saves progress at safe daily checkpoints. Reopening at the plant replays the shift from its pre-work state, rather than saving unfinished bolts or giving earnings twice. After acknowledging shift results, it resumes from the paid morning. The New Game action requires confirmation. All daily content and tuning live in `data/daily.json` (currently at most three options per location); assembly balance still lives in `data/balance.json`.

For standalone M1 practice without changing daily progress, open `scenes/station.tscn` in the Godot editor and press **F6**, or run `godot --path . --scene res://scenes/station.tscn`.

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
godot --headless --path . --quit-after 10
```

Integrated M2 verification on Godot 4.8.stable.official.6b1d9928d: editor import and 10-frame campaign startup passed; **673 checks, zero failures** across 155 M1 model, 16 M1 standalone station-input, 459 M2 daily model and 43 M2 integrated scene/checkpoint checks. The integrated runner uses a disposable save file and synthetic keyboard/mouse events, not physical hardware. No rendered visual or human gameplay testing was performed because the execution environment was headless. See the [M1 playtest plan](docs/PLAYTEST_PLAN.md) and [M2 playtest plan](docs/DAILY_PLAYTEST.md).

### Prototype limitations

The playable prototype is local desktop Godot source. A standalone executable or web export is not included. No controller support, finished sprites/audio, explorable maps, deep diner relationships, promotion system or endings yet. The bar and liquor-store choices currently provide story texture and costs but no mechanical advantage over going home; later character interactions or relief systems can give them a distinct purpose. Daily health does not yet trigger illness or death. Numbers are playtest proposals rather than a historical wage model. Edit `data/balance.json` for iterative tuning (the station currently has four bolt targets).

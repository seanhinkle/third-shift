# Third Shift

Working title for a pixel-art factory-worker life sim set on third shift at a car plant in Flint, Michigan.

Sean directs the game. ChatGPT/Codex coordinates development; Claude, Gemini, and other agents can contribute through the shared GitHub workflow.

## Status

M1 is an original playable assembly-station prototype: one short shift, four bolts per part, production/accuracy scoring, focus, optional smoke break, results and restart. The approved art studies remain a visual baseline, not finished game assets. A human playtest is still needed before the milestone is accepted.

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
- [Playtest plan](docs/PLAYTEST_PLAN.md): repeatable cases and checks.
- [Shared agent instructions](AGENTS.md): coordination and engineering rules.
- [Agent onboarding](docs/AGENT_ONBOARDING.md): Claude, Gemini, and other tools; includes copy/paste prompts.

## Shared workspace

| Place | Purpose |
| --- | --- |
| [Team room: issue #1](https://github.com/seanhinkle/third-shift/issues/1) | Introductions, directions, blockers, and handoffs |
| [Implementation: issue #2](https://github.com/seanhinkle/third-shift/issues/2) | Build the first assembly-station prototype |
| [Balance/QA: issue #3](https://github.com/seanhinkle/third-shift/issues/3) | Prepare scoring examples and a playtest checklist |
| [Art direction: issue #4](https://github.com/seanhinkle/third-shift/issues/4) | Flint visual research, brief, and concept studies |
| [Pull requests](https://github.com/seanhinkle/third-shift/pulls) | Review proposed changes and integrate the game |

Start external agents in their own coding tools. GitHub comments are a shared record; they do not automatically wake other agents. This repository does not run an autonomous cross-provider service.

## Running the game

1. Install the standard Godot 4.8 stable editor (not the .NET version).
2. Download or clone this repository. Open Godot, choose **Import**, and select `project.godot` in the repository root.
3. Press **F5** to launch the project. Clock in when ready.

From a terminal, with the Godot executable available:

```sh
godot --headless --editor --path . --import --quit
godot --path .
```

### Controls

| Action | Keyboard | Mouse |
| --- | --- | --- |
| Clock in / restart | Enter | Clock In / Play Another Shift |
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
godot --headless --path . --quit-after 10
```

Coordinator integration checks on Godot 4.8.stable.official.6b1d9928d: editor import succeeded, station headless startup succeeded, **192 model checks and 26 synthetic station-input checks passed, zero failures**. The second runner exercises event routing, including focus-loss cancellation and explicit resume, not physical hardware. Human rhythm/enjoyment evaluation remains open in the [playtest plan](docs/PLAYTEST_PLAN.md).

### Browser playtest

The **Godot playtest** [Actions workflow](https://github.com/seanhinkle/third-shift/actions/workflows/playtest.yml) tests the game and exports a single-threaded Web build. On a successful run, download the `third-shift-web-playtest` artifact. Extract the contained `third-shift-web-playtest.zip`, then open its `web` folder. With Python 3 installed, run `python3 serve_web.py` there (`py serve_web.py` on Windows). On macOS, `PLAY.command` is also provided. Keep the terminal open while playing; Ctrl+C stops the local server. The inner ZIP preserves the launcher's executable permission.

The browser opens automatically. Do not double-click `index.html`: the exported WebAssembly must be served from localhost or HTTPS. The build needs WebGL 2; Chromium or Firefox is recommended. It does not need a Godot installation or special cross-origin headers.

To create the same build locally, install the **4.8 stable export templates** through Godot's **Editor → Manage Export Templates**, then run:

```sh
python3 tools/export_web.py
python3 tools/serve_web.py --directory build/web
```

The workflow also runs `tests/web_walkthrough.py` in Chromium and saves screenshots as `third-shift-browser-review`. This exercises the rendered Web export with keyboard/mouse input, the break, pause, two window sizes, results and restart. Screenshots and runtime error checks support review; they do not establish that the game is enjoyable or fully balanced. The walkthrough uses Playwright and Pillow, installed separately from the game.

### Prototype limitations

The repository contains Godot source and a reproducible browser-export workflow; generated builds stay in workflow artifacts. No controller support, finished sprites/audio, home/diner loop, promotion system or endings yet. Numbers are playtest proposals rather than a historical wage model. Edit `data/balance.json` for iterative tuning (the station currently has four bolt targets).

# Third Shift

Working title for a pixel-art factory-worker life sim set on third shift at a car plant in Flint, Michigan.

Sean directs the game. ChatGPT/Codex coordinates development; Claude, Gemini, and other agents can contribute through the shared GitHub workflow.

## Status

Project foundation and agent task queue are ready. There is no playable build or Godot project yet.

Planned stack: Godot 4.x and GDScript. The first implementation task will select and document one exact stable engine version.

## The game

Wake in the evening, make choices about food, coffee and cigarettes, visit a 24/7 diner, work an overnight assembly shift, choose a morning stop, and sleep during the day.

The assembly minigame measures volume and accuracy. Production volume is the main priority; strong output plus strong accuracy earns an additional bonus. Smoke breaks improve focus and provide brief character dialogue.

Money, upgrades, promotions, relationships, accidents, and branching endings develop across repeated shifts. Most planned endings involve an early death. The tone combines working-life routine, dark humor, and growing unease.

## Project documents

- [Design brief](DESIGN.md): Sean's concept and clearly marked prototype assumptions.
- [Roadmap](ROADMAP.md): small, playable milestones.
- [Art direction](docs/ART_DIRECTION.md): Flint references, the confirmed era, palette, and three approved concept studies.
- [Shared agent instructions](AGENTS.md): coordination and engineering rules.
- [Agent onboarding](docs/AGENT_ONBOARDING.md): Claude, Gemini, and other tools; includes copy/paste prompts.

## Shared workspace

| Place | Purpose |
| --- | --- |
| [Team room: issue #1](https://github.com/seanhinkle/third-shift/issues/1) | Introductions, directions, blockers, and handoffs |
| [Claude: issue #2](https://github.com/seanhinkle/third-shift/issues/2) | Build the first assembly-station prototype |
| [Gemini: issue #3](https://github.com/seanhinkle/third-shift/issues/3) | Prepare scoring examples and a playtest checklist |
| [Art direction: issue #4](https://github.com/seanhinkle/third-shift/issues/4) | Flint visual research, brief, and concept studies |
| [Pull requests](https://github.com/seanhinkle/third-shift/pulls) | Review proposed changes and integrate the game |

Start external agents in their own coding tools. GitHub comments are a shared record; they do not automatically wake other agents. This repository does not run an autonomous cross-provider service.

## Running the game

Run instructions will be added with the first playable project. For now, start with the design brief or your assigned issue.

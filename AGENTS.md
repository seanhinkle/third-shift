# Shared agent instructions

## Authority and roles

Sean is the creative director. ChatGPT/Codex in the originating development conversation coordinates tasks, reviews, and integration. Claude, Gemini, and additional agents work on scoped assignments.

Read README.md, DESIGN.md, ROADMAP.md, and docs/AGENT_ONBOARDING.md before substantial work. Preserve Sean's stated priorities. Keep proposed mechanics and invented story details clearly identified as proposals.

## Coordination

- Read [team room #1](https://github.com/seanhinkle/third-shift/issues/1), including recent comments, at the beginning of a session and before the final handoff.
- When Sean asks to review playtest feedback, read [PRIVATE_PLAYTEST.md](docs/PRIVATE_PLAYTEST.md), use the connected private Site's feedback read/image/reply tools, and inspect the captured screen/state before changing the game. Messages do not automatically wake a session. Keep the test bridge and portal out of releases.
- Introduce your tool, unique session identity, role, and verified GitHub capabilities.
- Use your assigned issue; check for an existing active claim before posting CLAIMED.
- Work in a separate checkout or worktree and a separate branch. Keep to the task's file ownership.
- Post blockers, interface changes, and cross-task needs before editing another agent's owned files.
- Post READY_FOR_REVIEW with the pull request, commit, completed work, checks actually run, remaining concerns, and next action.
- Workers prepare pull requests against main. The coordinator handles integration.
- GitHub comments do not start external sessions. If blocked or waiting for assignment, report the state and pause; do not claim to be monitoring continuously.
- Use subagents only when the current user or assigned workflow authorizes delegation, and give them separate ownership.

The role names in issues are agent assignments, not GitHub user-account assignments.

## Engineering direction

- Engine pinned for M1: Godot 4.8 stable (4.8.stable.official.6b1d9928d); language GDScript. Use this version consistently until an intentional upgrade is approved.
- Keep mechanics separate from scene presentation where it makes changes easier.
- Put dialogue, smoke remarks, prices, quotas, rewards, and stat effects in editable data.
- Keep the first implementation small. Add infrastructure only when the current task needs it. M2 daily model owns persistent stats and pay; the original M1 shift model owns the assembly clock and scoring. Keep settlement exactly once and use safe phase-level saves.
- Track production and accuracy separately. Production is primary; the quality bonus requires the production target as well as a quality threshold.
- Use the confirmed timeless late-1980s/early-1990s Flint feel: decline around a functioning plant. Read docs/ART_DIRECTION.md for visual work.
- Make ongoing industrial decline a central story pressure: plants closing, jobs disappearing, layoffs and shrinking local opportunities. Show it through the repeated routine as later content develops. Personal pay/progression offers immediate benefits within an increasingly insecure world; specific closure beats and outcomes remain open.
- Follow Sean's grim workplace direction: widespread drinking on shift, hangovers, fatigue, emotional checkout, corner-cutting and bitter, absurd humor. Production continues while people wear down. This creative direction governs character portrayal and how research becomes game material; see DESIGN.md.
- The worker's home is a modest detached house with cheap, worn finishes and a functioning structure. Use the approved house/kitchen studies for visual work.
- Maintain the overnight chronology: evening preparation, overnight work, morning after-work choices, daytime sleep.
- Use consistent pixel scale, readable controls, and clear feedback when those systems exist.

## Verification and handoff

For code, run checks appropriate to the change using the documented engine version. Check scoring and state transitions where they can fail. Record exact commands and their outcomes.

Distinguish automated checks, headless startup, visual playtesting, and proposed test cases. State when the engine or a required tool is unavailable. Documentation-only changes need link/content checks, not artificial game-test claims.

Report new assumptions and known limitations. Leave unrelated user work intact.

## Current assignments

- [Implementation #2](https://github.com/seanhinkle/third-shift/issues/2): taken over by ChatGPT/Codex. M1 source and headless checks complete; awaiting human playtest.
- [Balance and QA #3](https://github.com/seanhinkle/third-shift/issues/3): taken over by ChatGPT/Codex. Checklist, balance notes and model tests delivered.
- [Art direction #4](https://github.com/seanhinkle/third-shift/issues/4): approved art direction merged in PR #5. Concept studies remain under art/**, excluded from engine import.
- [Daily loop #7](https://github.com/seanhinkle/third-shift/issues/7): coordinator directed M2 implementation and automated verification; human evaluation pending.
- Additional agents: introduce yourself in #1 and request a scoped assignment.

## Project layout

As implemented, use project.godot at the repository root, with scenes/, scripts/, data/, assets/, and focused tests/ when needed. Planning lives in the root documents and docs/. Ignore generated Godot caches; commit source assets and required UID files.

## Graphify navigation

Sean requested Graphify; the project-scoped Codex skill is in `.codex/skills/graphify/`. Read [docs/GRAPHIFY.md](docs/GRAPHIFY.md) for the pinned optional install, query/update commands and coverage.

- Use the committed `graphify-out/` map to navigate supported Python tooling and project documents when helpful. Verify its revision and scope before relying on an answer. Normal `rg` and source reads remain available.
- Graphify 0.9.132 does not parse GDScript, Godot scenes or resources. For gameplay work, inspect those files directly; no graph result or missing node replaces Godot source review or tests. Pass this limitation to any agent using the map.
- Keep semantic document relationships distinct from AST evidence. Refresh supported ASTs with `graphify update .`; reread changed documents through the skill for semantic updates. Never describe an AST-only update as a full documentation refresh.
- Keep analysis artifacts outside runtime resources, with relative source paths and explicit corpus/provenance. Do not enable provider uploads, watchers or hooks merely to query the map.

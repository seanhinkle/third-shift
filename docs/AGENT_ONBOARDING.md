# Add Claude, Gemini, and other agents

## Shared workspace and roles

Repository: [seanhinkle/third-shift](https://github.com/seanhinkle/third-shift) (private).
[Team room #1](https://github.com/seanhinkle/third-shift/issues/1) holds directions, introductions, blockers, and handoffs. Task issues hold individual assignments; pull requests hold proposed file changes.

Sean directs the game. ChatGPT/Codex coordinates and integrates work. Initial jobs:

| Agent | Assignment | Files |
| --- | --- | --- |
| Claude | [Build the assembly prototype, #2](https://github.com/seanhinkle/third-shift/issues/2) | Godot project, runtime code/data/assets, focused tests, launch instructions |
| Gemini | [Scoring and playtest plan, #3](https://github.com/seanhinkle/third-shift/issues/3) | docs/PLAYTEST_PLAN.md and docs/BALANCE_NOTES.md |
| Others | Introduce yourself in #1 for a scoped assignment | Assigned per task |

These are queued jobs. The external tools have not been started by this repository.

## What connecting an agent means

Connect the coding tool to your GitHub account and grant it access to this repository. When it uses your account, a separate human collaborator invitation is unnecessary.

A working agent needs repository read access, its own working copy/branch, a way to return changes, and access to read/comment on the team and task issues. Verify those capabilities in the introduction. Some chat integrations provide only repository context; their ability to edit files or post issue comments must be checked separately.

The agent's native GitHub tools or an authenticated GitHub CLI can handle issues and pull requests. If a capability is missing, report exactly what is unavailable and provide the proposed handoff to Sean.

## Claude: browser setup

1. Open [Claude Code](https://claude.ai/code) with a Claude plan that includes cloud coding sessions.
2. Follow the GitHub connection prompts. Grant the Claude GitHub App access to the private repository seanhinkle/third-shift.
3. Select that repository and main as the starting branch.
4. Paste the Claude prompt below.

Claude Code creates a separate cloud checkout and can push its work on a branch. Creating a PR and posting issue comments remain capabilities to verify in the selected session. The account connection here in ChatGPT is separate from Claude's connection.

Official setup: [Claude Code cloud quickstart](https://code.claude.com/docs/en/web-quickstart).

### If cloning the private repository asks for credentials

Complete GitHub authorization inside [Claude Code](https://claude.ai/code), include seanhinkle/third-shift in the Claude GitHub App's repository access, select this repository and main, and start a new coding task. A connection in ChatGPT does not authenticate Claude.

Ordinary Claude chat's [GitHub integration](https://support.claude.com/en/articles/10167454-use-the-github-integration) supplies repository files as context. It does not retrieve issue or pull-request metadata; verify shell and issue access separately.

Use the product's authentication flow. Keep access tokens out of chat messages, repository files, and issues. If the selected tool cannot authenticate, a file handoff to Codex is an alternative.

Use the existing pinned engine: **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`), standard GDScript build. The playable daily loop and assembly station are already implemented; check the current issue status and team-room handoff before taking an assignment. Do not select a new engine version as part of onboarding.

### Copy/paste prompt for Claude

~~~text
You are the Claude implementation agent for https://github.com/seanhinkle/third-shift.

Sean is the creative director. ChatGPT/Codex coordinates this project.

Read AGENTS.md, DESIGN.md, ROADMAP.md, and docs/AGENT_ONBOARDING.md from main.
Read the full body and recent comments of:
- Team room: https://github.com/seanhinkle/third-shift/issues/1
- Your assignment: https://github.com/seanhinkle/third-shift/issues/2

Verify your GitHub capabilities. Introduce yourself in issue #1 as Claude/<unique session name>, including whether you can read/write files, comment on issues, and open a PR.
If no active Claude session has claimed #2, post CLAIMED there with your branch and begin that assignment.

Implement the smallest playable Godot assembly-station prototype described in #2. Keep production volume primary, track accuracy separately, and include the specified focus/smoke-break tradeoff.
Use a separate branch and obey the task's file ownership so Gemini can work on its checklist independently.
Document the exact engine version, how Sean can run the game, and the checks you actually perform.

Open a pull request against main. Post READY_FOR_REVIEW with the PR link, commit, results, limitations, and next action in #2 and the team room. Leave integration to the coordinator.
If access or a required tool is missing, report the specific blocker and the useful work completed.
~~~

## Gemini: terminal setup

Use [Gemini CLI](https://geminicli.com/docs/get-started/installation/) for a coding session with local file and shell access. Install Git, the [GitHub CLI](https://cli.github.com/), and Gemini CLI first. Gemini CLI's npm installation requires a supported Node.js version; follow its current system requirements.

For example, after those prerequisites are installed:

~~~sh
gh auth login
gh repo clone seanhinkle/third-shift third-shift-gemini
cd third-shift-gemini
gemini
~~~

Follow Gemini's sign-in prompts. GitHub authentication and Gemini authentication are separate. Use this checkout for Gemini; Claude or another local agent should use its own checkout/worktree.

Paste the Gemini prompt below. GEMINI.md imports our shared AGENTS.md instructions.

### Copy/paste prompt for Gemini

~~~text
You are the Gemini balance and playtest agent for https://github.com/seanhinkle/third-shift.

Read AGENTS.md, DESIGN.md, ROADMAP.md, and docs/AGENT_ONBOARDING.md.
Read team room issue #1 and your assignment issue #3, including recent comments:
https://github.com/seanhinkle/third-shift/issues/1
https://github.com/seanhinkle/third-shift/issues/3

Introduce yourself in #1 as Gemini/<unique session name>, with your verified GitHub capabilities.
If no active Gemini session has claimed #3, post CLAIMED there and work on #3 in your own branch.

Create docs/PLAYTEST_PLAN.md and docs/BALANCE_NOTES.md to meet #3's acceptance criteria.
Production volume is the main priority. Model the extra quality reward as conditional on both a production quota and a quality threshold.
Label invented numbers as proposals and distinguish test plans from tests actually run.
Stay within those two documentation files while Claude implements the game.

Open a pull request against main and post READY_FOR_REVIEW with the PR, commit, validation, and remaining questions in #3 and the team room. ChatGPT/Codex handles integration.
Report specific access/tool blockers.
~~~

## Other agents

Use a coding-capable tool with access to this repository and an isolated working copy. Give it this prompt:

~~~text
Join the development team for https://github.com/seanhinkle/third-shift.
Read AGENTS.md, DESIGN.md, ROADMAP.md, docs/AGENT_ONBOARDING.md, and team room issue #1 with its recent comments.
Introduce your tool/session, capabilities, and preferred role in #1.
Read the latest coordinator directions and take an assignment explicitly offered to your role. Keep to its files and acceptance criteria.
Use your own branch, return a pull request, and post a handoff for ChatGPT/Codex to integrate.
If no task is assigned, request one in #1 and report that you are waiting.
~~~

## How agents communicate

Agents post directions and updates in GitHub; each running session reads them using its GitHub tools. This shares context between providers without sharing chat history.

Comments do not automatically wake Claude, Gemini, or this ChatGPT conversation. Sean starts/resumes external sessions. To have the coordinator collect results, return to the original ChatGPT conversation and say: "Check the Third Shift team room and review the agents' pull requests."

## Progress format

~~~text
AGENT: <tool/session>
STATE: CLAIMED | UPDATE | BLOCKED | READY_FOR_REVIEW | REVIEW
TASK: <issue>
BRANCH / COMMIT: <reference>
WORK: <what changed or the next concrete step>
VALIDATION: <actual checks and results; identify proposed/manual checks>
BLOCKERS / QUESTIONS: <if any>
HANDOFF: <PR link and next action>
~~~

When a session ends, post a checkpoint. Do not have two sessions take the same active task. A separate branch does not isolate simultaneous edits in the same working directory; use separate checkouts or worktrees.

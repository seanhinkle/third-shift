# Project knowledge map

[Graphify](https://github.com/Graphify-Labs/graphify) is an optional agent navigation tool. Its project-scoped Codex skill is installed in `.codex/skills/graphify/`; the pinned CLI package is `graphifyy==0.9.132` (double **y**). It is not a game dependency.

## Coverage comes first

The first map covers project Markdown, supported configuration and Python playtest/export tooling. `.graphifyignore` excludes art, assets, licenses, installed skill instructions and generated graphs. Images were not analyzed in this pass.

**This version has no native GDScript or Godot scene/resource parser.** The graph is not a complete gameplay call graph. Document nodes may describe a Godot feature; they do not prove that its implementation or behavior is correct. Missing nodes do not establish that a feature, caller or test is absent. Read `scripts/`, `scenes/`, `tests/*.gd` and Godot configuration directly for gameplay changes, then run the relevant Godot checks.

The [generated report](../graphify-out/GRAPH_REPORT.md) records the source revision, exact corpus, unsupported files and verification. [graph.json](../graphify-out/graph.json) is machine-readable. Download/open [graph.html](../graphify-out/graph.html) to explore the interactive map; GitHub does not render the HTML viewer inline. It loads its visualization libraries from public CDNs in the browser. Queries work locally without opening that viewer.

The initial AST pass also misidentifies `super().end_headers()` in `tools/serve_web.py:31` as a recursive call. The snapshot marks that edge AMBIGUOUS and records the warning; it is not evidence of recursion. Source review confirms a superclass call. Recheck this upstream limitation when regenerating.

## Install and query

From the repository root, using Python 3.10 or later:

```sh
python3 -m venv .venv-graphify
. .venv-graphify/bin/activate
python -m pip install -r tools/requirements-graphify.txt
export GRAPHIFY_BACKEND=none
export GRAPHIFY_QUERY_LOG_DISABLE=1
graphify --version
graphify explain docs/PRIVATE_PLAYTEST.md
graphify def export_playtest
graphify callers export_playtest
```

On Windows, activate with `.venv-graphify\Scripts\Activate.ps1`. The two environment variables above use POSIX shell syntax; in PowerShell use `$env:GRAPHIFY_BACKEND='none'` and `$env:GRAPHIFY_QUERY_LOG_DISABLE='1'`.

The local backend setting prevents automatic external model calls. The initial semantic pass uses the existing host agent session. No separate provider key or cloud account is required. Host session token usage is unavailable to the CLI; zero external-API counters must not be presented as zero total AI usage.

## Rebuild and share

Invoke `$graphify` in a Codex session with the project skill available. Ask for the existing `.graphifyignore` text/code scope, explicitly excluding unsupported Godot formats from structural claims. The skill detects files, extracts supported ASTs, delegates document reading to bounded chunks, validates coverage and combines the results. Use the same extraction specification for semantic cache lookup and save. Do not silently publish an incomplete semantic pass.

For supported code changes, `graphify update .` refreshes the AST. It does **not** make GDScript supported, and the AST-only update does not reread changed documentation. Re-extract changed documents with the skill before claiming the semantic map is current. Regenerate HTML with `graphify export html`. Check the recorded source revision and changed paths before relying on any committed snapshot.

Commit the JSON, report and HTML together after verification. Keep machine-specific paths, manifests, caches and token counters ignored. Preserve relative source paths. Update the report's coverage/provenance note; label host token usage unavailable when actual counts are not exposed.

No watcher, automatic agent session, external model backend, strict hook or global configuration is enabled. The installer's Codex no-op hook was omitted. The generated `AGENTS.md` section was adapted to this project's unsupported Godot source and existing source-verification rules. The vendored skill/reference files are unmodified; their upstream licenses and notice are alongside them. `.gdignore` excludes the map and skill directory from Godot import/export. Gameplay files and the hosted playtest remain unchanged.

# Graph Report - third-shift  (2026-12-21)

> Partial project map: no native GDScript/Godot scene or resource parsing. Documentation relationships are semantic evidence, not verified gameplay calls. Art/images are outside this pass.

## Snapshot provenance

- Base source: `f704173942a35ca46f44c6dd67f1ed89409cce2d`; includes this integration's AGENTS/README/onboarding/Graphify documentation overlay. File SHA-256 values are in `graph.json` → `graph.coverage.source_sha256`.
- Detection: 34 files (~23,970 words); 21 document/text files read completely in two validated host-agent chunks; 13 AST candidates.
- AST output: 7 Python files and the YAML workflow. Five game-data JSON files were detected but produced no AST nodes; no JSON gameplay-data coverage is claimed.
- Clustering: Graphify's deterministic Louvain fallback; optional Leiden libraries were not installed.
- CLI and dependency: `graphifyy==0.9.132`. No external model backend, separate API key, watcher or strict hook. Host token counts are unavailable; external API counters exclude existing host-session work.
- The exact unsupported-file list follows below. Unsupported files are not proof of missing features. Read the Godot source and run its tests for gameplay changes.
- Source review found and corrected the old foundation-only engine instruction in `docs/AGENT_ONBOARDING.md`; Godot remains pinned to 4.8 stable.

## Detected unsupported formats

- `.gitattributes`
- `.gitignore`
- `.graphifyignore`
- `export_presets.cfg`
- `playtest/.gdignore`
- `playtest/bridge.gd`
- `project.godot`
- `scenes/character_preview.tscn`
- `scenes/day_loop.tscn`
- `scenes/station.tscn`
- `scripts/character_catalog.gd`
- `scripts/character_catalog.gd.uid`
- `scripts/character_motion.gd`
- `scripts/character_motion.gd.uid`
- `scripts/character_portrait.gd`
- `scripts/character_portrait.gd.uid`
- `scripts/character_preview.gd`
- `scripts/character_preview.gd.uid`
- `scripts/daily_art.gd`
- `scripts/daily_art.gd.uid`
- `scripts/daily_model.gd`
- `scripts/daily_model.gd.uid`
- `scripts/day_loop.gd`
- `scripts/day_loop.gd.uid`
- `scripts/location_scene.gd`
- `scripts/location_scene.gd.uid`
- `scripts/shift_model.gd`
- `scripts/shift_model.gd.uid`
- `scripts/station.gd`
- `scripts/station.gd.uid`
- `tests/render_character_review.gd`
- `tests/render_character_review.gd.uid`
- `tests/render_morning_visits.gd`
- `tests/render_morning_visits.gd.uid`
- `tests/test_character_animation.gd`
- `tests/test_character_animation.gd.uid`
- `tests/test_daily_loop.gd`
- `tests/test_daily_loop.gd.uid`
- `tests/test_daily_model.gd`
- `tests/test_daily_model.gd.uid`
- `tests/test_morning_visits.gd`
- `tests/test_morning_visits.gd.uid`
- `tests/test_playtest_bridge.gd`
- `tests/test_playtest_bridge.gd.uid`
- `tests/test_shift_model.gd`
- `tests/test_shift_model.gd.uid`
- `tests/test_station_input.gd`
- `tests/test_station_input.gd.uid`

## Extraction diagnostics

```text
[graphify] MultiDiGraph edge-collapse diagnostic
input: <in-memory>
input_stage: provided JSON (normal graph.json is post-build)
effective_directed: <direct-call>
nodes: 183
unverified_code_nodes: 0
raw_edges: 319
valid_candidate_edges: 255
missing_endpoint_edges: 0
dangling_endpoint_edges: 64
external_reference_edges: 0
self_loop_edges: 1
exact_duplicate_edges: 0
directed_unique_endpoint_pairs: 234
directed_same_endpoint_collapsed_edges: 21
undirected_unique_endpoint_pairs: 233
undirected_same_endpoint_collapsed_edges: 22
same_endpoint_group_count: 12
relation_variant_groups: 2
source_file_variant_groups: 0
source_location_variant_groups: 11
context_variant_groups: 0
post_build_graph_type: Graph
post_build_edges: 297
producer_suppression_sites: 14
producer_suppression_examples:
  - L2080 seen_ids arity=unknown
  - L2778 seen_ids arity=unknown
  - L2780 seen_doc_refs arity=unknown
  - L3411 seen_ids arity=unknown
  - L3558 seen_ids arity=unknown
  - L6152 seen_keys arity=unknown
  - L6338 seen_keys arity=unknown
  - L6477 seen_bases arity=3
examples:
  - github_workflows_playtest_build_steps -> github_workflows_playtest_steps_name edges=5 relations=['contains'] locations=['L23', 'L36', 'L49', 'L54', 'L58'] contexts=['']
  - github_workflows_playtest_build_steps -> github_workflows_playtest_steps_run edges=5 relations=['contains'] locations=['L25', 'L38', 'L50', 'L55', 'L59'] contexts=['']
  - tools_playtest_feedback_main -> tools_playtest_feedback_main_request edges=4 relations=['calls', 'contains'] locations=['L33', 'L49', 'L52', 'L65'] contexts=['', 'call']
  - github_workflows_playtest_build_steps -> github_workflows_playtest_steps_uses edges=3 relations=['contains'] locations=['L22', 'L62', 'L69'] contexts=['']
  - github_workflows_playtest_build_steps -> github_workflows_playtest_steps_shell edges=2 relations=['contains'] locations=['L24', 'L37'] contexts=['']
note: normal graph.json is post-build; raw producer loss must be measured earlier.
```

The raw AST references 22 external modules/symbols before the builder declares their stub nodes; the saved graph has no dangling endpoints. The 22 combined endpoint pairs retain additional source locations in `also_seen`. One upstream self-call at `tools/serve_web.py:31` is a misresolved `super().end_headers()` call; the snapshot downgrades it to AMBIGUOUS (0.2), and direct source review confirms a superclass call. These diagnostics describe parser output, not game defects.


## Corpus Check
- Corpus is ~23,970 words - fits in a single context window. You may not need a graph.

## Summary
- 205 nodes · 297 edges · 10 communities (8 shown, 2 thin omitted)
- Extraction: 90% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 28 edges (avg confidence: 0.8)
- Host semantic token usage: unavailable. External model API calls: 0 (not zero total AI usage).

## Graph Freshness
- Built from commit: `f7041739`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Refresh supported ASTs with `graphify update .`; re-extract changed documents with the skill. Godot source still requires direct review.

## Community Hubs (Navigation)
- Private playtest tooling
- Flint cast and locations
- Agent coordination and feedback
- Release and browser workflow
- Work routine and decline
- Daily loop playtesting
- CI build steps
- Graphify scope and maintenance
- Pull request review

## God Nodes (most connected - your core abstractions)
1. `export_playtest()` - 9 edges
2. `main()` - 9 edges
3. `steps` - 7 edges
4. `with` - 5 edges
5. `main()` - 5 edges
6. `main()` - 5 edges
7. `on` - 4 edges
8. `build` - 4 edges
9. `capture()` - 4 edges
10. `Decline through repeated views` - 4 edges

## Surprising Connections (you probably didn't know these)
- `No native GDScript, Godot scene or resource parser` --semantically_similar_to--> `Graphify lacks native Godot parser coverage`  [INFERRED] [semantically similar]
  docs/GRAPHIFY.md → AGENTS.md
- `Industrial decline in a functioning plant` --semantically_similar_to--> `Decline through repeated views`  [INFERRED] [semantically similar]
  DESIGN.md → docs/ART_DIRECTION.md
- `Grim workplace habits` --semantically_similar_to--> `Period evidence versus creative interpretation`  [INFERRED] [semantically similar]
  DESIGN.md → docs/FLINT_WORKER_LIFE_RESEARCH.md
- `Overnight daily loop` --semantically_similar_to--> `Free entry conversation purchase exit`  [INFERRED] [semantically similar]
  DESIGN.md → docs/MORNING_VISITS.md
- `Production first scoring` --semantically_similar_to--> `Conditional quality reward`  [INFERRED] [semantically similar]
  DESIGN.md → docs/BALANCE_NOTES.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Private feedback read and reply workflow** — docs_private_playtest_capture_context, docs_private_playtest_durable_reports, docs_private_playtest_private_mcp, docs_private_playtest_asynchronous_chat [EXTRACTED 1.00]
- **Scoped cross-provider assignment and coordinator handoff** — agents_team_room, docs_agent_onboarding_verified_access, docs_agent_onboarding_handoff_format, github_issue_template_agent_task_ready_for_review [INFERRED 0.95]

## Communities (10 total, 2 thin omitted)

### Community 0 - "Private playtest tooling"
Cohesion: 0.11
Nodes (8): capture(), main(), export_playtest(), main(), request(), rpc(), main(), end_headers()

### Community 1 - "Flint cast and locations"
Cohesion: 0.09
Nodes (27): Third Shift design brief, M2 checkpoint and campaign ownership, Mixed cast with smoking service characters, Morning visit content drafts, Overnight daily loop, Flint art direction, Intact worn detached house, Khirfans Super K visual identity (+19 more)

### Community 2 - "Agent coordination and feedback"
Cohesion: 0.08
Nodes (9): Sean directs; Codex coordinates; agents own scoped work, Godot 4.8 stable 6b1d9928d, Team room issue #1, Initial Claude implementation assignment #2, CLAIMED, UPDATE, BLOCKED, READY_FOR_REVIEW and REVIEW status format, Onboarding requires pinned Godot 4.8 stable 6b1d9928d, Owner-private hosted Third Shift playtest, check_release.py verifies private harness exclusion (+1 more)

### Community 3 - "Release and browser workflow"
Cohesion: 0.08
Nodes (14): concurrency, cancel-in-progress, group, name, on, pull_request, push, workflow_dispatch (+6 more)

### Community 4 - "Work routine and decline"
Cohesion: 0.09
Nodes (14): Progression accidents and endings, Assembly balance notes, Prototype assembly tuning, Rhythm and quota playtest questions, Shipped bolt accuracy accounting, Diverse worker histories and disagreement, Flint plant worker life research, Relief coverage as social pressure (+6 more)

### Community 5 - "Daily loop playtesting"
Cohesion: 0.12
Nodes (11): Human questions about Flint setting, tradeoffs and pacing, Morning venue chat, reload, affordability and v1 save cases, Zero parts, partial last part, bell, pause and restart cases, Smoke break trades continuing shift time and health for focus, Player-only questions: clarity, satisfying repetition and Flint atmosphere, Compare volume versus accuracy and conditional bonus, Assembly controls, Evening preparation → diner or direct route → shift → morning → sleep (+3 more)

### Community 6 - "CI build steps"
Cohesion: 0.13
Nodes (15): runs-on, steps, timeout-minutes, jobs, build, if, name, run (+7 more)

### Community 7 - "Graphify scope and maintenance"
Cohesion: 0.17
Nodes (3): Optional graphifyy 0.9.132 development tool, Tested exact-path explain and export_playtest structural queries, graphifyy==0.9.132

## Ambiguous Edges - Review These
- `end_headers()` → `end_headers()`  [AMBIGUOUS]
  tools/serve_web.py · relation: calls

## Knowledge Gaps
- **30 isolated node(s):** `Coordinator integrates reviewed pull requests`, `Sean directs; Codex coordinates; agents own scoped work`, `Initial Claude implementation assignment #2`, `Initial Gemini balance/playtest assignment #3`, `Evening preparation → diner or direct route → shift → morning → sleep` (+25 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 83 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `jobs` connect `CI build steps` to `Release and browser workflow`?**
  _High betweenness centrality (0.124) - this node is a cross-community bridge._
- **What connects `Coordinator integrates reviewed pull requests`, `Sean directs; Codex coordinates; agents own scoped work`, `Initial Claude implementation assignment #2` to the rest of the system?**
  _30 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Private playtest tooling` be split into smaller, more focused modules?**
  _Cohesion score 0.10510510510510511 - nodes in this community are weakly interconnected._
- **Should `Flint cast and locations` be split into smaller, more focused modules?**
  _Cohesion score 0.08669354838709678 - nodes in this community are weakly interconnected._
- **Should `Agent coordination and feedback` be split into smaller, more focused modules?**
  _Cohesion score 0.08275862068965517 - nodes in this community are weakly interconnected._
- **Should `Release and browser workflow` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `end_headers()` and `end_headers()`?**
  _Edge tagged AMBIGUOUS (relation: calls) - confidence is low._
## Verification of this snapshot

- `graphify --version`: 0.9.132. Both semantic chunks validated every dispatched text file and its complete line coverage before caching/merge.
- `graphify def export_playtest`: `tools/playtest_export.py:10`.
- `graphify callers export_playtest`: `tools/export_web.py:19 main()`; Graphify's own source cross-check reported `rg agrees`.
- `graphify explain docs/PRIVATE_PLAYTEST.md`: returned 12 linked sources/concepts covering capture, asynchronous replies, export isolation, release checks and the coordinator fallback. These are document relationships, not native Godot calls.
- Saved graph: 205 nodes, 297 links, ten communities; zero missing/dangling endpoints. The one known upstream superclass/self-call mapping remains explicitly AMBIGUOUS (0.2); raw extraction aggregation warnings are recorded above.
- All 34 corpus SHA-256 values match source. Tracked runtime/gameplay files are unchanged. JSON, HTML and report contain relative source paths and no workspace paths.
- Godot 4.8 editor import passed. `--export-pack Web build/graphify-check.pck` succeeded; actual resource-pack checks confirmed no `graphify-out/`, `.codex/` or private `playtest/` resources. A full local Web export was attempted first but could not run because Web templates are absent from this environment; the resource-pack check does not claim a browser launch.
- Hosted playtest build not republished. No new gameplay-test or human-acceptance claim.

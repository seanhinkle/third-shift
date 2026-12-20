# Private test code

This directory is ignored by the normal Godot project and excluded from release exports. `tools/playtest_export.py` includes it only in an isolated `--playtest` staging project. Never add this autoload to the release `project.godot`.

See [PRIVATE_PLAYTEST.md](../docs/PRIVATE_PLAYTEST.md) for the private game link, durable feedback connection, coordinator read/reply workflow and removal checks.

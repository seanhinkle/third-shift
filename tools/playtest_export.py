"""Stage a test-only autoload without changing the release project or preset."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


def export_playtest(root: Path, godot: str, source_ref: str = ""):
    runtime = []
    for folder in ("scenes", "scripts", "data", "assets"):
        runtime.extend(p for p in (root / folder).rglob("*") if p.is_file())
    runtime.extend(root / p for p in ("project.godot", "export_presets.cfg", "playtest/bridge.gd"))
    digest = hashlib.sha256()
    for path in sorted(runtime):
        digest.update(path.relative_to(root).as_posix().encode() + b"\0" + path.read_bytes())
    content_hash = digest.hexdigest()
    metadata = {"schema_version": 1, "build_id": content_hash[:16], "content_sha256": content_hash,
                "source_ref": source_ref, "mode": "private-playtest", "engine": "4.8.stable.official.6b1d9928d"}
    with tempfile.TemporaryDirectory(prefix="third-shift-playtest-") as temporary:
        staged = Path(temporary) / "project"
        shutil.copytree(root, staged, ignore=shutil.ignore_patterns(
            ".git", ".godot", "build", "art", "docs", "__pycache__"))
        (staged / "playtest" / ".gdignore").unlink(missing_ok=True)
        (staged / "playtest" / "build.json").write_text(json.dumps(metadata), encoding="utf-8")
        project = staged / "project.godot"
        project.write_text(project.read_text() + '\n[autoload]\nPlaytestBridge="*res://playtest/bridge.gd"\n', encoding="utf-8")
        preset = staged / "export_presets.cfg"
        preset.write_text(preset.read_text().replace(',playtest/*', '').replace(
            'custom_features=""', 'custom_features="playtest"').replace(
            'include_filter="data/*.json"', 'include_filter="data/*.json,playtest/build.json"'), encoding="utf-8")
        subprocess.run(["python3", str(staged / "tools/export_web.py"), "--godot", godot], cwd=staged, check=True)
        output = root / "build/playtest-web"
        if output.exists():
            shutil.rmtree(output)
        shutil.copytree(staged / "build/web", output)
        (output / "build.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
        assert b"playtest/bridge" in (output / "index.pck").read_bytes(), "Playtest bridge missing from test export"
    print(f"Private playtest engine {metadata['build_id']}: {output}")

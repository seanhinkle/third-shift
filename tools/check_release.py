"""Fail if a normal Web export includes any private playtest resources."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
pack = (root / 'build/web/index.pck').read_bytes()
html = (root / 'build/web/index.html').read_text()
assert b'playtest/' not in pack, 'Private playtest files entered the release pack'
assert 'ThirdShiftPlaytest' not in html and 'Talk to Codex' not in html
assert '[autoload]' not in (root / 'project.godot').read_text(), 'Test autoload changed the release project'
print('Release verified: no playtest resources, chat panel, capture bridge or test autoload')

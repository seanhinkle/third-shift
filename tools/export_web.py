#!/usr/bin/env python3
"""Export the pinned Godot project and assemble a portable local web playtest."""

import argparse
from pathlib import Path
import shutil
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot", help="Godot 4.8 stable executable")
    parser.add_argument("--playtest", action="store_true", help="Build the private feedback-enabled test copy in isolation")
    parser.add_argument("--source-ref", default="", help="Optional verified GitHub source ref for the playtest receipt")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    if args.playtest:
        from playtest_export import export_playtest
        export_playtest(root, args.godot, args.source_ref)
        return
    version = subprocess.check_output([args.godot, "--version"], text=True).strip()
    if version != "4.8.stable.official.6b1d9928d":
        parser.error(f"Expected 4.8.stable.official.6b1d9928d, got {version}.")
    output = root / "build" / "web"
    output.mkdir(parents=True, exist_ok=True)
    (root / "build" / ".gdignore").touch()
    subprocess.run([args.godot, "--headless", "--editor", "--path", str(root), "--import", "--quit"], check=True)
    subprocess.run([args.godot, "--headless", "--path", str(root), "--export-release", "Web", str(output / "index.html")], check=True)
    for name in ("index.html", "index.js", "index.wasm", "index.pck"):
        if not (output / name).is_file() or (output / name).stat().st_size == 0:
            raise RuntimeError(f"Export is missing {name}.")
    shutil.copy2(root / "tools" / "serve_web.py", output / "serve_web.py")
    for name in ("GODOT-LICENSE.txt", "GODOT-COPYRIGHT.txt"):
        shutil.copy2(root / "licenses" / name, output / name)
    (output / "PLAY.command").write_text('#!/bin/sh\ncd -- "$(dirname -- "$0")" || exit 1\npython3 serve_web.py\n', encoding="utf-8")
    (output / "PLAY.command").chmod(0o755)
    (output / "README.txt").write_text(
        "THIRD SHIFT — daily-loop playtest\n\n"
        "Unzip this entire folder. With Python 3 installed, run:\n"
        "  python3 serve_web.py\n"
        "On Windows: py serve_web.py\n"
        "On macOS you can also double-click PLAY.command.\n"
        "Your browser opens the game locally. Keep the terminal open. Ctrl+C stops it.\n"
        "Do not open index.html directly; WebAssembly needs the local server.\n\n"
        "At home/diner/morning: choose 1–3 or click an option.\n"
        "At work: Enter clocks in / continues to morning after results.\n"
        "Hold Space and release in the green window.\n"
        "1–4: choose bolt (the next empty bolt is selected automatically).\n"
        "Mouse: hold a bolt and release in the green window.\n"
        "B: smoke break once per shift. P or Esc: pause / resume.\n\n"
        "Prototype: 120-second shift, four bolts per part. Output is the main reward.\n"
        "Quota AND accuracy are required for the quality bonus.\n"
        "After work, choose a morning stop, go to bed and sleep until evening.\n"
        "Day, money and condition carry over. Safe checkpoints resume on reopening.\n"
        "New Game asks for confirmation before replacing your progress.\n"
        "Numbers, dialogue and graphics are provisional. Promotions/endings are future work.\n",
        encoding="utf-8")
    bundle = root / "build" / "third-shift-web-playtest"
    shutil.make_archive(str(bundle), "zip", root_dir=output.parent, base_dir=output.name)
    print(f"Web playtest ready: {bundle}.zip")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
import json, shlex, subprocess
from pathlib import Path

state = Path.home() / ".local/state/hypr-session.json"
if not state.exists():
    raise SystemExit(0)

try:
    saved = json.loads(state.read_text())
except Exception:
    raise SystemExit(0)

def lua_escape(value):
    return value.replace("\\", "\\\\").replace('"', '\\"')

for entry in saved:
    command = entry.get("command") or []
    workspace = entry.get("workspace")

    if not command or not workspace or workspace < 1:
        continue

    shell_command = " ".join(shlex.quote(part) for part in command)
    expression = (
        f'hl.dsp.exec_cmd("{lua_escape(shell_command)}", '
        f'{{workspace = {workspace}}})'
    )

    subprocess.run(["hyprctl", "dispatch", expression], check=False)

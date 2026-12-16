#!/usr/bin/env python3
import json, os, subprocess
from pathlib import Path

state = Path.home() / ".local/state/hypr-session.json"
state.parent.mkdir(parents=True, exist_ok=True)

try:
    clients = json.loads(subprocess.check_output(["hyprctl", "clients", "-j"], text=True))
except Exception:
    raise SystemExit(0)

entries = []
seen = set()
skip = {"wofi", "hyprlock", "hyprsession", "wlogout"}

for client in clients:
    pid = client.get("pid")
    workspace = client.get("workspace", {})
    workspace_id = workspace.get("id")
    window_class = (client.get("class") or "").lower()
    title = client.get("title") or ""

    if not pid or workspace_id is None or workspace_id < 1:
        continue
    if window_class in skip:
        continue

    try:
        raw = Path(f"/proc/{pid}/cmdline").read_bytes().decode(errors="replace")
    except Exception:
        continue

    command = [part for part in raw.split("\x00") if part]
    if not command:
        continue

    key = (window_class, tuple(command))
    if key in seen:
        continue
    seen.add(key)

    entries.append({
        "workspace": workspace_id,
        "class": client.get("class") or "",
        "title": title,
        "command": command,
    })

tmp = state.with_suffix(".tmp")
tmp.write_text(json.dumps(entries, indent=2))
tmp.replace(state)

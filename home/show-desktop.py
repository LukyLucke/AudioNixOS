#!/usr/bin/env python3
import json, subprocess
from pathlib import Path

STATE = Path.home() / ".cache/hypr-show-desktop.json"

def hyprctl_json(*args):
    return json.loads(subprocess.check_output(["hyprctl", "-j", *args], text=True))

def lua_eval(expression):
    subprocess.run(["hyprctl", "eval", expression], check=False)

def workspace_id(client):
    ws = client.get("workspace", {})
    return ws.get("id", client.get("workspaceId"))

def workspace_name(client):
    return client.get("workspace", {}).get("name", "")

active = hyprctl_json("activeworkspace")
active_id = active.get("id")
active_name = active.get("name", "")

clients = hyprctl_json("clients")
normal = [
    c for c in clients
    if not c.get("pinned", False)
    and (
        workspace_id(c) == active_id
        or workspace_name(c) == active_name
    )
    and not str(workspace_name(c)).startswith("special")
]

state = {}
if STATE.exists():
    try:
        state = json.loads(STATE.read_text())
    except Exception:
        state = {}

hidden = state.get("hidden", {})

if hidden:
    for address, original_ws in hidden.items():
        lua_eval(
            "hl.dispatch(hl.dsp.window.move({ "
            f"window = 'address:{address}', "
            f"workspace = '{original_ws}', "
            "follow = false }))"
        )
    STATE.unlink(missing_ok=True)
else:
    hidden = {}
    for client in normal:
        address = client["address"]
        hidden[address] = active_id
        lua_eval(
            "hl.dispatch(hl.dsp.window.move({ "
            f"window = 'address:{address}', "
            "workspace = 'special:hidden', "
            "follow = false }))"
        )
    STATE.write_text(json.dumps({"hidden": hidden}))

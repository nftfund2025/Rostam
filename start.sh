#!/bin/sh
# Godot relay server on an internal port, and the public front door (proxy.py) on $PORT
export GODOT_PORT="${GODOT_PORT:-9000}"
godot --headless --path /app &
exec python3 /app/proxy.py

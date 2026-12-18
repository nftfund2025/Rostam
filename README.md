# Rostam server

WebSocket relay server for the Rostam game (Godot 4.7, headless), behind a small Python front door.

- `proxy.py` listens on `$PORT` (set by Render). It answers plain HTTP health checks with `200 ok` and passes WebSocket connections to Godot.
- `server.gd` (Godot) listens on `GODOT_PORT` (default 9000) on the inside only.
- `start.sh` starts both.
- Deploy on Render: Web Service, runtime Docker, Dockerfile `./Dockerfile`, plan Free.

# Rostam server

WebSocket relay server for the Rostam game (Godot 4.7, headless).

- Port: from the `PORT` environment variable (Render sets it), default 8080.
- Protocol: Godot high-level multiplayer over WebSocket.
- Run locally: `godot --headless --path .`
- Deploy on Render: Web Service, runtime Docker, Dockerfile path `./Dockerfile`, plan Free.

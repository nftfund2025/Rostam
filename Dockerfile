FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends wget unzip ca-certificates libfontconfig1 \
 && rm -rf /var/lib/apt/lists/*

# Godot 4.7 headless (no display needed on a server)
RUN wget -q https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_linux.x86_64.zip -O /tmp/godot.zip \
 && unzip -q /tmp/godot.zip -d /opt \
 && mv /opt/Godot_v4.7-stable_linux.x86_64 /usr/local/bin/godot \
 && chmod +x /usr/local/bin/godot \
 && rm /tmp/godot.zip

WORKDIR /app
COPY . .

# Render sets PORT; the server listens on it
ENV PORT=8080
CMD ["godot", "--headless", "--path", "/app"]

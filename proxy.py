# Front door for Render: answers plain HTTP health checks, and passes WebSocket connections to the Godot server.
import asyncio
import os

PORT = int(os.environ.get("PORT", "8080"))
GODOT_PORT = int(os.environ.get("GODOT_PORT", "9000"))
HEALTH = b"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok"


async def pipe(reader, writer):
    try:
        while True:
            data = await reader.read(65536)
            if not data:
                break
            writer.write(data)
            await writer.drain()
    except (ConnectionError, asyncio.CancelledError):
        pass
    finally:
        try:
            writer.close()
        except Exception:
            pass


async def handle(client_reader, client_writer):
    try:
        head = await asyncio.wait_for(client_reader.readuntil(b"\r\n\r\n"), timeout=10)
    except Exception:
        client_writer.close()
        return
    if b"upgrade: websocket" in head.lower():
        try:
            g_reader, g_writer = await asyncio.open_connection("127.0.0.1", GODOT_PORT)
        except Exception:
            client_writer.write(b"HTTP/1.1 503 Service Unavailable\r\nConnection: close\r\n\r\n")
            await client_writer.drain()
            client_writer.close()
            return
        g_writer.write(head)
        await g_writer.drain()
        await asyncio.gather(pipe(client_reader, g_writer), pipe(g_reader, client_writer))
    else:
        client_writer.write(HEALTH)
        await client_writer.drain()
        client_writer.close()


async def main():
    server = await asyncio.start_server(handle, "0.0.0.0", PORT)
    print(f"proxy listening on {PORT}, godot on {GODOT_PORT}", flush=True)
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main())

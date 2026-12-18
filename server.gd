extends Node

# Relay server for Rostam: clients connect over WebSocket, send their state to the server,
# and the server forwards it to every other client.

# Godot listens on an internal port; proxy.py (on $PORT) answers HTTP health checks and forwards WebSocket traffic here
const DEFAULT_PORT := 9000

var peer := WebSocketMultiplayerPeer.new()

func _ready() -> void:
	var port := DEFAULT_PORT
	var env_port := OS.get_environment("GODOT_PORT")
	if env_port != "":
		port = int(env_port)
	var err := peer.create_server(port)
	if err != OK:
		push_error("could not start server on port %d (error %d)" % [port, err])
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(func(id: int): print("peer connected: ", id))
	multiplayer.peer_disconnected.connect(func(id: int): print("peer disconnected: ", id))
	print("Rostam server listening on port ", port)

# a client sends its state (position, facing, animation, ...) to the server
@rpc("any_peer", "unreliable")
func send_state(state: Dictionary) -> void:
	var sender := multiplayer.get_remote_sender_id()
	for id in multiplayer.get_peers():
		if id != sender:
			apply_state.rpc_id(id, sender, state)

# the server forwards a client's state to the other clients
@rpc("authority", "unreliable")
func apply_state(from_id: int, state: Dictionary) -> void:
	pass

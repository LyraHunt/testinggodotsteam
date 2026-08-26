class_name MultiplayerControl extends Node

@export var player_scene: PackedScene

@onready var player_container: Node = $PlayerContainer
@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

var players: Dictionary[int, Player]

func _ready() -> void:
	multiplayer_spawner.add_spawnable_scene(player_scene.resource_path)


func start_multi() -> void:
	# Only the server should manage spawning. The MultiplayerSpawner node will replicate to other peers.
	if multiplayer.is_server():
		# If we are the server, we can spawn a player for ourselves.
		print("we are the server!")
		_spawn_player(1)
	else:
		print("load player")
		# Let the server (peer ID = 1) know that we are ready to play the game.
		player_is_ready.rpc_id(1)
	
	# Only the server handles removing players.
	# The MultiplayerSynchronizer will remove the player from all other peers automatically.
	multiplayer.peer_disconnected.connect(_remove_player)

@rpc("any_peer", "call_local", "reliable")
func player_is_ready() -> void:
	# Get the peer ID of the sender of the RPC.
	var sender_id: int = multiplayer.get_remote_sender_id()
	# Spawn a player for the sender.
	_spawn_player(sender_id)

func _spawn_player(id: int) -> void:
	if players.has(id):
		print("player already exists - ", id)
		return
	print("spawning player - ", id)
	var player: Player = player_scene.instantiate()
	# The MultiplayerSpawner relies on node names to sync correctly across peers.
	# We will also use this to set the authority later.
	player.set_multiplayer_authority(id)
	
	players.set(id, player)
	player.name = str(id)
	
	player_container.add_child(player)
	player.global_position = Vector2(400, 400)

func _remove_player(id: int) -> void:
	print("player disconnected - ", id)
	# If the peer still has a player instance.
	if player_container.has_node(str(id)):
		# Remove that player instance.
		player_container.get_node(str(id)).queue_free()
		players.erase(id)

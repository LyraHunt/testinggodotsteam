extends Node2D

var lobby_id: int = 0
var peer: SteamMultiplayerPeer
var is_host: bool = false

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var host_button: Button = get_node("CanvasLayer/VBoxContainer/HostButton")
@onready var invite_button: Button = get_node("CanvasLayer/VBoxContainer/InviteButton")
@onready var join_button: Button = get_node("CanvasLayer/VBoxContainer/HBoxContainer/JoinButton")
@onready var id_prompt: LineEdit = get_node("CanvasLayer/VBoxContainer/HBoxContainer/IDPrompt")
@onready var clipboard_button: Button = get_node("CanvasLayer/VBoxContainer/ClipboardButton")
@onready var multiplayer_control: MultiplayerControl = $MultiplayerControl

@onready var status_label: RichTextLabel = get_node("CanvasLayer/ScrollContainer/StatusLabel")

func _ready() -> void:
	var steam_init: bool = Steam.steamInit(480, true)
	print("Steam initialized: ", steam_init)
	log_to_status("Steam initialized: ", steam_init)
	Steam.initRelayNetworkAccess()
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)
	
	multiplayer.connected_to_server.connect(_on_connected_to_server)

func host_lobby() -> void:
	print("hosting")
	Steam.createLobby(Steam.LOBBY_TYPE_FRIENDS_ONLY, 4)
	is_host = true
	host_button.disabled = true
	clipboard_button.disabled = false

func join_lobby(passed_lobby_id: int) -> void:
	Steam.joinLobby(passed_lobby_id)

func _on_lobby_joined(passed_lobby_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if response != Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:
		print("lobby join failure, ChatRoomEnterResponse: ", response)
		return
	
	lobby_id = passed_lobby_id
	var id: int = Steam.getLobbyOwner(passed_lobby_id)
	# only create a client if this player is not the host
	if id != Steam.getSteamID():
		peer = SteamMultiplayerPeer.new()
		var server_steam_id: int = Steam.getLobbyOwner(passed_lobby_id)
		peer.create_client(server_steam_id, 0)
		peer.server_relay = true
		multiplayer.set_multiplayer_peer(peer)
		
		print("Lobby joined, lobby id: ", lobby_id)
		log_to_status("Lobby joined, lobby id: ", lobby_id)

func _on_lobby_created(connect_status: Steam.Result, passed_lobby_id: int) -> void:
	if connect_status != Steam.Result.RESULT_OK:
		print("lobby creation failure, connection: ", connect_status)
		return
		
	lobby_id = passed_lobby_id
	
	peer = SteamMultiplayerPeer.new()
	peer.create_host(0)
	peer.server_relay = true
	
	multiplayer.set_multiplayer_peer(peer)
	
	#invite_button.disabled = false
	
	print("Lobby created, lobby id: ", lobby_id)
	log_to_status("Lobby created, lobby id: ", lobby_id)
	multiplayer_control.start_multi()

func _on_connected_to_server() -> void:
	multiplayer_control.start_multi()

func _on_host_button_button_down() -> void:
	host_lobby()


func _on_id_prompt_text_changed(new_text: String) -> void:
	join_button.disabled = new_text.is_empty()


func _on_join_button_button_down() -> void:
	join_lobby(id_prompt.text.to_int())


func _on_invite_button_button_down() -> void:
	Steam.activateGameOverlayInviteDialog(lobby_id)


func log_to_status(...args) -> void:
	status_label.text += "[br]"
	for arg in args:
		status_label.text += str(arg)


func _on_clipboard_button_button_down() -> void:
	DisplayServer.clipboard_set(str(lobby_id))

func _process(_delta: float) -> void:
	for player: Player in multiplayer_control.players.values():
		if player.name_label:
			var camera: Camera2D = get_tree().get_first_node_in_group("camera")
			if camera:
				player.name_label.global_position = (player.global_position) - camera.global_position + Vector2(1152 / 2.0, 648 / 2.0)
			else:
				player.name_label.global_position = (player.global_position) + Vector2(1152 / 2.0, 648 / 2.0)
			#player.name_label.global_position = Vector2(960, 540)
			
			if player.is_multiplayer_authority():
				player.name_label.text = "YOU"
			else:
				player.name_label.text = "NOT YOU"
		else:
			var new_label: RichTextLabel = RichTextLabel.new()
			new_label.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
			new_label.custom_minimum_size = Vector2(100, 50)
			canvas_layer.add_child(new_label)
			new_label.text = "UNSET"
			player.name_label = new_label

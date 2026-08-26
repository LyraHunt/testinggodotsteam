class_name Player extends CharacterBody2D

@onready var movement_component: MovementComponent = get_node("MovementComponent")
@onready var sprite: Sprite2D = $Sprite2D

var is_you: bool = false
var name_label: RichTextLabel

var camera: Camera2D

func _enter_tree() -> void:
	set_multiplayer_authority(int(name))

func _ready() -> void:
	pass
	#if is_multiplayer_authority():
	#	start_as_you()
	#else:
	#	start_as_not_you()

func start_as_you() -> void:
	is_you = true

func start_as_not_you() -> void:
	is_you = false

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	if not camera:
		camera = Camera2D.new()
		add_child(camera)
		camera.add_to_group("camera")
	
	_handle_movement_input()
	move_and_slide()

func _handle_movement_input() -> void:
	var x_direction: float = Input.get_axis("move_left_key", "move_right_key")
	var y_direction: float = Input.get_axis("move_down_key", "move_up_key")
	var movement_input: Vector2 = Vector2(x_direction, y_direction)
	
	if GameLogic.state != GameLogic.State.EXPLORING:
		movement_input = Vector2.ZERO
	
	if movement_input.length() > 0:
		movement_input = movement_input.normalized()
		
		movement_input.y *= 0.8
		
		if movement_component:
			movement_component.motion_input = movement_input
	
	elif movement_component:
		movement_component.motion_input = Vector2.ZERO

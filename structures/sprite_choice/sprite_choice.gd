extends Node2D

@onready var proximity_interaction_component: ProximityInteractionComponent = $ProximityInteractionComponent
@onready var sprite: Sprite2D = $Sprite2D

@export var sprite_id: int = 0

func _on_proximity_interaction_component_selection_update(selected: bool) -> void:
	if selected:
		var colliding_areas: Array[Area2D] = proximity_interaction_component.get_overlapping_areas()
		for area: Area2D in colliding_areas:
			if area is ProximityInteractorComponent:
				var proximity_interactor_component: ProximityInteractorComponent = area as ProximityInteractorComponent
				if proximity_interactor_component.target_character_body is Player:
					var player: Player = (proximity_interactor_component.target_character_body as Player)
					#player.sprite.texture = sprite.texture
					player.change_sprite.rpc(1)
					#player.sprite.scale = sprite.scale

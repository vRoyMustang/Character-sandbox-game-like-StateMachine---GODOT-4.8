extends PlayerBaseState

#---------------------------------------------------------------------------------------------------

func enter() -> void:
	print("ENTRANDO AL MOVE STATE")

#---------------------------------------------------------------------------------------------------

func on_process(_delta: float) -> void:
	player_node.play_body(&"walk")

#---------------------------------------------------------------------------------------------------

func on_physics_process(_delta: float) -> void:
	player_node.velocity = player_node.move_direction * player_node.stats.move_speed
	player_node.move_and_slide()
	
	
	if player_node.move_direction == Vector2.ZERO:
		state_machine.change_to(PlayerStates.IdleState)

#---------------------------------------------------------------------------------------------------

func on_handle_input(_event: InputEvent) -> void:
	pass

#---------------------------------------------------------------------------------------------------

func exit() -> void:
	pass

#---------------------------------------------------------------------------------------------------

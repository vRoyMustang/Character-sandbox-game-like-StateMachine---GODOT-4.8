extends PlayerBaseState

#---------------------------------------------------------------------------------------------------

func enter() -> void:
	print("ENTRANDO AL IDLE STATE")
	player_node.velocity = Vector2.ZERO

#---------------------------------------------------------------------------------------------------

func on_process(_delta: float) -> void:
	player_node.play_body(&"idle")

#---------------------------------------------------------------------------------------------------

func on_physics_process(_delta: float) -> void:
	if player_node.move_direction != Vector2.ZERO:
		state_machine.change_to(PlayerStates.MoveState)

#---------------------------------------------------------------------------------------------------

func on_handle_input(_event: InputEvent) -> void:
	pass

#---------------------------------------------------------------------------------------------------

func exit() -> void:
	pass

#---------------------------------------------------------------------------------------------------

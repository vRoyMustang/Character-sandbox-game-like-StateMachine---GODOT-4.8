class_name StateBase       # CLASE BASE PARA LOS ESTADOS
extends Node

var controlled_node: Node
var state_machine: StateMachine 

func enter() -> void:
	pass

func on_process(_delta: float) -> void:
	pass

func on_physics_process(_delta: float) -> void:
	pass

func on_handle_input(_event: InputEvent) -> void:
	pass

func exit() -> void:
	pass

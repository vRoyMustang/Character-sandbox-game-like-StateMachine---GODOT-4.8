class_name Player
extends CharacterBody2D

## @onready Variables
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@export var stats: PlayerStats

var move_direction: Vector2i
var mouse_direction: Vector2

## Direccion (redondeada a -1, 0 o 1) -> animacion. Usa tus constantes de PlayerAnimations tal cual.
var _idle_anims: Dictionary = {
	Vector2i(0, -1): PlayerAnimations.IdleUp,
	Vector2i(0, 1): PlayerAnimations.IdleDown,
	Vector2i(-1, 0): PlayerAnimations.IdleLeft,
	Vector2i(1, 0): PlayerAnimations.IdleRight,
}

var _move_anims: Dictionary = {
	Vector2i(0, -1): PlayerAnimations.MoveUp,
	Vector2i(0, 1): PlayerAnimations.MoveDown,
	Vector2i(-1, 0): PlayerAnimations.MoveLeft,
	Vector2i(1, 0): PlayerAnimations.MoveRight,
}

#---------------------------------------------------------------------------------------------------

func _ready() -> void:
	stats.setup_stats()


func _process(delta: float) -> void:
	get_mouse_input()
	get_move_input()
	
	print("MOUSE_POSITION: ", get_mouse_input())

#---------------------------------------------------------------------------------------------------

## Actualiza en que direccion miramos dependiendo de hacia donde apuntamos el mouse
func get_mouse_input() -> Vector2:
	mouse_direction = (get_global_mouse_position() - global_position).normalized()
	return mouse_direction


func get_move_input() -> Vector2:
	move_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return move_direction


func play_anim(anim: StringName) -> void:
	anim_player.play(anim)


func get_idle_anim() -> StringName:
	return _idle_anims[Vector2i(get_mouse_input().round())]


func get_move_anim() -> StringName:
	return _move_anims[Vector2i(get_mouse_input().round())]

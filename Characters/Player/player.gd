class_name Player
extends CharacterBody2D

## @onready Variables
@onready var anim_player: AnimatedSprite2D = $CharacterAnim
@onready var anim_weapon: AnimationPlayer = $WeaponAnim
@export var stats: PlayerStats

var facing_direction: Vector2i = Vector2i.DOWN
var mouse_direction: Vector2 = Vector2.DOWN
var move_direction: Vector2 = Vector2.ZERO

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
	pass


func _physics_process(delta: float) -> void:
	_update_input()


#---------------------------------------------------------------------------------------------------


func get_facing_direction(mouse_dir: Vector2) -> Vector2i:
	if abs(mouse_dir.x) >= abs(mouse_dir.y):
		if mouse_dir.x > 0:
			facing_direction = Vector2i.RIGHT
		else:
			facing_direction = Vector2i.LEFT
	else:
		if mouse_dir.y > 0:
			facing_direction = Vector2i.DOWN
		else:
			facing_direction = Vector2i.UP
	return facing_direction


func get_mouse_input() -> Vector2:
	mouse_direction = (get_global_mouse_position() - global_position).normalized()
	return mouse_direction.round()


func get_move_input() -> Vector2:
	move_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return move_direction.round()


func _update_input() -> void:
	get_move_input()
	get_mouse_input()


func play_anim(anim: StringName) -> void:
	anim_player.play(anim)


func get_idle_anim() -> StringName:
	return _idle_anims[Vector2i(get_facing_direction(get_mouse_input()))]


func get_move_anim() -> StringName:
	return _move_anims[Vector2i(get_facing_direction(get_move_input()))]

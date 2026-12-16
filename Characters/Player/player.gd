class_name Player
extends CharacterBody2D

## @onready Variables
@onready var anim_player: AnimatedSprite2D = $CharacterAnim
@onready var anim_weapon: AnimationPlayer = $WeaponAnim
@export var stats: PlayerStats

var facing_direction: Vector2i = Vector2i.DOWN
var mouse_direction: Vector2 = Vector2.DOWN
var move_direction: Vector2 = Vector2.DOWN

var umbral_mouse: int = 5
var action_mode: bool = false

var _idle_anims: Dictionary = {
	Vector2i(0, -1): PlayerAnimations.IdleUp,
	Vector2i(0, 1): PlayerAnimations.IdleDown,
	Vector2i(-1, 0): PlayerAnimations.IdleLeft,
	Vector2i(1, 0): PlayerAnimations.IdleRight,
}

var _walk_anims: Dictionary = {
	Vector2i(0, -1): PlayerAnimations.WalkUp,
	Vector2i(0, 1): PlayerAnimations.WalkDown,
	Vector2i(-1, 0): PlayerAnimations.WalkLeft,
	Vector2i(1, 0): PlayerAnimations.WalkRight,
}


#---------------------------------------------------------------------------------------------------


func _ready() -> void:
	stats.setup_stats()


func _physics_process(_delta: float) -> void:
	_update_input()


#---------------------------------------------------------------------------------------------------


func get_facing_direction(move_dir: Vector2) -> Vector2i:
	if abs(move_dir.x) >= abs(move_direction.y):
		if move_dir.x > 0:
			facing_direction = Vector2i.RIGHT
		elif move_dir.x < 0:
			facing_direction = Vector2i.LEFT
	else:
		if move_dir.y > 0:
			facing_direction = Vector2i.DOWN
		elif move_dir.y < 0:
			facing_direction = Vector2i.UP
	return facing_direction	


func get_mouse_input() -> Vector2:
	mouse_direction = (get_global_mouse_position() - global_position).normalized()
	return mouse_direction


func get_move_input() -> Vector2:
	move_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return move_direction


func _update_input() -> void:
	get_move_input()
	get_mouse_input()
	
	if move_direction != Vector2.ZERO:
		facing_direction = move_direction


func play_body(kind: StringName) -> void:
	var table: Dictionary = {}
	var anim: StringName
	var flip := false

	if action_mode:
		if kind == &"walk":
			anim = PlayerAnimations.WalkSide 
		else:
			anim = PlayerAnimations.UseSide
		
		# flip = aim_side < 0
	else:
		if kind == &"walk":
			table = _walk_anims 
			anim = table[facing_direction]
		else:
			table = _idle_anims
			anim = table[facing_direction]
	
	anim_player.flip_h = flip
	
	if anim_player.animation == anim and anim_player.is_playing():
		return
	
	# Si cambiamos entre use_side y walk_side a mitad de una acción,
	# seguimos en el mismo frame para que no se note un salto.
	var keep_frame := _same_length_side_anims(anim_player.animation, anim)
	var old_frame := anim_player.frame
	var old_progress := anim_player.frame_progress

	anim_player.play(anim)
	
	if keep_frame:
		anim_player.set_frame_and_progress(old_frame, old_progress)


func _same_length_side_anims(a: StringName, b: StringName) -> bool:
	var side := [PlayerAnimations.UseSide, PlayerAnimations.WalkSide]
	if not (a in side and b in side):
		return false
	var frames := anim_player.sprite_frames
	return frames.get_frame_count(a) == frames.get_frame_count(b)

class_name PlayerStats
extends Resource

# PLAYER BASIC STATS VARIABLES
var actual_health: int
var max_health: int = 10

var actual_stm: int
var max_stm: int = 5

var actual_armour: float
var max_armour: float = 0

var move_speed: float = 60.0 # NO ESTOY SEGURO SI HACERLO UN CONST O UN VAR (BOTAS DE VELOCIDAD?)

#---------------------------------------------------------------------------------------------------

# PLAYER SPECIAL FUNCS
func setup_stats() -> void:
	actual_health = max_health
	actual_stm = max_stm
	actual_armour = max_armour

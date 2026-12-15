extends Node

@export var world_seed: int = 12345
@export var noise_frequency: float = 0.05
@export var map_size: int = 600

@export var show_walls: bool = false
@export var wall_threshold: float = 0.0

@onready var preview: TextureRect = $TextureRect

func _ready() -> void:
	var generator = MapGenerator.new(world_seed)
	var noise = generator.create_noise("walls", noise_frequency)
	var image = noise.get_image(map_size, map_size)
	
	if show_walls:
		image = build_wall_image(noise)
	else:
		image = noise.get_image(map_size, map_size)
	
	preview.texture = ImageTexture.create_from_image(image)


func build_wall_image(noise: FastNoiseLite) -> Image:
	var image = Image.create(map_size, map_size, false, Image.FORMAT_L8)
	
	for row in map_size:
		for column in map_size:
			var value = noise.get_noise_2d(column, row)
			var shade = 1.0 if value > wall_threshold else 0.0
			image.set_pixel(column, row, Color(shade, shade, shade))
	
	return image

























#

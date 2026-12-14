class_name MapGenerator
extends RefCounted

#region - MAPGENERATOR VARIABLES--------------------------------------------------------------------

const MAX_BIOME_ATTEMPTS := 10 # NUMERO DE INTENTOS MAXIMOS PARA COLOCAR UN BIOME DENTRO DEL MAPA

var world_seed: int
var config: MapConfig

var warp_noise_x: FastNoiseLite
var warp_noise_y: FastNoiseLite
var warp_strengh: float = 0.0

#endregion -----------------------------------------------------------------------------------------



#region - MAPGENERATOR FUNCS------------------------------------------------------------------------

func _init(initial_seed: int, initial_config: MapConfig = null) -> void:
	world_seed = initial_seed
	config = initial_config


func derive_seed(label: String)  -> int:
	return hash(str(world_seed) + ":" + label) & 0x7FFFFFFF
# hash - CONVIERTE NUESTRA CADENA DE TEXTO EN UN NUMERO
# - PERFECTO PARA GENERAR BIOMAS CON ETIQUETAS
# 0x7FFFFFFF - DEJA LOS 31 BITS BAJOS DEL NUMERO. 
# - ESTO EVITA SEMILLAS NEGATIVAS O DEMASIDO LARGAS


func create_rng(label: String) -> RandomNumberGenerator:
	var rng = RandomNumberGenerator.new()
	rng.seed = derive_seed(label)
	return rng


func create_noise(label: String, frequency: float) -> FastNoiseLite:
	var noise = FastNoiseLite.new()
	noise.seed = derive_seed(label)
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = frequency
	return noise
	


func generate(width: int, height: int) -> MapData:
	var data = MapData.new(width, height, world_seed)
	
	if config != null:
		generate_biomes(data)
		
	# The steps will be added here, one by one:
	# biomes, locations, terrain, stamping, ores, decoration
	
	return data


func generate_biomes(data: MapData) -> bool:
	for attempt in MAX_BIOME_ATTEMPTS:
		data.region_centers.clear()
		data.region_centers.clear()
		
		if place_regions(data, attempt):
			assign_biomes(data)
			return true
	
	push_error("NO SE PUDO SPAWMEAR EL BIOMA. CHECAR LAS CONFIGURACIONES DEL BIOMA")
	return false


func get_region_count(data: MapData, biome: BiomeData) -> int:
	var cell_count = data.width * data.height
	return maxi(1, roundi(biome.density * cell_count / 100000.0))
# La densidad se multiplica por el tamano del mapa en unidades de 100 000 casillas
# maxi(1, ...) garantiza al menos una region
# En 900x900: Dirt Fields da 1.5 × 8.1 = 12, Desert y Tundra dan 10 cada una.Con el spawn, son 33 regiones


func pick_random_point(data: MapData, rng: RandomNumberGenerator) -> Vector2i:
	var margin = int(config.edge_margin * data.get_reference_distance())
	return Vector2i(
		rng.randi_range(margin, data.width - 1 - margin),
		rng.randi_range(margin, data.height - 1 - margin)
	)
# Elige una columna y una fila al azar, dejando libre el margen del borde
# Recibe el rng como parametro porque el azar lo controla quien llama


func is_valid_region_point(data: MapData, point: Vector2i, biome: BiomeData) -> bool:
	var distance = data.get_normalized_distance(point)
	if distance < biome.min_distance or distance > biome.max_distance:
		return false
	
	var min_separtion = config.min_region_separation * data.get_reference_distance()
	for other_center in data.region_centers:
		if (point - other_center).length() < min_separtion:
			return false
	return true
# Un punto es valido si cae en el rango de distancia de su bioma y no esta demasiado cerca de otra flag
# El spawn cuenta como flag, porque ya esta en la lista cuando se colocan las otras


func try_add_region(data: MapData, rng: RandomNumberGenerator, biome: BiomeData, biome_index: int) -> bool:
	for try_number in config.max_placement_attempts:
		var point = pick_random_point(data, rng)
		
		if is_valid_region_point(data, point, biome):
			data.region_centers.append(point)
			data.region_biomes.append(biome_index)
			return true
	return false
# Es el ciclo de siempre: proponer, validar y reintentar 
# El tope (200 por defecto) evita un bucle infinito si las reglas son imposibles. Si lo agota da false


func place_regions(data: MapData, attempt: int) -> bool:
	var rng = create_rng("biomes" + str(attempt))
	
	data.region_centers.append(data.get_center())
	data.region_biomes.append(0) # REGION 0 SIEMPRE ES EL BIOMA PARA SPAWMEAR, EN EL CENTRO DEL MUNDO
	
	var all_biomes = config.get_all_biomes()
	
	for biome_index in range(1, all_biomes.size()):
		var biome = all_biomes[biome_index]
		
		for i in get_region_count(data, biome):
			if not try_add_region(data, rng, biome, biome_index):
				push_warning("NO SE PUDO PONER LA REGION %d DE %s" % [i, biome.biome_name])
				return false
		
	return true


func prepare_biome_samping(data: MapData) -> PackedVector2Array:
	warp_noise_x = create_noise("biome_warp_x", config.border_warp_frequency)
	warp_noise_y = create_noise("biome_warp_y", config.border_warp_frequency)
	warp_strengh = config.border_warp_amount * data.get_reference_distance()
	
	var centers = PackedVector2Array()
	for center in data.region_centers:
		centers.append(Vector2(center))
	return centers
# Desplazar un punto. Sin esto, los bordes entre regiones salen como líneas rectas. 
# La solución es mover cada casilla con ruido antes de buscar su bandera


func warp_point(point: Vector2) -> Vector2:
	if warp_strengh <= 0:
		return point
	
	var offset = Vector2(
		warp_noise_x.get_noise_2d(point.x, point.y),
		warp_noise_y.get_noise_2d(point.x, point.y)
	)
	
	return point + offset * warp_strengh
# Se usan dos ruidos, uno para el desplazamiento horizontal y otro para el vertical
# con etiquetas distintas para que no sean iguales. warp_strength es el desplazamiento 
# maximo en casillas (22 en 900x900). Como el ruido es suave, los bordes se ondulan sin romperse


func find_nearest_region(centers: PackedVector2Array, point: Vector2) -> int:
	var best_region = 0
	var best_distance = INF  # Infinito para que cualquier distancia real sea menor al empezar
	
	for region in centers.size():
		var distance = point.distance_squared_to(centers[region])
		
		if distance < best_distance:
			best_distance = distance
			best_region = region
		
	return best_region
# Recorre todas las flags y se queda con la mas cercana. 
# Usa la distancia al cuadrado, que da el mismo ganador sin calcular raices cuadradas


func assign_biomes(data: MapData) -> void:
	var centers = prepare_biome_samping(data)
	
	for row in data.height:
		for column in data.width:
			var point = warp_point(Vector2(column, row))
			var region = find_nearest_region(centers, point)
			
			data.biome_grid.set_value(column, row, data.region_biomes[region])
# Para cada casilla: se desplaza, se busca su bandera y se guarda el numero del bioma de esa region
#endregion -----------------------------------------------------------------------------------------
















	
	
	
	#

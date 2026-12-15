extends Node

func check(condition: bool, description: String):
	if condition:
		print("OK     - ", description)
	else:
		print("FAILED - ", description)


func test_seed_derivation():
	var generator = MapGenerator.new(12345)
	var other_generator = MapGenerator.new(999)
	
	check(generator.derive_seed("biomes") == generator.derive_seed("biomes"),
		"the same label always gives the same seed")
		
	check(generator.derive_seed("biomes") != generator.derive_seed("locations"),
		"different labels give different seeds")
		
	check(generator.derive_seed("biomes") != other_generator.derive_seed("biomes"),
		"different world seeds give different seeds for the same label")
		
	check(generator.derive_seed("biomes") >= 0,
		"derived seeds are never negative")


func take_five(rng: RandomNumberGenerator) -> Array:
	var numbers = []
	
	for i in 5:
		numbers.append(rng.randi_range(0,1000))
	
	return numbers


func test_rng():
	var generator_a = MapGenerator.new(12345)
	var generator_b = MapGenerator.new(12345)
	
	var sequence_a = take_five(generator_a.create_rng("biomes"))
	var sequence_b = take_five(generator_b.create_rng("biomes"))
	var sequence_c = take_five(generator_a.create_rng("locations"))
	
	check(sequence_a == sequence_b, "MISMA SEMILLA == MISMO MUNDO/SEQUENCIA")
	check(sequence_a != sequence_c, "DIFERENTE LABEL == DIFERENTE SEQUENCIA")


func test_rng_independence():
	var generator = MapGenerator.new(12345)
	
	var first_run = generator.create_rng("biomes").randi()
	
	var busy_rng = generator.create_rng("locations")
	
	for i in 1000:
		busy_rng.randi()
	
	var second_run = generator.create_rng("biomes").randi()
	
	check(first_run == second_run, "USAR UN RNG NO AFECTA AL OTRO")


func test_noise():
	var generator = MapGenerator.new(12345)
	var noise_a = generator.create_noise("walls", 0.05)
	var noise_b = generator.create_noise("walls", 0.05)
	var noise_other = generator.create_noise("ore", 0.05)
	
	var same_count = 0
	var different_count = 0
	
	for i in 10:
		var column = i * 37
		var row = i * 91
		
		if noise_a.get_noise_2d(column, row) == noise_b.get_noise_2d(column, row):
			same_count += 1
		
		if noise_a.get_noise_2d(column, row) != noise_other.get_noise_2d(column, row):
			different_count += 1
	
	check(same_count == 10, "the same label gives identical noise")
	check(different_count >= 8, "a different label gives different noise")
	
	var value = noise_a.get_noise_2d(100, 100)
	var neighbor = noise_a.get_noise_2d(101, 100)
	check(abs(value - neighbor) < 0.3, "neighboring cells give similar values")


func test_generate():
	var data = MapGenerator.new(12345).generate(900, 900)
	check(data.width == 900 and data.height == 900, "generate() uses the requested size")
	check(data.world_seed == 12345, "the seed is stored in the map data")
	
	var small_data = MapGenerator.new(1).generate(300, 200)
	check(small_data.ground_grid.cells.size() == 60000, "a non-square map has the right number of cells")
	check(small_data.get_center() == Vector2i(150, 100), "the center adapts to a non-square size")


func make_biome(biome_name: String, level: int, min_distance: float, max_distance: float, density: float) -> BiomeData:
	var biome = BiomeData.new()
	biome.biome_name = biome_name
	biome.level = level
	biome.min_distance = min_distance
	biome.max_distance = max_distance
	biome.density = density
	return biome


func make_test_config() -> MapConfig:
	var config = MapConfig.new()
	config.spawn_biome = make_biome("Meadow", 0, 0.0, 0.0, 0.0)
	config.biomes.append(make_biome("Dirt Fields", 1, 0.25, 0.60, 1.5))
	config.biomes.append(make_biome("Desert", 2, 0.45, 0.85, 1.2))
	config.biomes.append(make_biome("Tundra", 3, 0.70, 1.0, 1.2))
	return config


func test_default_size():
	var config = MapConfig.new()
	check(config.map_width == 900 and config.map_height == 900, "the default world size is 900x900")


func test_distance_helpers():
	var data = MapData.new(900, 900, 1)
	check(is_equal_approx(data.get_reference_distance(), 450.0), "the reference distance is half of the smaller side")
	check(is_equal_approx(data.get_normalized_distance(Vector2i(450, 450)), 0.0), "the center is at distance 0")
	check(is_equal_approx(data.get_normalized_distance(Vector2i(900, 450)), 1.0), "the middle of the edge is at distance 1")
	
	var wide_data = MapData.new(900, 400, 1)
	check(is_equal_approx(wide_data.get_reference_distance(), 200.0), "a wide map uses its smaller side")


func test_region_placement():
	var config = make_test_config()
	var generator = MapGenerator.new(12345, config)
	var data = MapData.new(900, 900, 12345)

	check(generator.place_regions(data, 0), "all regions are placed")
	check(data.region_centers[0] == Vector2i(450, 450), "region 0 is the spawn, at the center")
	check(data.region_biomes[0] == 0, "region 0 uses the spawn biome")
	check(data.region_centers.size() == 33, "a 900x900 map has 1 + 12 + 10 + 10 regions")

	var all_biomes = config.get_all_biomes()
	var min_separation = config.min_region_separation * data.get_reference_distance()
	var ranges_ok = true
	var separation_ok = true

	for i in data.region_centers.size():
		if i > 0:
			var biome = all_biomes[data.region_biomes[i]]
			var distance = data.get_normalized_distance(data.region_centers[i])
			
			if distance < biome.min_distance or distance > biome.max_distance:
				ranges_ok = false
			
		for j in range(i + 1, data.region_centers.size()):
			if (data.region_centers[i] - data.region_centers[j]).length() < min_separation:
				separation_ok = false

	check(ranges_ok, "every region is inside the distance range of its biome")
	check(separation_ok, "no two regions are closer than the minimum separation")


func test_small_map_keeps_every_biome():
	var generator = MapGenerator.new(12345, make_test_config())
	var data = MapData.new(200, 200, 12345)

	check(generator.place_regions(data, 0), "regions are placed on a small map")
	check(data.region_centers.size() >= 4, "every biome gets at least one region, even on a small map")


func test_impossible_layout():
	var config = make_test_config()
	config.biomes[0].density = 1000.0
	var generator = MapGenerator.new(12345, config)
	var data = MapData.new(900, 900, 12345)
	
	check(not generator.place_regions(data, 0), "an impossible layout is reported as a failure")


func test_biome_assignment():
	var config = make_test_config()
	var data = MapGenerator.new(12345, config).generate(450, 330)

	var counts = [0, 0, 0, 0]
	var unassigned = 0

	for value in data.biome_grid.cells:
		if value == MapData.UNASSIGNED_BIOME:
			unassigned += 1
		else:
			counts[value] += 1

	check(unassigned == 0, "no cell is left without a biome")
	check(counts[0] > 0 and counts[1] > 0 and counts[2] > 0 and counts[3] > 0, "every biome appears on the map")

	var center = data.get_center()
	check(data.biome_grid.get_value(center.x, center.y) == 0, "the spawn cell has the spawn biome")

	var centers_ok = true
	
	for i in data.region_centers.size():
		var region_center = data.region_centers[i]
		if data.biome_grid.get_value(region_center.x, region_center.y) != data.region_biomes[i]:
			centers_ok = false
		
	check(centers_ok, "every flag sits inside its own region")


func test_biome_reproducibility():
	var config = make_test_config()
	var data_a = MapGenerator.new(12345, config).generate(450, 330)
	var data_b = MapGenerator.new(12345, config).generate(450, 330)
	var data_c = MapGenerator.new(999, config).generate(450, 330)

	check(data_a.biome_grid.cells == data_b.biome_grid.cells, "the same seed gives the same biome map")
	check(data_a.biome_grid.cells != data_c.biome_grid.cells, "another seed gives a different biome map")


func measure_biome_generation():
	var start_time = Time.get_ticks_msec()
	MapGenerator.new(12345, make_test_config()).generate(900, 900)
	print("Generating biomes for 900x900: ", Time.get_ticks_msec() - start_time, " ms")


func _ready():
	test_seed_derivation()
	test_rng()
	test_rng_independence()
	test_noise()
	test_generate()
	test_default_size()
	test_distance_helpers()
	test_region_placement()
	test_small_map_keeps_every_biome()
	test_impossible_layout()
	test_biome_assignment()
	test_biome_reproducibility()
	measure_biome_generation()





	#

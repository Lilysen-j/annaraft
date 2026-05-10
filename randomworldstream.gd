@tool
extends VoxelGeneratorScript

const CHANNEL := VoxelBuffer.CHANNEL_TYPE

# Block IDs
const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const WATER := 4
const SAND := 5

var terrain_noise := FastNoiseLite.new()
var mountain_noise := FastNoiseLite.new()
var river_noise := FastNoiseLite.new()

const WATER_LEVEL := 4


func _init() -> void:
	randomize()

	var seed_value := randi()

	# Main terrain
	terrain_noise.seed = seed_value
	terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_noise.frequency = 0.008
	terrain_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	terrain_noise.fractal_octaves = 4

	# Mountains
	mountain_noise.seed = seed_value + 1000
	mountain_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	mountain_noise.frequency = 0.02

	# Rivers
	river_noise.seed = seed_value + 2000
	river_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	river_noise.frequency = 0.01

	print("World seed: ", seed_value)


func _generate_block(
	out_buffer: VoxelBuffer,
	origin_in_voxels: Vector3i,
	lod: int
) -> void:

	if lod != 0:
		return

	var size := out_buffer.get_size()

	out_buffer.fill(AIR, CHANNEL)

	for x in range(size.x):
		for z in range(size.z):

			var wx := origin_in_voxels.x + x
			var wz := origin_in_voxels.z + z

			# Base terrain
			var base_height := terrain_noise.get_noise_2d(wx, wz) * 12.0

			# Mountains
			var mountains = max(
				mountain_noise.get_noise_2d(wx, wz),
				0.0
			) * 30.0

			# Rivers
			var river = abs(river_noise.get_noise_2d(wx, wz))

			var terrain_height := int(base_height + mountains)

			# Carve river channels
			if river < 0.08:
				terrain_height -= 6

			for y in range(size.y):

				var wy := origin_in_voxels.y + y

				# Solid terrain
				if wy <= terrain_height:

					var block := STONE

					# Surface layers
					if wy > terrain_height - 3:
						block = DIRT

					# Grass top
					if wy == terrain_height:
						block = GRASS

					# Sand near water
					if wy <= WATER_LEVEL + 1 and wy >= WATER_LEVEL - 2:
						block = SAND

					out_buffer.set_voxel(
						block,
						x,
						y,
						z,
						CHANNEL
					)

				# Water filling
				elif wy <= WATER_LEVEL:
					out_buffer.set_voxel(
						WATER,
						x,
						y,
						z,
						CHANNEL
					)

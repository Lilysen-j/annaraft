extends CharacterBody3D
class_name EnemyMob

@export var target_player: Player
var hp: int = 30
var speed: float = 4.0
var attack_range: float = 2.0
var attack_cooldown: float = 0.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	if attack_cooldown > 0:
		attack_cooldown -= delta

	if target_player:
		var distance_to_player = global_position.distance_to(target_player.global_position)
		
		if distance_to_player > attack_range:
			# Chase logic
			var direction = global_position.direction_to(target_player.global_position)
			direction.y = 0 # Don't fly up to the player's head
			direction = direction.normalized()
			
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			
			# Look at player smoothly
			look_at(Vector3(target_player.global_position.x, global_position.y, target_player.global_position.z), Vector3.UP)
		else:
			# Attack logic
			velocity.x = 0
			velocity.z = 0
			if attack_cooldown <= 0:
				attack_player()

	move_and_slide()

func attack_player() -> void:
	print("Mob attacked player!")
	target_player.take_damage(10)
	attack_cooldown = 1.5 # Wait 1.5 seconds before attacking again

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		queue_free() # Mob dies

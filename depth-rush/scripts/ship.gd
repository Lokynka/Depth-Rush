extends Area2D

@export var speed := 40.0
@export var waterline_y := 60.0		#VYSKA HLADINY
@export var min_wait := 2.0
@export var max_wait := 5.0			#CAKANIE MIMO OBRAZOVKY

@export_group("Bomby")
@export var bomb_scene: PackedScene
@export var drop_range := 60.0			#VZDIALENOST OD LODE
@export var drop_interval_min := 1.2	#INTERVAL MEDZI BOMBAMI
@export var drop_interval_max := 2.2
@export var bombs_per_salvo := 1		#POCET BOMB ZHODENYCH ZA JEDNU NALOZ
@export var salvo_gap := 0.35

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: Node2D = get_parent().get_node_or_null("Player")

var direction := 1
var waiting := false
var attacking := false
var cooldown := 1.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	position = Vector2(-40, waterline_y)

func _process(delta: float) -> void:
	if waiting:
		return
	position.x += speed * direction * delta
	sprite.flip_h = direction < 0

	cooldown -= delta * (2.0 if _player_below() else 1.0)
	if cooldown <= 0.0 and not attacking and _on_screen():
		_attack()

	if (direction == 1 and position.x > 360) or (direction == -1 and position.x < -40):
		_wait_and_turn()

func _on_screen() -> bool:
	return position.x > 10 and position.x < 310

func _player_below() -> bool:
	if player == null or player.dead:
		return false
	return absf(player.global_position.x - position.x) < drop_range

func _attack() -> void:
	attacking = true
	cooldown = randf_range(drop_interval_min, drop_interval_max)
	
	for i in bombs_per_salvo:
		_spawn_bomb()
		await get_tree().create_timer(salvo_gap, false).timeout
	attacking = false

func _spawn_bomb() -> void:
	if bomb_scene == null:
		return
	var bomb: Node2D = bomb_scene.instantiate()
	bomb.position = position + Vector2(-22 * direction, 4)
	bomb.velocity.x = speed * direction * 0.6
	get_parent().add_child(bomb)

func _wait_and_turn() -> void:
	waiting = true
	await get_tree().create_timer(randf_range(min_wait, max_wait), false).timeout
	direction *= -1
	waiting = false

func _on_body_entered(body: Node2D) -> void:
	#NARAZ DO LODE ZNICI PONORKU VZDY
	if body.has_method("die"):
		body.die()

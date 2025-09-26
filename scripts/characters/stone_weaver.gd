extends "res://scripts/characters/base_character.gd"

const SHARD_RANGE := 10.0
const SHARD_SPREAD := 10.0
const PUSH_RANGE := 8.0
const WALL_DISTANCE := 3.0
const WALL_SCENE := preload("res://scenes/abilities/rock_wall.tscn")

func _ready() -> void:
    max_health = 900.0
    basic_attack_damage = 35.0
    basic_attack_cooldown = 1.0
    basic_attack_range = 8.0
    move_speed = 220.0
    super._ready()

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Stone Shards", 25.0, 6.0, "Launch three stones in a line for 30 damage each.")
    skills["E"] = SkillData.new("Seismic Push", 30.0, 9.0, "Knock back an enemy 4 units and deal 60 damage.")
    skills["R"] = SkillData.new("Rock Wall", 35.0, 12.0, "Spawn a 5-unit wall that blocks for 2 seconds.")

func _on_basic_attack() -> void:
    var direction := get_aim_direction()
    apply_cone_damage(direction, 15.0, basic_attack_range, basic_attack_damage)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _cast_stone_shards()
        "E":
            _cast_seismic_push()
        "R":
            _cast_rock_wall()

func _cast_stone_shards() -> void:
    var base_direction := get_aim_direction()
    for offset in [-1, 0, 1]:
        var direction := base_direction.rotated(deg_to_rad(SHARD_SPREAD * offset))
        apply_cone_damage(direction, 6.0, SHARD_RANGE, 30.0)

func _cast_seismic_push() -> void:
    var direction := get_aim_direction()
    var targets := get_enemies_in_cone(direction, 20.0, PUSH_RANGE)
    if targets.is_empty():
        return
    var target := targets[0]
    target.apply_damage(60.0)
    apply_knockback(target, 4.0)

func _cast_rock_wall() -> void:
    if WALL_SCENE == null:
        return
    var direction := get_aim_direction()
    var wall := WALL_SCENE.instantiate()
    wall.position = position + direction * WALL_DISTANCE
    wall.rotation = direction.angle() + PI / 2.0
    var parent := get_tree().current_scene
    if parent:
        parent.add_child(wall)

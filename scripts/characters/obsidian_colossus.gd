extends "res://scripts/characters/base_character.gd"

const SLAM_RADIUS := 4.0
const ROCK_THROW_RANGE := 10.0

func _ready() -> void:
    max_health = 1400.0
    basic_attack_damage = 55.0
    basic_attack_cooldown = 1.5
    basic_attack_range = 3.0
    move_speed = 190.0
    super._ready()

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Earth Slam", 25.0, 8.0, "Slam the ground dealing 70 damage and knocking up enemies in melee range.")
    skills["E"] = SkillData.new("Stone Armor", 30.0, 12.0, "Gain 40% damage reduction for 3 seconds.")
    skills["R"] = SkillData.new("Rock Throw", 35.0, 10.0, "Throw a boulder for 90 damage and stagger for 0.5s.")

func _on_basic_attack() -> void:
    var enemies := get_enemies_in_range(basic_attack_range)
    for enemy in enemies:
        enemy.apply_damage(basic_attack_damage)
        apply_knockback(enemy, 1.0)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _perform_earth_slam()
        "E":
            apply_damage_reduction(0.4, 3.0)
        "R":
            _throw_boulder()

func _perform_earth_slam() -> void:
    apply_damage_in_area(position, SLAM_RADIUS, 70.0)
    for enemy in get_enemies_in_range(SLAM_RADIUS):
        apply_stun(enemy, 0.8)

func _throw_boulder() -> void:
    var enemies := get_enemies_in_range(ROCK_THROW_RANGE)
    if enemies.is_empty():
        return
    var target = enemies[0]
    var best_distance := position.distance_to(target.position)
    for enemy in enemies:
        var dist := position.distance_to(enemy.position)
        if dist < best_distance:
            target = enemy
            best_distance = dist
    target.apply_damage(90.0)
    apply_stun(target, 0.5)

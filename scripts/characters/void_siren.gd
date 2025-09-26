extends "res://scripts/characters/base_character.gd"

const BASIC_RANGE := 8.0
const SHRIEK_ANGLE := 60.0
const SHRIEK_RANGE := 8.0
const GRASP_RANGE := 12.0

func _ready() -> void:
    max_health = 900.0
    basic_attack_damage = 35.0
    basic_attack_cooldown = 1.0
    basic_attack_range = BASIC_RANGE
    move_speed = 230.0
    super._ready()

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Void Shriek", 30.0, 8.0, "Deal 50 damage in a 60° cone and silence for 1s.")
    skills["E"] = SkillData.new("Soul Drain", 40.0, 12.0, "Channel for 2s dealing 100 damage and healing 50.")
    skills["R"] = SkillData.new("Abyssal Grasp", 35.0, 9.0, "Pull an enemy 6 units and deal 60 damage.")

func _on_basic_attack() -> void:
    var direction := get_aim_direction()
    apply_cone_damage(direction, 25.0, BASIC_RANGE, basic_attack_damage)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _cast_void_shriek()
        "E":
            _channel_soul_drain()
        "R":
            _cast_abyssal_grasp()

func _cast_void_shriek() -> void:
    var direction := get_aim_direction()
    var targets := get_enemies_in_cone(direction, SHRIEK_ANGLE, SHRIEK_RANGE)
    for enemy in targets:
        enemy.apply_damage(50.0)
        apply_silence(enemy, 1.0)

func _channel_soul_drain() -> void:
    _movement_lock_timer = max(_movement_lock_timer, 2.0)
    var enemies := get_enemies_in_range(SHRIEK_RANGE)
    if enemies.is_empty():
        health = min(max_health, health + 50.0)
        return
    var target = enemies[0]
    var closest := position.distance_to(target.position)
    for enemy in enemies:
        var dist := position.distance_to(enemy.position)
        if dist < closest:
            target = enemy
            closest = dist
    target.apply_damage(100.0)
    health = min(max_health, health + 50.0)

func _cast_abyssal_grasp() -> void:
    var enemies := get_enemies_in_range(GRASP_RANGE)
    if enemies.is_empty():
        return
    var direction := get_aim_direction()
    var best := null
    var best_dot := -1.0
    for enemy in enemies:
        var to_enemy := (enemy.position - position).normalized()
        var dot := direction.dot(to_enemy)
        if dot > best_dot:
            best_dot = dot
            best = enemy
    if best:
        best.apply_damage(60.0)
        pull_target(best, 6.0)

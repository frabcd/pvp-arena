extends "res://scripts/characters/base_character.gd"

var _tiger_charges := 0

func _ready() -> void:
    max_health = 1100.0
    basic_attack_damage = 45.0
    basic_attack_cooldown = 1.2
    basic_attack_range = 3.5
    move_speed = 240.0
    super._ready()

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Tiger Stance", 20.0, 6.0, "Next two attacks deal +30 damage.")
    skills["E"] = SkillData.new("Turtle Stance", 30.0, 10.0, "Gain a 120 shield for 3 seconds.")
    skills["R"] = SkillData.new("Bear Stance", 40.0, 12.0, "Dash 4 units, deal 50 damage and stun for 0.8s.")

func _on_basic_attack() -> void:
    var damage := basic_attack_damage
    if _tiger_charges > 0:
        damage += 30.0
        _tiger_charges -= 1
    var direction := get_aim_direction()
    var targets := get_enemies_in_cone(direction, 35.0, basic_attack_range)
    for enemy in targets:
        enemy.apply_damage(damage)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _tiger_charges = 2
        "E":
            apply_shield(120.0, 3.0)
        "R":
            _cast_bear_stance()

func _cast_bear_stance() -> void:
    var direction := get_aim_direction()
    position += direction * 4.0
    _movement_lock_timer = max(_movement_lock_timer, 0.2)
    var targets := get_enemies_in_cone(direction, 40.0, 4.0)
    for enemy in targets:
        enemy.apply_damage(50.0)
        apply_stun(enemy, 0.8)

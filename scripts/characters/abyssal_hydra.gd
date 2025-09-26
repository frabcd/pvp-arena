extends "res://scripts/characters/base_character.gd"

const BITE_RANGE := 4.0
const BITE_ANGLE := 40.0
const ROAR_RADIUS := 5.0
const ERUPTION_RANGE := 6.0

func _ready() -> void:
    max_health = 1500.0
    basic_attack_damage = 60.0
    basic_attack_cooldown = 1.6
    basic_attack_range = BITE_RANGE
    move_speed = 200.0
    super._ready()

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Triple Bite", 35.0, 8.0, "Bite three times in a cone for 40 damage each hit.")
    skills["E"] = SkillData.new("Roar of Terror", 40.0, 12.0, "Fear nearby enemies for 1s and deal 50 damage.")
    skills["R"] = SkillData.new("Spike Eruption", 35.0, 10.0, "Erupt spikes in a line for 80 damage and a 0.5s knock-up.")

func _on_basic_attack() -> void:
    var direction := get_aim_direction()
    apply_cone_damage(direction, BITE_ANGLE, BITE_RANGE, basic_attack_damage)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _cast_triple_bite()
        "E":
            _cast_roar_of_terror()
        "R":
            _cast_spike_eruption()

func _cast_triple_bite() -> void:
    var direction := get_aim_direction()
    for _i in range(3):
        apply_cone_damage(direction, BITE_ANGLE, BITE_RANGE + 1.0, 40.0)

func _cast_roar_of_terror() -> void:
    apply_damage_in_area(position, ROAR_RADIUS, 50.0)
    for enemy in get_enemies_in_range(ROAR_RADIUS):
        apply_fear(enemy, 1.0)

func _cast_spike_eruption() -> void:
    var direction := get_aim_direction()
    var targets := get_enemies_in_cone(direction, 25.0, ERUPTION_RANGE)
    for target in targets:
        target.apply_damage(80.0)
        apply_stun(target, 0.5)

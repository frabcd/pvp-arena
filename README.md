# PvP Arena Prototype

This repository contains a Godot 4 top-down arena prototype that implements a best-of-three PvP duel featuring six unique heroes. The focus is on showing how the combat loop, round flow, and hero skill kits are structured in code so designers can iterate quickly.

## Running the project

1. Install [Godot 4.2](https://godotengine.org/).
2. Open the `project.godot` file in the editor.
3. Run the `Main` scene located at `scenes/main.tscn`.
4. Use the default bindings:
   - `W/A/S/D` – movement
   - `Mouse` – aim
   - `Left click` – basic attack
   - `Q/E/R` – hero skills

The default setup spawns a 1v1 duel between Pulse Huntress and Obsidian Colossus. You can change the lineup by editing the `teams` export on the `GameManager` node in `Main.tscn`.

## Project structure

```
project.godot              # Godot project file with input bindings
scenes/
  main.tscn                # Entry scene, wires arena + game manager
  arena.tscn               # Arena container with navigation and pillars
  abilities/rock_wall.tscn # Temporary wall spawned by Stone Weaver
  characters/              # Packed scenes for each hero
scripts/
  core/                    # Match flow, arena helpers, temporary wall script
  characters/              # Base character + individual hero kits
```

## Hero roster summary

| Hero | Role | Highlights |
| --- | --- | --- |
| Pulse Huntress | Marksman | Charged Arrow with manual charge, traps, multishot cone |
| Obsidian Colossus | Tank/Bruiser | AoE slam, temporary damage reduction, ranged stagger |
| Void Siren | Control Mage | Cone silence, channeled drain, tentacle pull |
| Abyssal Hydra | Juggernaut | Fear roar, triple bite combo, spike eruption knock-up |
| Spirit Shaman | Hybrid Fighter | Stance swapping with empowered attacks and shields |
| Stone Weaver | Mage Controller | Multi-projectile barrage, seismic push, deployable wall |

Each hero script lives under `scripts/characters/` and extends the shared `base_character.gd` which encapsulates movement, energy management, crowd control handling, and helper methods for dealing area/cone damage.

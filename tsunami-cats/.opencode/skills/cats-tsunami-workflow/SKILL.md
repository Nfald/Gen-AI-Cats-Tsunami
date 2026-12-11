---
name: cats-tsunami-workflow
description: Project rules and step-by-step workflow for building Cats Tsunami, a 2D side-scrolling endless runner for mobile, in Godot 4 with GDScript. Use whenever the user asks to implement, add, change, or fix any gameplay feature, scene, script, HUD, menu, or mobile setting in this project, even if the request is short like "make the cat jump" or "add the kibble". Enforces plan-first approval, one feature per task, the project's folder, layer, and input conventions, and mobile constraints.
license: MIT
---

# Cats Tsunami Workflow

## Language
Reply to the user in Indonesian unless they write in English. Keep code, identifiers, and code comments in English. Explain things in beginner-friendly language.

## The game in one paragraph
Cats Tsunami is a 2D side-scrolling endless runner (inspired by Zombie Tsunami). A horde of cats auto-runs to the right. The player taps to jump. Touching humans turns them into cats (cat_count goes up). Cats smash destructible props, collect dry food (kibble and bowls) as currency, and lose cats to hazards. When cat_count reaches 0, the game is over. Target platform: Android phones in landscape.

## Approval gate (always follow)
Before changing or creating any file:
1. Explain the proposed solution in a few sentences.
2. List every file that will be created or changed.
3. Wait for the user's approval.

After approval, implement only what was approved. Do not run shell commands the user has not understood or approved. Never write API keys or secrets into the project.

## One feature per task
- Implement exactly one feature from the current request.
- Do not add features that were not asked for (inventory, quests, combat, save system, enemy AI, shop, power-ups).
- If the request is too large, propose splitting it and ask which part to do first.
- If a requirement is missing, ask one short question instead of guessing.

## Project contract
| Item | Value |
|---|---|
| Engine | Godot 4.x, GDScript |
| Main scene | scenes/main.tscn (menu scene may become the main scene later) |
| Folders | scenes/, scripts/, assets/{characters,humans,objects,environment,ui,textures,audio} |
| Autoloads | GameState (kibble, cat_count, max_cat_count, distance, signals), AudioManager (later) |
| Input actions | jump (Space, Up, left mouse click or tap), pause (Escape) |
| Base viewport | 1920x1080 landscape, stretch mode canvas_items, aspect expand |

Physics layers: 1 player, 2 ground, 3 pickup, 4 human, 5 destructible, 6 hazard.
Pickups, humans, destructibles, and hazards are Area2D nodes that detect layer 1 (the player).

## Planned feature order
1. Auto-run and jump
2. Camera and test floor
3. Endless chunk generator
4. GameState and HUD
5. Kibble pickups
6. Horde display
7. Human to cat recruit
8. Destructible props
9. Hazards and invulnerability
10. Game over and restart
11. Gradual difficulty
12. Pause and main menu
13. Sprites and animation
14. Sprites for humans and items
15. Parallax backgrounds and location switching
16. Audio manager

Early features use placeholder shapes (ColorRect or Sprite2D). Do not wait for art.

## Conventions
- Files: snake_case (player.gd, game_state.gd). Scenes match their script name.
- Tunable numbers use `@export` or constants at the top of the script, never magic numbers buried in logic.
- Shared run data lives only in the GameState autoload. Other nodes react through signals. Do not duplicate cat_count or kibble elsewhere.
- Use typed variables where simple (`var speed: float = 400.0`).
- Keep scripts short and readable with brief comments. Prefer small scenes that are instanced.
- Reuse nodes (simple pooling) for chunks, pickups, and horde followers instead of creating and destroying them every frame.

## Mobile constraints
- Landscape only. A tap anywhere (mouse click) triggers jump.
- UI buttons are large (about 100 px at 1080 height) and must not trigger a jump when pressed.
- HUD uses anchors so it adapts to wider phone screens. Keep it inside the safe area.
- Keep the game at a stable 60 FPS: cap visible horde followers, free off-screen chunks, avoid per-frame node creation.

## Definition of done
After implementing, give the user a short test checklist for this feature (what to run, what to see) and ask them to report the result. Do not claim the feature works until they have tested it. If a test fails, switch to the debugging steps in the godot4-gdscript-guard skill.

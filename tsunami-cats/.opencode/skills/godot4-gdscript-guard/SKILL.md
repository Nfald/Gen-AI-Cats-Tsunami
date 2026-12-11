---
name: godot4-gdscript-guard
description: Checklist for writing, reviewing, and debugging GDScript and scenes for Godot 4.x. Use whenever writing or editing a .gd script or .tscn scene, reviewing Godot code, or when the user pastes a Godot error or says something does not work. Prevents Godot 3 syntax, catches common physics, signal, and node-path mistakes, and defines how to report code reviews and bug fixes.
license: MIT
---

# Godot 4 GDScript Guard

## Never use Godot 3 syntax
| Godot 3 (wrong) | Godot 4 (correct) |
|---|---|
| `export var x = 1` | `@export var x: int = 1` |
| `onready var n = $Node` | `@onready var n: Node = $Node` |
| `KinematicBody2D` | `CharacterBody2D` |
| `move_and_slide(velocity)` | set `velocity`, then call `move_and_slide()` |
| `yield(get_tree().create_timer(1), "timeout")` | `await get_tree().create_timer(1.0).timeout` |
| `connect("body_entered", self, "_on_x")` | `body_entered.connect(_on_x)` |
| `emit_signal("changed", v)` | `changed.emit(v)` |
| `scene.instance()` | `scene.instantiate()` |
| `Input.is_action_just_pressed` on wrong name | use the action names jump and pause from Input Map |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` |
| `get_node("../X")` fragile paths | use `@onready`, groups, or signals |

## Common pitfalls to check
1. **Changing physics state inside a physics callback.** Disabling a CollisionShape2D or changing `monitoring` inside `body_entered` can raise "Can't change this state while flushing queries". Use `set_deferred("monitoring", false)` or `call_deferred`.
2. **Removing nodes safely.** Use `queue_free()`, not `free()`.
3. **Null node errors.** A node path that does not exist returns null. Check the node name in the scene, and make sure `@onready` is used instead of reading the node in the declaration line.
4. **Collision layers and masks.** Layer = what the node is. Mask = what it detects. Pickups, humans, destructibles, and hazards must have mask 1. The player must be on layer 1 and see layer 2.
5. **Gravity and jump.** Apply gravity only when not on floor. Jump only when `is_on_floor()` (unless double jump is enabled).
6. **Pause.** `get_tree().paused = true` freezes nodes. UI that must still work while paused needs `process_mode = Node.PROCESS_MODE_ALWAYS`.
7. **Autoload access.** Autoloads are reachable by their name (for example `GameState.add_kibble(1)`). The autoload must be registered in Project Settings.
8. **Signals connected twice.** Connect once, in `_ready()`.
9. **Restart.** Reset GameState before `get_tree().reload_current_scene()`.
10. **Delta time.** Movement written by hand must be multiplied by `delta`. `move_and_slide()` already handles delta.

## When reviewing code
Do not modify any file. Report in this order:
1. Syntax problems (including any Godot 3 syntax)
2. Possible bugs
3. Unnecessary code (anything the requirements did not ask for)
4. Readability
5. Whether the code follows the original requirements

Then list the recommended changes, smallest first. Wait for the user's decision before editing.

## When debugging
Given an error message and script:
1. State the likely cause.
2. Name the problematic line.
3. Explain the error in beginner-friendly Indonesian.
4. Suggest the smallest fix. Do not rewrite unrelated code.
5. After the user applies it, ask them to re-run and report the result.

Typical messages and likely causes:
| Message (approximate) | Likely cause |
|---|---|
| Cannot call method on a null value / nonexistent function in base Nil | Wrong node path, missing node, or node not ready yet |
| Identifier not declared in the current scope | Typo, variable defined in another function, or autoload not registered |
| Can't change this state while flushing queries | Physics change inside a physics callback; use deferred calls |
| Invalid get index on base | Wrong property name or wrong node type |
| Signal already connected | `connect` called more than once |
| Player falls through the floor | Floor not on layer 2, player mask does not include layer 2, or missing CollisionShape2D |
| Jump does nothing | Input action jump missing in Input Map or not on the floor |

Make one change at a time and re-test between changes.

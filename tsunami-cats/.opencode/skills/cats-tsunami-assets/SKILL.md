---
name: cats-tsunami-assets
description: How to bring generated 2D art and audio into the Cats Tsunami Godot 4 project. Use whenever the user mentions sprites, animation frames, backgrounds, parallax layers, textures, UI icons, music, sound effects, or says they have new image or audio files, or asks to replace placeholders with real assets. Covers file naming, folder placement, import settings, AnimatedSprite2D setup, collision fitting, parallax, and audio buses.
license: MIT
---

# Cats Tsunami Asset Integration

Only start once the gameplay feature already works with placeholders. Follow the approval gate from the cats-tsunami-workflow skill (explain, list files, wait for approval). Never edit, overwrite, or delete the user's image or audio files. If an asset looks wrong, tell the user what to fix in their image editor.

## Folders and naming
Use lowercase snake_case with a zero-padded frame number.

| Asset | Folder | Example names |
|---|---|---|
| Cat sprites | assets/characters/ | cat_idle_01.png, cat_run_01.png to cat_run_04.png, cat_jump_01.png, cat_gameover_01.png |
| Recruit cat variants | assets/characters/ | cat_recruit_a_run_01.png |
| Humans | assets/humans/ | human_adult_stand.png, human_adult_panic_01.png, human_transform_01.png to human_transform_04.png |
| Items, props, hazards | assets/objects/ | kibble.png, kibble_bowl.png, box.png, pot.png, puddle.png |
| Backgrounds | assets/environment/ | street_bg.png, street_gameplay.png, street_fg.png (same pattern for market_ and roof_) |
| UI | assets/ui/ | icon_kibble.png, icon_cat.png, btn_pause.png |
| Textures | assets/textures/ | wood_plank.png, cobblestone.png |
| Audio | assets/audio/ | music_street.ogg, sfx_jump.wav, sfx_pickup.wav |

If the user's files have other names, propose renaming and ask first.

## Before importing (tell the user to check)
- Sprites have the background removed (the generator used a flat mint green background) and are cropped with equal canvas size per animation, so frames do not jitter.
- The character faces right, the same size in every frame, with feet at the same height.
- Edges are clean (no green fringe). Fix this in the image editor, not in code.

## Import and project settings
- Smooth hand-drawn art: default texture filter Linear. Do not switch to Nearest.
- Keep sizes reasonable for phones: character frames around 256 to 512 px tall, backgrounds no larger than 2048 px per side where possible.
- Never commit huge source files into the project if a smaller export works.

## Sprites and animation
- Use AnimatedSprite2D with SpriteFrames: idle, run, jump, game_over (loop only idle and run).
- Switch animation from player state (on floor or air, game over). Do not change gameplay numbers.
- Scale the sprite so the CollisionShape2D matches the visible body. Adjust the shape, not the sprite, when they disagree.
- Horde followers reuse the run animation with a random starting frame so they do not move in sync.
- Humans: panic animation while running away, then the 4-frame transform animation when recruited.

## Backgrounds and parallax
- Use ParallaxBackground with one ParallaxLayer per layer: far background (slow), gameplay layer (matches the world), foreground (faster). Set `motion_mirroring` on x so layers repeat.
- Phones are wider than 16:9. Make background art at least slightly wider than 1920 px or make it tileable.
- The gameplay layer must keep the running path clearly readable and must not hide hazards or pickups.
- Location switching (street, fish market, rooftops) happens at exported distance thresholds with a short fade.

## Textures
- Test tiling at 1x1, 2x2, and 4x4 before using a texture. If seams show, ask the user to fix it in the image editor.

## Audio
- Create buses Music and SFX. Route all music to Music and all effects to SFX.
- Prefer ogg for music (looping) and wav for short effects.
- AudioManager (autoload) exposes `play_sfx(name)` and `play_music(name)`. Connect sounds through existing signals (GameState changes, recruit, destroy, hazard hit, game over, UI click) instead of editing gameplay logic.
- Music loops and changes per location.

## After integrating
Give the user a short test checklist: animations match state, hitbox fits, layers scroll at different speeds, nothing hides the running path, and the game still holds a smooth frame rate with a full horde on a real phone.

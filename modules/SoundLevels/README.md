# SoundLevels: every sound and its level in one place

All the game's sound ids and volumes in one module, so nothing blasts (lesson `audio-too-loud`). From Airplanes'
`src/shared/Sounds.luau` (2026-11-11).

- Groups `SoundService.Master` → `Music` / `Effects` / `Ambient`.
- Music starts silent and fades in over 6 s; an optional boss track crossfades on a player attribute.
- `play(name, volume?)` for UI one-shots, `playAt(name, part, volume, far, pitch?)` for sounds from the world,
  `loop(name, part, { volume, near, far })` for quiet hums and idle loops heard only up close.
- Every one-shot is multiplied by `EFFECTS_LEVEL` (0.55), so lowering everything is one number.

## Install
Copy `SoundLevels.luau` to `src/shared/`. Fill `IDS`, `MUSIC_ID` (and `BOSS_MUSIC_ID`) with ProSoundEffects / APM ids
only (`assets/sounds.md`, lesson `finding-licensed-sounds`).

## Use
```lua
local SoundLevels = require(ReplicatedStorage.Shared.SoundLevels)
SoundLevels.startMusic() -- once, in the client's init

SoundLevels.play("Click", 0.4)
SoundLevels.playAt("Clank", target.HitPoint, 0.4, 60, 0.95 + math.random() * 0.1)
local hum = SoundLevels.loop("Hum", portalCore, { volume = 0.08, near = 6, far = 40 })

-- Settings sliders (save the two numbers in player data, set them again on join):
SoundLevels.setVolume("Music", 0.5)
SoundLevels.setVolume("Effects", 0.8) -- also turns Ambient
```
Destroy loops when their object goes away or the player walks far off.

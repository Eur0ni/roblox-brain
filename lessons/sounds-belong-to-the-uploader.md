# Sounds uploaded by a teammate are silent in your game

**What happened:** (Airplanes, 2026-11-08) a teammate uploaded the boss sounds on his own Roblox
account. The game is published on the owner's account, so in the owner's Studio (and the real
game) those sounds never played. The Output filled up with `User is not authorized to access
Asset` and `Failed to load sound`. Sounds from Roblox's own free library (ProSoundEffects) played
fine.

**Fix:** either upload the sound files again on the account (or group) that owns the game and
paste the new ids, or the uploader shares them: Creator Dashboard, the sound, Permissions, add
the game's experience. Keep the sound files in the repo (for example `art/sounds/`) so anyone can
upload them again.

**Rule:** upload sounds, images and animations on the account or group that publishes the game.
After merging someone's work, a flood of "not authorized" lines in the Output means an asset is
on the wrong account.

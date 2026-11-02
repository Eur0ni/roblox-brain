# Rojo loses a model's PrimaryPart from .rbxm files

**What happened:** in Airplanes, custom plane models saved as `assets/Planes/<id>.rbxm` came into
Studio through Rojo with `PrimaryPart = nil`. The loader only accepted models with a
PrimaryPart, so it quietly fell back to the brick placeholder. It only looked fine at first
because an older, hand-placed copy was still in the place.

**Fix:** when a custom model has no PrimaryPart, pick it in code: the biggest BasePart (by
volume) is the body. Example: `custom()` in Airplanes `src/shared/AssetLoader.luau`.

**Rule:** never rely on Ref properties (PrimaryPart, ObjectValue.Value, constraint attachments
across files) surviving a Rojo-synced `.rbxm`. Restore them in code, and test in a fresh session
(no hand-placed copies in the place).

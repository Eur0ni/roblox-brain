# Model:ScaleTo is measured from the import size

**What happened:** trick-or-treaters came out headless. Props saved at another scale were scaled
with `ScaleTo(height / Height)`, but `ScaleTo` is relative to the model's original import size,
not its current size.

**Fix:** `model:ScaleTo(model:GetScale() * factor)`.

**Rule:** store each prop's height in a `Height` attribute and always scale relative to
`GetScale()` (`modules/PropKit`).

# A model with a PrimaryPart ignores the WorldPivot you set

**What happened:** in Airplanes, placeholder eggs were built from Cylinder slices, and each Cylinder
is turned 90 degrees to stand upright. The code set `model.PrimaryPart` to the first slice and then
`model.WorldPivot = CFrame.identity`. `model:PivotTo(CFrame.new(position))` then laid the whole egg on
its side. The pets built the same way sat 1.1 studs too low, which nobody noticed because a pet's main
part isn't turned.

**Why:** with a PrimaryPart, the model's pivot was still that part's own pivot, so the turned slice
decided the model's turn and height. Setting WorldPivot in that order didn't change it.

**Fix:** put the pivot on the part itself. `root.PivotOffset = root.CFrame:Inverse()` puts the model's
pivot at (0, 0, 0), not turned, and then set `model.PrimaryPart = root`. See `setRoot` in Airplanes
`src/shared/PetModel.luau`.

**Rule:** when you build a model in code with a PrimaryPart, set `PivotOffset` on that part. Check a new
model standing in the game once, even if it looks right in a menu: a ViewportFrame never calls `PivotTo`.
Related: [rojo-rbxm-loses-primarypart](rojo-rbxm-loses-primarypart.md).

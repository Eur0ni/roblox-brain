# An imported model's main part can be turned round from its pivot: measure from the pivot

**What happened:** in Odyssey 9 (4 Dec 2026), stand-in first-person hands were built in code on a weapon's grip
points, with the sleeves running back toward the elbows. On the imported art weapon the sleeves came out forward,
as a dark tube across the view. On the greybox weapon the same code was right.

**Why:** the code took its directions from the main part (`Body.CFrame`). In the imported pack, Body's own frame is
turned 180 degrees from the model's pivot (and the pivot sits at the grip, not Body's centre). The holding code
places the model by its pivot, so "back" in Body's frame was "forward" on screen.

**Fix:** measure from `model:GetPivot()` (the frame the holding code uses) and read points with
`attachment.WorldPosition`, never by combining Body's CFrame with an attachment's offset by hand.

**Rule:** for an imported model, trust only the pivot and attachments' world positions. Before building anything on
it in code, print the angle between the pivot's LookVector and the main part's; if they differ, every offset written
in the part's frame is wrong. Check the result once in the real view.
Related: [primarypart-pivot-beats-worldpivot](primarypart-pivot-beats-worldpivot.md),
[rojo-rbxm-loses-primarypart](rojo-rbxm-loses-primarypart.md).

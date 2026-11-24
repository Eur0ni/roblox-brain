# A ZIndex 0 holder can hide its plain frames: measure an overlay, don't eyeball it

**What happened:** Airplanes, 2026-11-24. The guide's spotlight greys the screen with four black frames (45% see-through)
round a hole, inside a holder Frame with ZIndex 0 (so it sat under the guide's words) in a ZIndexBehavior.Sibling
ScreenGui. Every property read back right (Visible, size, position, transparency 0.45), the gold UIStroke box in the
same holder showed, but the grey was never drawn. Making the sheets smaller, or hiding them less often, changed
nothing. A test frame in its own layer drew; a property change on a sheet (a colour, or the holder's ZIndex 0 -> 1)
"woke" it until the next playtest. Screenshots at 30-40% size made it worse: the grey was there or not depending on
whose eyes judged it.

**Fix:** the holder got ZIndex 1 and the words over it ZIndex 2. To check, a PowerShell script read the mean brightness
of a few screen patches from a full-size desktop picture (`System.Drawing.Bitmap.GetPixel`), guide off and guide on:
115 -> 52, exactly the 0.45 the setting asks for.

**Rule:** in a Sibling layer, never give a holder ZIndex 0 (or less); start at 1. When a see-through overlay "doesn't
show", measure pixels from a full-size picture, guide off vs on, instead of comparing small screenshots by eye. Put an
overlay's pieces on whole pixels too: on half pixels the seams between sheets stayed as a bright hairline.

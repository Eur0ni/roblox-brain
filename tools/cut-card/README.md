# cut-card

Cleans a UI picture that came as a screenshot or on a white page: cuts away everything outside its frame
(grey screenshot background, white page, pale glow) and saves a 512x512 PNG with see-through corners, ready to upload.

It flood-fills from the picture's edges through "background" pixels (neutral greys, or anything with green > 140,
like white and pink glow) and stops at the frame's dark coloured outline. Then it crops to what's left and resizes.
If your frame's outline is grey or very bright, change `outside` in the script.

```powershell
powershell -ExecutionPolicy Bypass -File cut-card.ps1 -In C:\full\path\Locked_UI.png -Out C:\full\path\world2_locked.png
```

It prints how much it kept. About 80-95% is normal; a tiny number means the fill leaked through a gap in the
outline and ate the picture.

First used for the Airplanes game's Worlds menu cards (2026-11-11).

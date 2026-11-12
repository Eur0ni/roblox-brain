# UI pictures from screenshots keep their grey corners

**What happened:** the locked world cards came as screenshots of a rounded frame on grey. Cutting a fixed
rounded square left grey wedges in the corners, because the art's corner curve didn't match. Roblox never
changes an uploaded image, so the fix meant uploading all three again and pasting new ids.

**Fix:** cut along the frame itself: flood-fill from the edges through the background colour, stop at the
frame's outline (`tools/cut-card`). Look at the result's corners before asking anyone to upload.

**Rule:** check a UI picture's corners are see-through before upload: one upload per picture, not two.
For locked/unlocked art, keep an id field per state (`Card`, `LockedCard`) with a code fallback (the normal
card darkened) so the game works before the ids arrive.

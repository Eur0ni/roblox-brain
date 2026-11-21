# Studio signed out: meshes don't load, saving gets 401, new windows ask to sign in

**What happened:** Airplanes, 2026-11-21, overnight while the owner was away. In a playtest the Output filled with
`ContentId: rbxassetid://... failed due to: Authentication required to access Asset.` (every imported mesh), ProfileStore
said `HTTP 401 (Unauthorized)`, and every new Studio window opened at a "Sign in to Roblox" page. Studio's own session
had expired; the already-open place still showed its map from memory.

**Fix:** press Studio's **Sign in**. It opens the browser; when the browser is already signed in to the same account it
only asks to **Continue** (no password), then "Open Roblox Studio". After that a new Studio window opens files signed in
and the meshes load. Then reopen the place in the signed-in window.

**Mind:** this is the owner's account. Do it only when the browser is already signed in to that same account and no
password or code is asked for, and say so in the report afterwards. Never type a password. Related:
`import-3d-by-desktop-clicks`, `datastores-in-studio`.

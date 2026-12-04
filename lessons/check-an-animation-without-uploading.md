# Check an animation on the real rig before anyone uploads it

**What happened:** Odyssey 9, 2026-12-04. Five carbine poses for ANVIL (an R15 crew rig) were built as KeyframeSequences
by a script. They had to be "verified on actual animated Roblox character poses" before the owner uploads them, and the
upload is a click at his desk. Four traps came up on the way:
1. In **Edit** mode an Animator does nothing and `Motor6D.Transform` is ignored: a preview made that way shows the
   rest pose.
2. In a **playtest** the MCP's server-side code has no `loadstring`, and `HttpService` to localhost fails ("Assistant
   HTTP permissions are not configured"), though both work from Edit.
3. Five rigs built at y 300 were on the server, but the client didn't show them: StreamingEnabled.
4. Thin props welded in a big fist can disappear behind the forearms. The numbers said "held", the picture said
   "crossed arms".

**Fix:**
- In a playtest, on the server side: `local id = KeyframeSequenceProvider:RegisterKeyframeSequence(ks)`, then
  `Animation.AnimationId = id`, `animator:LoadAnimation(anim)`, `track:Play(0)`, `track:AdjustSpeed(0)`,
  `track.TimePosition = t`. The rig plays it for that session only: no upload, nothing published.
- Measure in play (the left fist to its target, parts inside the body). Then take one screenshot per angle with the camera
  held by `BindToRenderStep` on the client, after `player:RequestStreamAroundAsync(pos)`.
- For a quick Edit-mode look only: clone the rig and bake each pose into `C0` (`m.C0 = m.C0 * pose.CFrame`).
- Code you need in a playtest: paste it inline into the MCP call (keep it short). Data can be made in Edit (instances in
  ServerStorage go into the playtest).

**Rule:** a pose counts as verified when a track plays it on the real rig in a playtest, with the item welded the way the
game welds it, and you have looked at it from the front and the side. A Blender render or an Edit-mode C0 bake is not
proof.

Related: [[pose-solver-on-the-roblox-rig]], [[held-item-aim-during-a-pose]], [[streaming-teleport]],
[[mcp-capture-works-in-playtest]].

# Slippery ice: smooth the player's steering on the client, don't rely on friction

**What happened:** Snow Day Shovelers, 2026-11-25 (Skating Pond). Players should slide on ice patches: glide on when
they let go, turn wide, no damage, no falling over. A normal Roblox Humanoid stops almost at once on any floor
(friction and the Ice material barely change that), and the server can't move a character the client owns smoothly.

**How (`src/client/IceController.client.luau`, ~40 lines):**
- Ice is any part with attribute `Ice = true` (the map builder makes them; flat, colliding, top just above the ground).
- A `RunService:BindToRenderStep` at `Enum.RenderPriority.Character.Value + 1`, which runs right after Roblox's own
  controls. Each frame: raycast 6 studs down from the HumanoidRootPart (excluding the character). On ice, read
  `Humanoid.MoveDirection` (what the controls just asked for), move a `glide` vector toward it slowly
  (`glide:Lerp(wanted, 1 - math.exp(-1.2 * dt))`) and call `Humanoid:Move(glide)`. Off ice, `glide` follows the input
  directly, so stepping onto ice keeps your speed.
- `Move` never goes faster than WalkSpeed, so the server's walk check still passes; the Humanoid stays Running.

**Measured:** 9.4 studs of glide after letting go on ice, 0.5 on the ground; health 100, no FallingDown state.

**Rule:** for movement that feels different on a surface (ice, mud, conveyor), steer through `Humanoid:Move` on the
client right after the controls, keep it at or under WalkSpeed, and mark the surfaces with an attribute. Test it by
binding a fake input at `Input.Value + 1` (like the controls) and measuring the distance after letting go.
Related: `moveto-leaves-movedirection-zero`.

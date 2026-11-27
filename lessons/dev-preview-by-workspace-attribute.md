# See the phone or console layout from the MCP: a Studio-only workspace attribute

**What happened:** Snow Day Shovelers, 2026-11-27. `Device.setPreview` existed but only a DEV button could call it,
and the MCP's code runs in its own Luau VM, so requiring Device from there changes a copy, not the game. Studio's
device emulator needs clicks in Studio's own toolbar, which the MCP can't press (and they take the person's screen).

**Fix:** in `Device.luau`, inside `if RunService:IsStudio()`, listen to a workspace attribute and call `setPreview`:
`DevPreview = "phone" | "tablet" | "console"` ("" = off). The MCP sets it on the Server side during a playtest
(`workspace:SetAttribute("DevPreview", "phone")`); it replicates, and the HUD relays out at once. A live game never
reads it.

**Mind:** the preview changes the layout kind, not the screen size: on a big PC window phone-sized pieces look small,
and the overlap check measures corners on the PC window (a "bottom-right corner" warning can be a preview artifact).
For real sizes still use the emulator or a phone. Lesson: [phone-layout-and-preview](phone-layout-and-preview.md).

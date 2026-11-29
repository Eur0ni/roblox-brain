# A Studio test purchase: press Buy with a desktop click, then restart the playtest

**What happened:** Snow Day Shovelers, 2026-11-29. A full UI check needed one real test purchase. The shop's "View item"
opened Roblox's "Buy item" dialog ("This is a test purchase"), even in a local `.rbxl` built by Rojo with products of
another game. The MCP's `user_mouse_input` can't press its Buy button (the dialog is Roblox's own CoreGui). A desktop
click with `tools/desk-click/screen.ps1` did, but the first try missed: between two PowerShell calls the terminal came
back to the front, and the click landed on it.

Afterwards, clicks in the middle of the screen (where the dialog had been) stopped reaching the game's buttons: advent
doors 2 and 3 and the codes box ignored the MCP mouse (`MouseEnter` fired, `MouseButton1Down` never; `InputBegan` said
gameProcessed), while buttons outside that patch still worked. A new playtest cleared it.

**How:**
1. Click the game's own button that prompts (MCP mouse is fine), take a screen shot with `screen.ps1 shot` and find Buy.
2. Bring Studio forward and click in **one** command: `screen.ps1 front "<place>"; Start-Sleep -Milliseconds 500;
   screen.ps1 click x y`.
3. Check the grant from code (a boost attribute, the coins), and the thank-you toast.
4. Do the purchase **last**, or restart the playtest before testing more menus in the middle of the screen.

**Also:** in Studio, Roblox said the place owner's account owned all three game passes, so a fresh playtest started with
every `Pass_*` attribute true (and Double Coins on). Turn them off with a dev command before testing the shop as a buyer.

**Rule:** a test purchase is a person's click or a desktop click, never the MCP mouse; afterwards trust no "button does
nothing" in the middle of the screen until a fresh playtest shows it again. Related: `rojo-connect-with-a-desktop-click`.

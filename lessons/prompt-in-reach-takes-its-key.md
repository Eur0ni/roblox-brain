# A ProximityPrompt in reach takes its key first, and the nearest one on screen wins

**What happened:** Odyssey 9, 2026-12-01, the leaking pipe's repair (a first-person close-up opened by an E prompt).
Two faults with one cause, how Roblox hands a prompt's key out:

1. **E would not leave the close-up.** "Leave" was bound to E with `ContextActionService` at High priority. The
   key arrived (`InputBegan` showed it as already processed) and the binding never ran: the pipe's own "Repair"
   prompt was still in reach, and Roblox gives a prompt's key to the prompt before any game binding. The server
   ignored the second "open", so nothing happened at all. The keypad close-ups never showed it, because their prompt
   is out of reach or off while the keypad is open.
2. **E talked to a crew member instead of opening the repair.** The pipe hangs 7 studs up; its prompt sat at the
   crack. A crew member stands under it, and his "Talk" prompt at head height was nearer from everywhere a player
   stands to look at the pipe. With `Exclusivity = OnePerButton` only the nearest prompt per key shows, so E was his.
   Measured: a prompt that is off the screen does not compete. Looking up at the pipe with his head out of view,
   "Repair" showed although he was 2.4 studs away and the pipe's prompt 3.7.

**Fix:** 1. While a close-up is open, switch prompts off for that player and back on in the close-up's one clean-up
function: `ProximityPromptService.Enabled = false` in a LocalScript only affects that client, and it also removes
prompt bubbles from the close-up. 2. Hang the prompt on its own small invisible part just under the prop, near where
the player looks and as near to them as it can be (here 1.65 studs under the pipe, 0.9 out from the wall), not at
the effect's marker.

**Rule:** a close-up or menu opened by a prompt must not keep a key that prompt uses, or must switch prompts off
while it is open; test "leave" with the real key from where the prompt was pressed. A prompt on something high or
deep competes by distance with every prompt near the player's body: give it its own part close to the walkway and
check with a character standing beside the nearest talker. To test which prompt would answer, listen to
`ProximityPromptService.PromptShown` and flip `Enabled` off and on.
Related: [mcp-prompt-test-camera](mcp-prompt-test-camera.md), [prompt-inside-prop](prompt-inside-prop.md),
[physical-closeup-in-first-person](physical-closeup-in-first-person.md).

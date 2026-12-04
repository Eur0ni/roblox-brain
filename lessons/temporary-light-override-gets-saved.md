# A temporary light override gets saved by the code that saves Lighting to put it back

**What happened:** Odyssey 9, 2026-12-02.
- The light bridge ([lighting-rebuild-after-camera-jump](lighting-rebuild-after-camera-jump.md)) lifts `Ambient` for
  about 450 frames after a camera cut.
- The switch to Earth and the launch montage save Lighting's values, to put them back later.
- Inside the bridge window they saved the *bridge's* colour as the ship's own. The trip back then restored it for
  good: stuck for 822+ frames, and never faded.
- In the game, the path was "PLAY AGAIN" from the ending (ship → Earth → ship). Found by a test, not by a player.

**Fix:**
- The override keeps its state in a table (`newState`, `step(state, lighting, cameraPos, allowed)`).
- `release(state, lighting)` gives back the game's value, unless the game changed it meanwhile, and ends the window.
- Every piece of code that saves Lighting calls `LightBridge.releaseNow()` first.

**Tests:** spec tests step the override frame by frame on a stand-in Lighting, a plain table
`{ Brightness = 0, Ambient = ..., OutdoorAmbient = ... }`. They check that it:
- ends by itself;
- doesn't add up over 5 cuts in a row;
- lets a value the game sets meanwhile win;
- lets go before a save;
- does nothing when not allowed or in bright light.

Three planted defects were each caught.

**Rule (general):**
- Two systems that both "save, change, put back" the same property must agree on an order.
- Before adding a temporary override, search for every place that saves that property. Give the override a release,
  and call it there.
- Test the round trip (save → override → restore), not each half alone.

Related: [preview-light-saved-on-lighting](preview-light-saved-on-lighting.md), the same trap with a preview light.

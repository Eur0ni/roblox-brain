# Don't update the screen behind a reveal

**What happened:** in Airplanes, the egg window has a card per pet, and a card turns purple once you own
that pet. The server adds the pet the moment you buy, so the card changed as the egg started shaking. The
popup only covers the middle of the screen, so the shake already gave away which pet you got.

**Fix:** cards update only when the window opens and when the reveal popup has closed, never on the
attribute change. With an "Again" button, skip the update when it's pressed: the next pet may already be
added by the time the popup closes. See `updateCards` in Airplanes `src/client/Ui/EggMenu.luau`.

**Rule:** the server may decide right away, but everything the player can see must wait for the reveal.
Check the whole screen while it shakes: backpack counts, "!" badges, toasts and the pets following the
player can all give it away. Airplanes still shows the new pet following you a moment early when it goes
straight into a slot.

# The server checks that a character walked to where it acts

**What happened:** Snow Day Shovelers, 2026-11-25 (cheating check before launch). Digging used the character's
position on the server, never the client's word. But each client moves its own character, so a cheat can teleport it
anywhere and dig there, or step onto a street that isn't open for it yet.

**How (`Util/Moves`, Snow Day Shovelers):**
- `Moves.plausible(player, position)` compares the position with the last accepted one: the flat distance may be at
  most `Humanoid.WalkSpeed` (the server's value) x 1.5 x the seconds since then, + 10 studs. Height is ignored (jumps,
  falls). Each swing checks it before digging.
- A refused position does NOT become the new reference. Otherwise a cheat loses one swing per teleport; this way it
  keeps failing until walking that far could have taken that long.
- The server's own teleports (travel, sent back from a closed street, a new player's start) go through
  `Moves.teleport(player, cframe)`, which moves the character and resets the check; so does `CharacterAdded`. Then the
  first swing right after a teleport still works (tested: a new player's first swing).
- Test scripts that `PivotTo` from the MCP look like cheats too: use a dev command (`teleport x y z`) that goes through
  `Moves.teleport`.
- Places that open per player get a second check: digging on a street that isn't open for the player is refused,
  and a loop twice a second sends anyone found there back.

**Tested:** a client-side 80-stud teleport then a swing: +0 snow; 5 s later +1; travel then an immediate swing: +2.

**Vehicles (the Toy Plow Truck, same day):** a simple "drivable" truck is a tool that makes the server set
`Humanoid.WalkSpeed` to the driving speed (28) and `JumpHeight`/`JumpPower` to 0 while it's equipped (no hopping a
gate). The walk check reads the SERVER's WalkSpeed, so it follows by itself; it also stores the speed with each
accepted spot and allows the faster of then and now, so getting out of the truck isn't taken for a teleport (and
equipping can't be used to reset the check). A client changing its own WalkSpeed changes nothing on the server.

**Rule:** every server action that uses where a character is (digging, buying at a shop, a zone reward) checks that
it could have walked there, and every server teleport resets that check. Write down the actions left unchecked (ours:
selling at the truck) and why.

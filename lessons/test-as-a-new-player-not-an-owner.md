# Testing "as a new player" from an owner's account

**What happened:** Airplanes, 2026-11-21, timing a new player's first minutes in Studio. The owner's account got the
owners' free Auto Throw (it threw by itself on the sand) and, as a group member, the group pet at once (+60% Power and
Wins), so the first timings were too fast and the Robux offer on the sand looked "owned".

**Rule:** before timing anything as a new player, take the owner's extras away with the game's dev commands (in
Airplanes: `autoThrow false`, `groupGiftMember false`, `clearPets`, `setPass auto_throw false`), and write in the
report that you did. A Studio test without DataStore access starts from a fresh save every time, which is what you want.
Time with a scripted player that fires the game's own remotes (hold, let go, buy, rebirth) so the server's real clock
times every step, plus one pass by hand with the mouse to see what a player sees.

**2026-11-24, once new players spawn ON the sand:** the owner's free Auto Throw threw in the first second of every
playtest, before any dev command could switch it off, so "Throws" was already 1 (no "first throw" moments to see). The
reset that works: switch the extras off, **wait ~8 s for any plane still in the air to land** (a landing after the reset
counts a throw again), `resetProgress`, `tipsReset`, then `player:LoadCharacter()` for a fresh spawn. And: values a
BindableFunction (DevTools `getData`) returns are COPIES: changing them changes nothing; use a `setField` command, and
call something that refreshes the attributes after it (here `addWins 0`), or the client never hears of the change.

Related: `playtest-the-feel`, `game-length-play-it-dont-guess`, `nothing-before-the-first-core-action`.

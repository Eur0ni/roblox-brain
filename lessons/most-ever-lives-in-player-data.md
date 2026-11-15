# "The most you ever had" is saved with the player, not worked out from the board

**What happened:** the Most Power leaderboard was meant to show the most Power a player ever had.
The server only knew that number from its last write to the OrderedDataStore (every 2 minutes,
never in Studio), and the player's own stripe showed the current Power. After a rebirth (Power
back to 0) the row and the stripe fell back to the new, small number.

**Fix:** the saved data keeps the peak (`data.most.power`, `data.most.wins`), raised in the one
place each number grows (`Stats.addPower`, `Stats.addWins`) and once on load. The boards send and
show `max(peak, now)`; the client reads `MostPower`/`MostWins` attributes, not `Power`/`Wins`.

**Rule:** a number that is spent or reset (Power on a rebirth, Wins on a purchase) needs its own
saved "most ever" field if anything shows a record. Test it by resetting right after a gain, in
Studio, where the stores are off.

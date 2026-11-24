# Sizing a round by "power": count damage against health, and calibrate in the same setup

**What happened:** Grass game, 2026-11-24. The field's size came from the cutting power on the server (each tool's
Power, measured on 1-health grass, scissors = 1). Rarer fields have 2-3 health a tuft. Scissors take 1 a cut, a lawn
mower 3, so on a Flower Field a mower clears a tuft in one pass where scissors need two: a new player with a lawn
mower ended Flower Field rounds in 2 minutes instead of 4. Then the tools' Power turned out to be measured with bots
without bags, while the size table was tuned with bots that walk to containers: 10 lawn mowers or tractors made
2.7-2.8 minute rounds. And a rarity's smaller, tougher field, tuned with scissors (who spend most of their time finding
grass), was twice the work for tractors (held back by their damage): 5.8 minutes on a Purple Field, 2.9 on a Green
Lawn.

**Fix:** a cutter's power on a field = Power x min(damage a cut, health a tuft). Where the grass gets tougher with the
power (past the largest field), raise the health until it holds the power at that health (power only grows with
health, so it settles in 2-3 steps), and there fade the rarity's extra work out. Re-measure Power in the same setup
the table was tuned with. All rounds then landed at 3.3-3.5 minutes.

**Rule:** when strength and toughness both scale, a strong tool's lead grows on tough targets: put damage against
health in every "power" sum, and calibrate every number in the same test setup as the table it feeds. Time one round
per strong tool and per rarity before trusting the formula. Related: `game-length-play-it-dont-guess`.

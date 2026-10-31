# A buy pad that appears under a player buys itself

**What happened:** after a purchase, the next pad appeared right where the player stood, touched
them and bought itself. With quest rewards this chained through many items at once.

**Fix:** new pads ignore touches for their first second (`PAD_ARM_SECONDS`), so the player has to
step off and on again.

**Rule:** every touch trigger gets an arm delay and a per-player cooldown.

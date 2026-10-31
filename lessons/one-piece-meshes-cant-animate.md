# One-piece meshes can only slide and tilt

**What happened:** bats made from one mesh "moved weirdly": you can't flap a wing that's part of
the body. Store bats were tiny, blocky or broken, and AI-splitting a bat cut the wings into
scraps.

**Fix:** build the creature from separate parts hinged with attachments (a body and one wing used
twice), and swing the parts on the client.

**Rule:** anything that must move in pieces (wings, doors, lids, jaws) needs separate parts or a
rigged model with bones. Check that before choosing a model.

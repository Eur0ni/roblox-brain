# A throw drawn on the client needs an aim point, not a hitbox

**What happened:** a design brief for a new target in Airplanes asked for an invisible, non-colliding hitbox part, the same size on
every target, so that aiming stays fair. The game has nothing that could touch such a part. Planes at the stations are anchored
copies on each player's own screen, moved every frame, and the server pays by where the player stands. The part would have done nothing.

**Fix:** every target has a `HitPoint` attachment, and planes fly to it. A new target only has to put its `HitPoint` and its
bullseye at the same height and size as the others. Check it in a playtest by reading every model's `HitPoint.WorldPosition.Y`.

**Rule:** before adding a part from a brief, find out how the game decides a hit. If the server already decides and the client only
draws, the shared thing is a point in the model, and an extra part only adds something to keep in line. Say so plainly in the
reply, since the person asked for the part.

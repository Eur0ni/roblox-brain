# A second game in Studio: build its place with Rojo, connect on its own port, never the other game's

**What happened:** Grass game, 2026-11-22. The new game existed only as a GitHub repo (no place file). `rojo build -o
grass.rbxl` made a place with every script in it, which opened in Studio next to +1 Paper Planes. After `rojo serve`
(port 34875 in the project file), the Rojo plugin popped up "Project 'Airplanes' is serving at localhost:34872. Would
you like to connect?" (another `rojo serve` was still running for Paper Planes). Pressing Connect there would have
synced Paper Planes' scripts into the grass place.

**Fix:** press Dismiss on that popup, click the port box in the Rojo panel, type the new game's port and press Connect.
The Accept list then names the project ("Sync changes for project 'grass-game'"): read the name before Accept.

**Rule:** every game gets its own `servePort` in `default.project.json`. A brand-new game starts from
`rojo build -o <name>.rbxl` (place files are git-ignored). When Rojo offers to connect, check the project name and port
first. Related: `rojo-connect-with-a-desktop-click`.

Again in Tidewright (2026-11-29, Odyssey9 serving on 34872): the first click on the port box only focused the Rojo
panel and the typing went nowhere; click the box a second time, then select all and type the port. Look at a cropped
screenshot of the box before pressing Connect.

Again in Tidewright (2026-11-30): the plugin REMEMBERS the last port, and it is one plugin for every game. After
Odyssey 9 had used it, Tidewright's box said 34872; the person pressed Connect and said "connected". A TCP connection
from Studio to a port proves nothing (the plugin also asks other servers for their project name): check a synced
script's `Source` in Studio (`rojo-check-source-before-playtest`). Also check `rojo serve` still listens on your port
before Connect: Tidewright's had stopped while the other game used Studio, and the plugin only said "Couldn't connect".
When two games take turns in Studio, tell the other session to set the box back to its own port.

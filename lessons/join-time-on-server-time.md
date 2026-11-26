# Time a join with the server's clock, and measure before you "fix" streaming

**What happened:** Snow Day Shovelers, 2026-11-26, the task "make the time from joining to the first swing as short as
possible". A client timeline built on `time()` said a new player was ready 1.3 s after joining. Roblox's join probe
(wall clock, from the Studio network-simulator guide) said 2.7 s for the same run: `time()` doesn't keep up while the
game is still loading. Then `player:RequestStreamAroundAsync(newPlayerSpot)` was added before moving new players there,
as `streaming-teleport` suggests. Under the simulator's 4G preset it made the move **2 s later** (3.1 s instead of
0.9-1.0 s), and no run had frozen without it: the whole map (1,164 parts) sat inside the default 1,024-stud target
radius, so it all streamed right after the load. It was taken out again.

**How to measure:**
- The server stamps `player:SetAttribute("JoinedAt", workspace:GetServerTimeNow())` at PlayerAdded. The client marks
  each step with `workspace:GetServerTimeNow()`: game loaded, character, the save (a currency attribute), the world
  drawn, a new player moved to their start, and how long `player.GameplayPaused` was true (frozen by streaming). It
  prints one `[Join]` line at the first core action, so a phone shows it too (`/console` in the chat).
- In Studio: the network simulator (`settings().Network`; 4G = 45-55 ms each way, jitter, 0.4-0.5% loss; there is no
  bandwidth limit and the PC has every mesh cached, so a phone adds downloads). Read the knobs first and put them back
  after. Several runs: a lost packet resent makes some runs 1-2 s slower (here the character reached the client 1 s
  after the server had moved it). That's Roblox, not your code. Server-side timestamps show which side waited.

**Rule:** time a join with server time, never `time()`. Add streaming requests only after a run shows
`GameplayPaused`, and never make a move wait for one when the map already fits the target radius. Count what every
phone downloads while loading: ReplicatedStorage held 461 instances and 302 different meshes that only the map
builder used. Related: `phone-first-load`, `streaming-teleport`, `nothing-before-the-first-core-action`.

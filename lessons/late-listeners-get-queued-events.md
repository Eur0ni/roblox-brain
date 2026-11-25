# A test listener connected late still gets the earlier events

**What happened:** Snow Day Shovelers, 2026-11-25. A test counted `Scooped` events from the moment its listener was
connected, and got one more than the snow gained since then. Roblox queues a RemoteEvent's events while the client has
no listener and delivers them all when the first one connects. The first swing, made before the listener existed,
was counted too.

**Rule:** when nothing in the game listens to a remote yet (no UI), a test listener first receives everything sent
so far. Count from a value (an attribute) taken at the start, or connect the listener before the action. The same
goes for toasts: the first listener gets every old `Notify`.

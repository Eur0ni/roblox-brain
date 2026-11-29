# In an MCP script, put a new container in the place BEFORE moving things into it

**What happened:** Odyssey 9, 2026-11-29. A Studio-connection script made a Folder, fixed each imported module and
moved it into the Folder, and parented the Folder to the Workspace at the end. It failed on the second module. The
first module (A0) was already inside the Folder, which was never parented: the module was gone, and it had to be
imported again (with an upload).

**Why:** the usual rule (set properties before `Parent`) is for new instances you build. When a script MOVES existing
content into a new container, an error half-way leaves that content inside a container nobody can reach.

**Rule:** for scripts that move existing things, parent the container first (`folder.Parent = workspace`), then move
items into it. Make the fix-up re-runnable (skip what is already done, e.g. a part already renamed), so a second run
after an error doesn't apply a move twice.

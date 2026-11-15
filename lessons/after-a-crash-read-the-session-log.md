# After a crash: read the last session's log before doing anything

**What happened:** on 2026-11-15 (Airplanes) the laptop shut down in the middle of a session. The new session knew
nothing: Git showed one changed doc and no hint of what was half-done on a website.

**How to find where the work stopped:**
- Claude Code keeps every session as a file: `~/.claude/projects/<the project's folder name>/<id>.jsonl`. The one
  changed just before the crash is the one that was cut off.
- A small Node script that prints every user message and the last 40 steps (the assistant's text and the names of its
  tool calls) shows the task, the decisions made on the way, and the exact step it died on. Don't read the file
  whole: it is many megabytes.
- Decisions said in chat are **only** in that log until they reach a doc. Here: a new price ladder agreed minutes
  before the crash.
- Then check the outside world, not the log: what the website really has now (the log says what was tried, not what
  worked).

**Before going on:**
- Commit and push whatever survived on disk, first.
- The scan that looks for half-written files can itself freeze a laptop that is short of memory. Keep checks light,
  and look at free memory when "the PC is slow" comes up: one game can hold most of it.
- Don't start Studio or Rojo for a test while memory is short. Write the code, say plainly that it is not tested, and
  put the test steps in the roadmap and the pull request.

**The rule:** decisions and ids go into a doc and to GitHub the minute they exist, not at the end of the task.

# A scratch script with yesterday's name: the Write failed, the old script ran

**What happened:** Tidewright, 5 Dec 2026, a long session (two context summaries). A new edit script was written as
`scratchpad/whalesync.js` and run with `node` in the same message. The Write failed ("File has not been read yet":
a file of that name already existed from an earlier part of the session), so `node` ran the **old** `whalesync.js`.
That one edited the main checkout's `art/production/ambient-whale/controller/` instead of the worktree. Its own
guard (`if (s.includes('atTime')) return s`) made it rewrite the files unchanged, so `git status` stayed clean, but it
could have overwritten approved work on another branch.

**Fix:**
- Give every task's scratch scripts a fresh prefix (`q23_whalesync.js`), never a generic name (`fix.js`, `edit.js`).
- Never run a script in the same message as the Write that creates it: read the Write's result first.
- Put the target folder in the script as one constant at the top, and print it, so a wrong target shows at once.
- After a surprise, check the other checkout too: `git -C <main checkout> status --short -- <path>` and
  `git diff --stat`.

Related: [[edit-through-script-files]], [[commit-only-your-paths]].

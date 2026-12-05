# Artifact pictures must come from a folder the session may read

**What happened:** Odyssey 9, 2026-12-04. The session was started in one git worktree (Odyssey9-crew), and the
playtest screenshots were committed in another (Odyssey9-phasec). `publish_files` refused them: "only files this session
is allowed to read can be attached". Nothing was published.

**Fix:** copy the pictures into a folder inside the session's working directory, attach them from there, then delete the
copies. Don't commit them twice. Or the person adds the folder with `/add-dir`.

**Rule:** with several worktrees, artifact uploads only see the session's own folder (and added dirs). Plan the copy
step instead of retrying.

Related: [[mcp-upload-approved-folders]] (the same idea for Studio uploads).

**Also (Tidewright, 2026-12-05):** a multi-file artifact holds at most 512 files. A republish failed with "manifest
exceeds 512 entries". Compare the live file list (list_files) with what the new index.html still references, and
pass the unreferenced paths in `remove` in the same publish_files call. Upload only the files whose sha256 changed.

# Bigger edits on Windows go through a script file

**What happened:** Airplanes (2026-11-14 to 17), Git Bash through the Bash tool. Inline edits kept failing:
`node -e '...'` and `node - <<'EOF'` with apostrophes, backticks or quotes inside gave "unexpected EOF while looking
for matching quote" or a JS syntax error; a regex in a heredoc lost its backslashes (`heredoc-eats-backslashes.md`); a
command that went through PowerShell and Bash at once broke its own quotes.

Also: `docs/ROADMAP.md` and most tracked text files are CRLF in the working copy, so a multi-line "find this block"
that assumes LF doesn't match. And there is no Python (`python` is the Microsoft Store stub).

**Fix:** write a small Node script with the Write tool (into the scratchpad), then run `node <path>`. In it: read the
file, remember whether it had `\r\n`, replace on LF text, throw if an anchor is missing, write back with the same line
endings. Single-line changes can use the Edit tool.

**Rule:** never edit through two layers of quoting. Anchors must exist (throw if not), line endings stay as they were,
and a half-applied multi-file edit while Rojo serves is worse than a failed one.

**Also (2026-12-04, Tidewright):** a Windows path inside a JS template literal loses its backslashes:
`"$HB\m3.jpg"` became `"$HBm3.jpg"` (`\m` is an escape), so the anchor never matched. Tag every
literal that holds a path with `String.raw`; the throw-if-missing check caught it before anything was written.

# A regex written through a Git Bash heredoc lost its backslashes

**What happened:** Airplanes (2026-11-15). A patch script was written with `cat > file <<'EOF'` and held JavaScript
with a regex inside a template string. In the patched file `/I:\s+(-?[\d.]+)/` had become `/I:s+(-?[d.]+)/`: it
matched nothing, a loudness reading came back empty and the first render was 4 dB too loud. The script itself said
"patched" and passed a syntax check.

**Fix:** write script files with the Write tool, not a heredoc. After a generated edit, grep the line that matters.

**Rule:** anything with backslashes (a regex, a Windows path) never goes through a heredoc or through two layers of
quoting. And a check that prints a number is worth more than "syntax ok": look at the number.

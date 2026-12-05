# A regex written through a Git Bash heredoc lost its backslashes

**What happened:** Airplanes (2026-11-15). A patch script was written with `cat > file <<'EOF'` and held JavaScript
with a regex inside a template string. In the patched file `/I:\s+(-?[\d.]+)/` had become `/I:s+(-?[d.]+)/`: it
matched nothing, a loudness reading came back empty and the first render was 4 dB too loud. The script itself said
"patched" and passed a syntax check.

**Fix:** write script files with the Write tool, not a heredoc. After a generated edit, grep the line that matters.

**Rule:** anything with backslashes (a regex, a Windows path) never goes through a heredoc or through two layers of
quoting. And a check that prints a number is worth more than "syntax ok": look at the number.

**Also (2026-12-05, twice in one evening):** Node edit scripts written through a heredoc held Windows paths inside
template strings. The heredoc left single backslashes, and Node refused to parse a backslash before a digit
("Octal escape sequences are not allowed in template strings"). Write the script with the Write tool; inside it,
build backslashes with `String.fromCharCode(92)` or tag the text with `String.raw`.

# Backticks inside a one-line node -e ran as shell commands

**What happened:** Odyssey 9, 2026-12-01. A `node -e "..."` edit in Git Bash contained Markdown backticks
(`Assets.Crew.ANVIL_V2`, `assets/Crew/ANVIL_V2.rbxm`). Inside double quotes Bash treats backticks as command
substitution: it tried to run the names, including executing the .rbxm file as a script (harmless errors), and the
sentence was saved with the names blanked.

**Fix:** the sentence was restored through a small script file.

**Rule:** any edit text with backticks, quotes or dollar signs goes in a script file (Write it, then `node <file>`),
never inline in `node -e` or a heredoc ([heredoc-eats-backslashes](heredoc-eats-backslashes.md)).

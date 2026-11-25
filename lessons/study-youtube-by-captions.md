# Study YouTube by captions, not by watching

**What happened (25 Nov 2026):** Jakub wanted Claude to study the top 20 videos on six Roblox topics (120
videos). Watching each one through the video skill would have meant 120 Gemini calls and hours of frames.

**The fix:** `yt-dlp` does it all for free. Search with `ytsearch50:<query>` and print
`id|views|duration|channel|title`; keep the 20 most viewed between 2 and 60 minutes; download only
English captions (`--skip-download --write-auto-subs --sub-langs "en.*" --sub-format vtt`); strip the
timestamps and repeated lines into plain text. 118 of 120 had captions, about 290k words, done in
minutes. One reader per topic then wrote ranked notes. Result: `research/youtube-study/`.

**Traps:**
- `--flat-playlist` is fast but sometimes gives `NA` for every view count; then run the search without it.
- Search results drift off-topic (horror guides, beginner scripting); drop them by title before picking.
- The raw `.vtt` files are about 13× bigger than the text; keep only the text.
- Many "how I made $X" videos sell courses or templates. Trust Roblox's docs over YouTube for numbers
  like the Kids/Select gate.

**Rule:** to learn from many videos, read their captions. Use the video skill (frames) only when the
picture matters: UI layouts, animation, game feel.

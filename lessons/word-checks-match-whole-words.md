# A "this word must not appear" check matches whole words

**What happened:** Odyssey 9, 2026-12-02. A test made sure no line on Earth names the monster ("Kie") before the
player meets it. It searched each line for `kie` as plain text and failed on "ROOKIE! Get it off me!". The game was
right and the test was wrong.

**Fix:**
- Lower-case the line, then match the word only between non-letters with Luau's frontier pattern:
  `string.find(text:lower(), "%f[%a]" .. word .. "%f[%A]")`. It also matches at the start and end of the line.
- Worth adding next time: a few real lines that must pass ("ROOKIE", "cookie") and some that must fail ("Kie",
  "the KIE.").

**Rule:** a banned-word check matches whole words. Give it one line that must pass and one that must fail, or a
plain-text search will fail on harmless words that only contain the banned one.

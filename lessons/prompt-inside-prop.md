# A ProximityPrompt inside a big prop never shows

**What happened:** prompts on parts buried inside a large model never activated, because the
line of sight to the prompt was blocked.

**Rule:** put the prompt's part outside the prop's surface (or set
`RequiresLineOfSight = false`), and test from the walkway that it shows.

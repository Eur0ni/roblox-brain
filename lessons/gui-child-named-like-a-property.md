# A GUI child named like a property can't be reached with a dot

**What happened:** Grass game, 2026-11-22. A debug panel button was named "Style". From the MCP,
`Holder.Switches.Style.Text` failed with "Text is not a valid member of Enum.FrameStyle.Custom": `Switches.Style` is
the Frame's own `Style` property, not the child.

**Fix:** renamed the button "CutStyle"; `FindFirstChild("Style")` also works.

**Rule:** never name a child like a property of its parent (Style, Size, Position, Name, Parent, Visible...). The game's
own code may hold the button in a variable and never notice; the MCP and click paths (`instance_path`) do.

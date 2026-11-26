# A 3D label hidden by its own island, and the MCP picture that left the fix out

**What happened:** Tidewright, 2026-11-26. Island names (BillboardGui on each island) were drawn half-hidden: from a
high camera the island's near edge is closer than the label's point above its middle, so the island covered the
label's left half. `AlwaysOnTop = true` fixes that, but then the labels were missing from `screen_capture` pictures
taken in a playtest, while the instances were there, enabled, with text (checked from code). Labels without
AlwaysOnTop did show in the same pictures. Seen once, not confirmed on a real device yet.

**Fix:** labels a high camera looks down on get `AlwaysOnTop = true` (lifted a few studs above the model). Check them
from code (Enabled, text, TextBounds, MaxDistance against the camera distance), not from an MCP picture.

**Rule:** an MCP picture that lacks an always-on-top BillboardGui doesn't prove it's missing. Related:
`mcp-capture-no-viewports`, `few-pictures-and-where-they-land`.

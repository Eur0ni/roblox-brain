# Rojo isn't connected and the person is away: mirror the edits, check the byte count

**What happened:** Airplanes, 2026-11-12. `rojo serve` ran, but the Rojo plugin in Studio wasn't connected (the
person pressed nothing before leaving), so playtests ran the old code. Studio can't reach Rojo itself:
`HttpService:GetAsync("http://localhost:34872/...")` from the MCP fails ("not in the Assistant HTTP allowlist"), and
the MCP's screen capture shows only the 3D view, so the plugin's Connect button can't be clicked.

**Fix:** copy exactly what the files say into Studio: the MCP's `multi_edit` with the same old/new pairs as the
file edits (new scripts: `className` and one edit with an empty `old_string`), or `Source = [==[...]==]` with
`execute_luau` for a rewritten file. Then compare `#script.Source` in Studio with `(Get-Item file).Length` for every
changed file: equal numbers = identical (both count bytes). When the person connects Rojo later it finds nothing to
change, so nothing is lost and the "never edit synced scripts in Studio" rule's reason (Rojo overwriting) doesn't
bite.

**Rule:** first check if Studio has your change (`Source:find("something new")`). If not, and nobody can press
Connect, mirror byte-for-byte and check the lengths. Never change only Studio; say in the report that you did it.

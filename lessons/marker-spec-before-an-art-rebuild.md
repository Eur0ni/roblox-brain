# Before an art rebuild, a spec that checks every marker the scripts use

**What happened:** Odyssey 9 (2026-12-01), before the Earth areas were rebuilt in Blender. The story scripts find
everything with `FindFirstChild(name, true)`: spawn points, prompt holders, zones, ring centres, a patrol route, seats.
They also rely on a few less visible things:
- the locker's own children `LockerSuit`/`LockerHelmet`, hidden once you suit up (direct children only);
- a flash target that must sit inside the Kie model (the ray has to hit it);
- a door found by tag plus a `DoorId` attribute.
A missing or renamed one breaks a step silently, with no error. Only the config values had tests.

**Fix:**
- `EarthMarkers.spec`: per area, every name with its class, the required parent, the tags and the attribute.
- `problems(root, names, class)` returns a list, so `expect.deepEqual(list, {})` names exactly what's missing.
- Each check skips when the map isn't in the place.
- Proved it in a playtest: renaming two markers made it fail, and restoring them made it pass.
- The rebuild's checklist says: run `runTests` twice per area.

**Rule:** before art replaces a gameplay map, write down the names the code needs as a spec, not only as a document.
Show that it fails by breaking a name once. Tell the person doing the rebuild about the less obvious ones (parent,
tag, attribute) before they start.

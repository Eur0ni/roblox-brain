# An import builder moves the originals aside; it never destroys them

**What happened:** Odyssey 9, 2026-12-02. The prepared builder for the Blender prep room (`tools/HeroPrep`) destroyed
the old suit boxes in the locker and every old light. Hiding wasn't enough: the story's `showLockerSuit(true)` makes
those names visible again, giving two suits. But destroyed meant a failed or rejected import couldn't be undone in the
place: only a full BuildWorld brought the room back.

**Fix:**
- Parts that must leave the gameplay names move to a ServerStorage backup folder.
- Hidden parts keep their old Transparency, CastShadow, CanCollide and CanQuery in attributes.
- Old lights are switched off, not destroyed.
- `revert()` puts the same parts back. `run()` reverts first, so it is idempotent.
- `run()` wraps the import in a `pcall` and undoes it on failure.
- A backup left from an older, rebuilt map is dropped, so the suit is never doubled.
- A ServerStorage attribute switches the import off for BuildWorld.
- The spec runs the whole cycle on a fake room in ServerStorage, never on the real map: import, import again, undo
  (the same instance back), a failure on purpose, a rebuilt map.

**Rule:** a builder that changes an existing area must be able to undo itself exactly. Prove it with a test on a copy.

# Studio work is lost if the place isn't saved

**What happened:** Studio was reopened without saving and built work was lost.

**Rule:** the map must always be rebuildable from `tools/` (and props from the `.rbxm`), so the
place file is never the only copy. After building in Studio, remind the user to press Ctrl+S.

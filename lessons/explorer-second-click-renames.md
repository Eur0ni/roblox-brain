# A second click on a selected Explorer row starts a rename

**What happened:** Odyssey 9, 2026-12-01, a desk-click Save to File. The model was already selected (from code); a left
click on its row before the right click opened the rename box. Later, Explorer's context menu would not open at all
on a Rojo-synced model nor on a plain copy in that Studio session (three tries).

**Fix:** Escape cancelled the rename (checked the name from code). After three failed right clicks, stopped and used a
fallback (the previous model file, which already worked).

**Rule:** select from code (`Selection:Set`), then right-click only, never left-click a selected row. If the menu
won't open after three tries, stop and fall back; check names and saved files from code after every desk click
([explorer-search-stale-after-rename](explorer-search-stale-after-rename.md)).

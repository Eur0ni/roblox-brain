# Uploading thumbnails on the Creator Dashboard through the browser

**What happened:** on 2026-11-15 (Airplanes) Claude set up the game's page through the owner's Chrome. The thumbnails
would not upload: the file was put into the page's file box, nothing happened, and no error showed. It cost two
sessions. The game window was also in front of Chrome, so every screenshot of the page timed out.

**The fix:**
- The page only takes a file **after its own Upload button was pressed**. Pressing it opens the computer's file
  picker, which the browser tools can't use. So first make the picker harmless, in the page:
  replace `HTMLInputElement.prototype.click` (and `showPicker`) with a function that does nothing for `type=file`.
  Then press "Upload thumbnails" with `button.click()`, and only then give the file box its file.
- **Home Page tab:** takes several files at once.
- **Experience Detail Page tab** (the pictures on the game's page): **one file at a time**, about 10 seconds each. Wait
  until the Upload button is no longer greyed out before the next one.
- **The newest picture goes on top.** To get 1, 2, 3 ... upload them last to first, or reorder after.
- Reordering works with the keyboard: focus a row's drag handle, Space, arrow keys, Space, then **Escape and wait 2
  seconds** before the next row (a ghost row stays in the list until then and shifts every index). Find rows by their
  picture id, not by position. Then press Save Changes.
- With Chrome hidden behind another window, screenshots time out but the page still works. Read it as text instead
  (`document.body.innerText`, the rows of a table) and click by element, not by picture.
- **Check your work by reading it back:** the passes, products and thumbnails as the dashboard lists them (names, ids,
  prices) against the game's config. Two pictures can be compared without seeing them: shrink each to 4x3 pixels and
  compare the colours. That found a duplicate left by the first try.
- Deleting a thumbnail asks "permanently delete?". That is the owner's click: leave it and tell them.

**The rule:** when a web page ignores a file, look at what its own button does before the picker opens. And read back
everything you made on a dashboard before saying it is done.

# Merging an old pull request can leave code in twice

**What happened:** in Airplanes, a 2-day-old pull request ("Target 2: shown 1.1x bigger") was
updated from `main` twice and then merged. Meanwhile `main` had got the same feature in another
spot of the same function. Git merged both copies without a conflict, because they were on
different lines. So every target with a scale was scaled twice (1.21x and 1.74x instead of 1.1x
and 1.32x). The same merge also put an old roadmap paragraph back over newer "done" lines. That
was a conflict settled by keeping the branch's side. Nobody saw it until the next session read
the diff.

**Fix:** removed one copy (the second `local scale = ...` in the function was the clue), put
the roadmap lines back, and made a small fix pull request.

**Rule:** after merging an old pull request, or updating one from `main`, read
`git diff <main before>..<main after>`. Look for:
- the same feature twice: a repeated block, or a second `local` with the same name in one
  function (Luau lets it shadow the first without a warning)
- docs or config lines going back to older text (ticked boxes turning back into to-dos, old
  numbers)

When a conflict comes up in a file both sides changed, keep both sides' new parts. Don't take
one whole side.

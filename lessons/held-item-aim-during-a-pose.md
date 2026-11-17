# A held item points where the forearm points: aim it in world space during the move

**What happened:** Airplanes (2026-11-17), the whole-body throw. With the hand by the ear in the wind-up, the paper
plane welded in the fist pointed backwards over the shoulder: its nose follows the hand, and the forearm points back.
It read as "holding it wrong" in every picture.

**Fix:** while the move plays, change the hold weld's `C0` on each client (the server's weld is untouched, so it costs
no traffic). Keep the grip point in the fist and give it a world rotation:
`C0 = hand.CFrame:ToObjectSpace(CFrame.new((hand.CFrame * c0).Position) * aim)`, blended with the move's weight
(`c0:Lerp(aimed, w)`). `aim` = nose down the lane, tipped up a little. One frame of lag on the hand is fine. If
another script sets that `C0` every frame (a bob), let it ask for the aimed value instead of fighting it
(Airplanes `PlaneBob.luau` → `ThrowAnim.holdC0`).

**Rule:** when an avatar pose moves a held item, check where the item points in the contact sheet, not only the hand.

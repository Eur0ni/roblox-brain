# AI diplomacy did nothing until we counted where offers got lost

**What happened:** Tidewright, 2026-11-27. AI captains could make peace, ask each other for help and betray.
In the seat-split test (pact users against loners, 400 matches) pact users won only 45%, and changing the
`Balance.AI` chances barely moved it (46-53%). Counting every step showed why: about **20 help asks a match, 0.67
agreed**. The spec's answer rule ("decline if any non-partner ship is next to my helper ship") is true for almost
every ship mid-match, so help, the main lever, almost never happened.

**Fix:** a counter for each step of the offer funnel in the test harness (asks sent, asks to loners, agreed, kept).
The answer rule became "decline only if my helper guards a threatened harbor, or faces 2+ ships"; asks also count a
race for an empty island next to a rival ship. Agreed help went 0.67 -> 1.67 a match, pact users won 57%, and all the
other bands still passed.

**Rule:** when an AI mechanic "has no effect", count its funnel (offered, answered, agreed, carried out) before
tuning chances. One strict condition upstream silences everything after it. Tune AI policy, never the game rule, to
fix it. Keep the harness as a module (`Tests/BotMatch`) so a temporary probe spec can reuse it, and delete the probe.

# Robux upgrades bought in steps: turn a wrong purchase into credit

**What happened:** on 2026-11-15 (Airplanes) the owners wanted Power and Wins boosts bought one after another: x2, x4,
x8, x12, x16, x20, x24, each dearer than the last (20 to 500 Robux). Each step is its own developer product.

**The trap:** the client opens the purchase prompt, so a cheat can open the prompt for **any** product.
- "A purchase gives that step" lets them buy the top step alone, for a third of the ladder's price.
- "Every purchase moves you up one step" lets them buy the cheapest step seven times.
- "Ignore a wrong purchase" takes Robux and gives nothing, which also hits an honest double tap.

**The fix** (`RobuxSteps.luau` in Airplanes; written on that day, its Studio playtest was still to do):
- Save two numbers per ladder: the step you stand on, and credit in Robux.
- A purchase of your **next** step moves you up one. A purchase of **any other** step adds its price to the credit.
- After every purchase, credit pays for the next steps while it covers them.
- So the top step always costs the whole ladder, and no Robux are ever lost.
- Use the prices in the config for credit, never a price from the client.
- The shop shows one card per ladder: the next step, with "You have x2. Get x4 for ever!", and MAX at the end.
- Say in the text that a step **replaces** the one before. x4 after x2 is x4, not x8.
- Product keys go to the dashboard and analytics: never rename one.

**The rule:** for anything bought in order, decide what a purchase out of order does before writing the grant. Credit
is the answer that is fair to the player and closed to cheats.

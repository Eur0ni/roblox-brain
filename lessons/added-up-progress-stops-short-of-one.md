# Progress added up in small steps stops at 0.9999999999999999

**What happened:** Odyssey 9, 2026-11-30. A repair step fills from 0 to 1 as the player drags: the client sends small
amounts, the server adds them and finishes the step at `progress >= 1`. One step never finished. The gasket sat fully
pushed in, the server's number read 0.9999999999999999, and `math.min(1, progress + amount)` had nothing left to add
because the client had already sent everything it thought was needed. Many small uneven amounts rarely add up to
exactly 1 (numbers in Luau are binary fractions, like 0.1 ten times). The tests passed: they fed the state in a few
large even steps, which do land on 1.

**Fix:** treat "as good as 1" as 1 right where the number is added up:

```lua
self.progress = math.min(1, self.progress + allowed)
if self.progress > 0.999999 then
	self.progress = 1
end
```

On the client, a part held at its end tops itself up (`if busy and amount >= 0.97 then work(1 - amount)`), so a
player never has to find the last hair. And a test now feeds one step in many small amounts and expects "done".

**Rule:** never wait for a sum of fractions to equal a whole number. Snap it at the place it is added, and give every
"fills up to 1" rule a test that fills it in many small uneven steps, the way real input arrives, not only in halves.
Related: [rolling-counter-rounds-like-its-end](rolling-counter-rounds-like-its-end.md).

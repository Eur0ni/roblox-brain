# A client setting at start misses what streams in later (island names in the harbor)

**What happened:** Tidewright, 6 Dec 2026. The board's island names (always-on-top BillboardGuis) floated over the
horizon behind the harbor's welcome line. The fix hid them at client start unless a match was running:
`WaitForChild("Bay")`, `WaitForChild("Islands")`, then disable every `Label`. Studio Play said "21 / 21 names showing"
in the harbor anyway. The `Islands` folder had arrived, but none of its island models yet (StreamingEnabled; the models
are Persistent, which only means they are never streamed **out**), so the loop disabled 0 labels and the 21 that came
a moment later kept `Enabled = true`.

**Fix:** keep the wanted state in a variable and apply it to late arrivals too:
```lua
list.DescendantAdded:Connect(function(d)
	if d:IsA("BillboardGui") and d.Name == "Label" then
		d.Enabled = labelsOn == true
	end
end)
```
Then check in Play from the client after a wait (the probe counted 0 / 21 in the harbor, 21 / 21 in a match). The same
goes for any client-side look change (transparency, lights, decals) on streamed parts.

Related: [[streaming-teleport]], [[join-time-on-server-time]].

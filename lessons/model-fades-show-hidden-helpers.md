# A whole-model fade makes the invisible helper parts visible: mark them before the first fade

**What happened:** Tidewright, 2026-12-17. Every close-up ship wearing a cosmetic banner had a plain grey box on top
of its mast. The banner is a skinned model; its `RootPart` (a 2 x 2 x 1 Part, `Transparency = 1` in the asset) holds
the bones. The board fades ships in and out by setting `Transparency` on **every** `BasePart` of the model, skipping
only parts with an `AlwaysHidden` attribute. The ship's own root had that attribute; the banner's clone did not, so
the first fade set it to 0 and the helper block appeared. Seen only at the closest zoom, so nobody spotted it for
weeks; found with a probe that listed the solid parts above the deck near the camera.

**Fix:** when a model is cloned in, mark every part that arrives invisible (helper roots, hit boxes, mounts) with the
same attribute the fades skip:

```luau
for _, p in copy:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency >= 0.99 then
		p:SetAttribute("AlwaysHidden", true)
	end
end
```

**Rules:**
- Any code that fades a whole model must skip a marked set, and every builder that adds parts to such a model must
  mark its helpers (or the fade must remember each part's own starting transparency and scale from it).
- Skinned meshes (banners, flags, creatures) always bring a root part: check it after a fade, not only after import.
- To find a stray box: list the solid parts (`Transparency < 0.4`, size over 0.4) above a height near the camera's
  focus with their full names. A screenshot tells you a box is there, the list tells you whose it is.

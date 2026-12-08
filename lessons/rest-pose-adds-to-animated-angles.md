# A rest pose adds to the angles the code turns

**What happened (Tidewright Kraken, Q28, 8 Dec 2026):** the Blender model got a new rest pose in which the arm roots
already curve up about 24 degrees. The game code still lifted each arm bone by -58 degrees, tuned for the old, flat
rest pose. Bone angles in code are added on top of the rest pose, so the roots stood nearly vertical. With the
mantle's back breaking the surface in the middle of them, the Kraken read as a giant orange spider in game, though
every render looked right.

**Fix:** after any change to a rig's rest pose, re-tune the angles the code applies (here the lift went from -58/-8/46/74
degrees to -22/-4/34/52, the sunk pose deeper, the body lower), and judge the result **in game**, from real-time frames,
not from the Blender renders of the rest pose. For a many-armed creature: let only a few arms surface, mostly on one
side, keep the body under the water, and never show a full ring of arms around a hump: that is the spider silhouette.

Related: [[check-an-animation-without-uploading]], [[solve-poses-by-forward-kinematics]].

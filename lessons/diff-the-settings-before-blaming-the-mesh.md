# A look changed between two renders: diff the settings before blaming the mesh

**What happened:** Tidewright, Q13-Q14 (2026-12-04). The harbor hill showed grey rock faces in the Q12 render and was
all grass in Q13. Q13 had also swapped the hill to a coarser mesh, so the review notes said "the coarser mesh lost the
rock faces", and the first fix was a decimated full-resolution mesh. Measuring both meshes showed the same steep share
(12.9% and 13.1% of the hill steeper than the rock threshold) and ray picks gave the same slopes. The transcript
showed the real cause: after the Q12 render the hill material's rock threshold had been moved to only the steepest
ground (normal z 0.42-0.62 instead of 0.62-0.86). The mesh fix was reverted and the Q13 notes corrected in Q14.

The first replacement used strong level bands about 1.8 m apart to make ledges. From the sea they read as contour
lines; the board's cliff rock (two-stud bands on a 15-stud cliff) did the same. What worked: big noise patches that
move the threshold a lot (rock sheets with grass tongues), a weak, wide, distorted banding, and on cliffs rain streaks
running down the faces (they follow the facets).

**How:**
- When a picture changes between two packages, list every input that changed between them (mesh, material numbers,
  light, camera, samples) from the commits or the transcript before choosing one.
- Measure the suspect directly (here a slope histogram of both meshes) before building a fix for it.
- If a review note blamed the wrong thing, say so in the next notes in plain words.

**Rule:** diff the inputs and measure the suspect before fixing. Strong even bands on terrain read as contour lines:
break them with large patches and keep any banding weak and distorted.

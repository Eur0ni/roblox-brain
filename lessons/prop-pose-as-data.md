# A big Blender prop: the pose as data, a block-out first, renders next to the concept

**What happened:** Airplanes, 2026-11-16, a 30-stud T-rex skeleton prop in micro bricks (`art/props/trexskeleton.py`).
The joints were written once as data (studs, the model's own frame). Step 1 drew plain tubes and boxes from that data
(a block-out, 4 seconds), with a 5-stud player, size marks and the real flight camera over a stand-in lane. Only after
the pose and the turn were agreed did step 2 fill the same data with bricks. The lane render changed the placement:
at 30 degrees the skull hid the body from the incoming planes, at 15 degrees the whole skeleton read.

**What went wrong on the way:** cut holes (eye sockets) kept a bone-coloured back wall, so from the front they didn't
read as holes: colour the back and bottom of a hole dark too. Small cones (teeth, claws) at 0.5-stud bricks vanish
under about 0.8 studs of base radius. Fern leaflets drawn densely became green blobs: fewer, longer fronds read better.

**Rule:** for a big prop, keep the pose as data shared by the block-out and the brick model; show a block-out with a
player for scale and the game's own camera before detailing; put renders beside the concept in one sheet (numpy in
Blender's Python is enough). Check holes and thin points from the front, not only from the 3/4 view.

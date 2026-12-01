# A physical close-up: give the part room, then show what it changed in a shot of its own

**What happened:** Odyssey 9, 2026-12-01, the leaking pipe's repair. The first version framed the handwheel and the
gauge together so the player could see the needle react while turning. The owner's review: the wheel was only 8% of
the screen's width and didn't read as "the thing you turn". The brief asked for 18-25%, "the gauge may leave this
shot", and "after shutting the valve, briefly show its needle falling to confirm the player's action changed the
pressure".

**Fix:** three pieces.
1. Each close-up has its own field of view (`FirstPerson.focus:moveTo(cframe, fov)`): the wheel alone at FOV 45 from
   1.5 studs, below and in front at about 35 degrees so the spokes show it turning. A test projects the wheel's rim
   through the view at three screen shapes (an iPhone 7, a newer phone, the Studio window) and fails outside 17-30%.
2. While the wheel is worked the gauge is out of the shot, so its needle is **held** where it was (a client-only
   hold in the view code). When the server says the step is done the camera glides to the gauge alone, and only once
   it is there is the needle let go; a slower needle follow (about a second) makes the drop visible. 1.5 s later the
   camera goes on to the next step. The same at the end: reopen the valve, see the needle climb to the middle and the
   green ring, then back to first person.
3. Delayed camera moves carry a token: a view change bumps it, and a delayed glide only runs if its token is still
   current (a held key can finish the next step inside the gauge shot).

**Rule:** in a hands-on close-up, frame the part the player works big enough to read (about a fifth of the screen's
width) and show the consequence in its own short shot afterwards, holding the effect until the camera is on it. Test
the framing with numbers at several screen shapes, not only by eye on one window.
Related: [physical-closeup-in-first-person](physical-closeup-in-first-person.md), [prompt-in-reach-takes-its-key](prompt-in-reach-takes-its-key.md).

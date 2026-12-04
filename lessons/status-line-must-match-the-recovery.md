# A status line must describe the recovery that actually runs

**What happened:** Odyssey 9, 2026-12-02. When the Kie took the Commander for good, the HUD said "COMMANDER SIGNAL
LOST. RETURNING TO CHECKPOINT." That is true in the mission parts (Power, Turbo...), where the part restarts. In the
Vents part nothing restarted: that part brings him back itself at its next step. The player read a reset that never
came. Found by reading the live run against the code, then reproduced in Studio.

**Fix (small, local):**
- The companion module got a switch for its "lost" line (`setLostSilent`), and the story manager lists the parts whose
  own steps recover him (`QUIET_LOSS = { Vents = true }`). In those, no line and no checkpoint reset.
- Nothing else in the companion or the enemy changed.

**Checked:**
- A spec: lost in a quiet part gives no line and no reset; lost in a mission part still gives both.
- A live stage: lost after the lever, he comes back and the doors stay as they were.
- By hand: the Kie took him in the ducts; he was lost after 20.3 s; a HUD watcher saw no "CHECKPOINT" text; at the next
  step he was back following after 1.5 s.

**Rule (general):**
- For every message that announces a recovery ("returning to checkpoint", "respawning", "saving..."), list which parts
  or states actually run that recovery, and show it only there.
- When a part has its own recovery, it owns the message too.
- Test the message and the recovery together: assert the text appears exactly where the reset runs.

Related: [respawn-must-not-strand](respawn-must-not-strand.md),
[companion-stuck-needs-a-step-fallback](companion-stuck-needs-a-step-fallback.md).

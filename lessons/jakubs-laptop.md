# Jakub's laptop

An HP Pavilion 15 (Ryzen 5 4600H, GTX 1650, 16 GB), Windows 11, Git Bash. What it means for the work:

- **It crashes**: about one unexpected restart a day since September 2026 (sometimes several in an hour), with mixed
  blue-screen codes, even with only a browser open. RAM, heat and the charger were tested; drivers and the ASUS
  software were changed in November without a fix. So: commit and push early, and after a crash read the session log
  (`after-a-crash-read-the-session-log.md`) and check the repo (`crash-mid-git-blanks-files.md`,
  `git-head-zeroed-by-crash.md`).
- **Memory runs short.** A Claude Code background `rojo serve` gets stopped for it. When he asks to start Rojo, start it
  in its own window: `Start-Process rojo.exe -ArgumentList serve -WorkingDirectory <project> -WindowStyle Minimized`.
  Don't start or restart it unasked. A background Blender batch on the second laptop was stopped the same way (2026-12-03) while
  the session sat idle: run long renders one job per foreground call (under 10 minutes each), or keep working while a
  background batch runs, and never restart a stopped job on your own. A big place file (2.4 GB in memory) can take the free memory down to 260 MB.
- **Studio's frame rate:** about 30 fps on the laptop's own panel and 15 in the background, about 55 on the second
  screen (x = -1920) in front. Before judging frame rate or recording, move Studio there; the game's scripts are about
  1 ms a frame, so don't blame the code first.
- **Files:** Studio's Save to File lands in `Documents\MyRobloxGame\assets` (`save-to-file-remembers-folder.md`): copy
  the file into the repo yourself. His reference pictures live in `Documents\MyRobloxGame\References` too.
- **Blender renders crawl next to a running game** (2026-11-20). With Kingdom Come, Roblox and two Studios open the
  graphics card was 95% busy and 3.5 of its 4 GB full (`nvidia-smi` says so): a background Blender
  (`blender --background`) took 7 to 17 minutes for one small picture, and the picture's size or sample count hardly
  mattered. In the Blender window he has open (the Blender connection) the same picture took 40 seconds with
  `scene.eevee.taa_render_samples = 16`. So: check `nvidia-smi` before blaming the script, render in the open Blender
  in steps of one picture per call (a call that runs over 2 minutes loses its answer, though the render carries on),
  and never close his game to make room.
- **Kingdom Come stays open.** He leaves that game running because the laptop seems not to crash while it is open:
  never close it, and say afterwards what you opened and left running.
- **It shuts itself down when nothing heavy runs** (Jakub, 2026-12-02): that is why Kingdom Come stays open. When it
  has to close to free memory (4.3 GB), another heavy job must be running first (Studio, a Blender bake), and Kingdom
  Come is started again before the last job ends. Two agents share the memory by turns: Studio (about 3 GB) and a
  Cycles bake (1.5-2 GB) don't fit together, and Claude Code stops a job when memory runs critically low; announce
  each slot by message ("Studio go" / "Studio done").
- **The limit is committed memory, not free RAM** (the art agent, 2026-12-02): a Blender job was stopped with 3 GB of
  RAM free, at 26.1 of 30.7 GB committed. Check both before a heavy start
  (`Win32_OperatingSystem`: `FreePhysicalMemory`, and `TotalVirtualMemorySize - FreeVirtualMemory`). Opening a second
  place starts a second Studio process (about 3 GB more): close the first.
- **When he's at the laptop** he may be playing full screen or on a call: take one desktop picture before clicking
  anything; if both screens are busy, don't click, ask him for the one click.

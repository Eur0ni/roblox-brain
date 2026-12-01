# Jakub's second laptop

An HP EliteBook 840 G3 (Intel i7-6600U: 2 cores, 4 threads; 8 GB; Intel HD Graphics 520, no graphics card),
Windows 10 Pro, one 1920x1080 screen, user folder `C:\Users\JakubZabransky` (the main laptop's is `C:\Users\jakub`).
Set up 1 Dec 2026. The main laptop is in `jakubs-laptop.md`. What it means for the work:

- **Memory is the limit.** With his browsers (Opera, Chrome), Discord, OBS, Wispr Flow and a few Claude sessions open,
  free memory was 0.8 GB and 14.7 of 18 GB committed. Studio needs 2.5 GB free (1.5 GB more for Play). Check
  `Win32_OperatingSystem.FreePhysicalMemory` first; if it's short, ask him to close tabs or apps. Never close them
  yourself, and don't open Studio anyway.
- **Two-client Studio tests** (Clients and Servers: a server and two players, three Studio processes) don't fit in
  8 GB. Run them on the main laptop.
- **Blender is fine for checkpoints:** opening the Tidewright ship .blend headless takes 9 s, and five 1600x1000
  Workbench clay renders take about 10 s. Cycles bakes are not measured yet: time one small render before planning a
  big bake here.
- **No Python** (only the Microsoft Store stub). Use Blender's own Python (`blender -b --python`) or Node 26.
- **Paths from the main laptop break here:** files that store `C:\Users\jakub\...` (a .blend's textures, old notes)
  point nowhere (`blend-texture-paths-relative.md`).
- Setting up a computer like this one: `new-computer-setup.md`.

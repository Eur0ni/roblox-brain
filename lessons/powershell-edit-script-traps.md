# PowerShell edit scripts: aliases and the .NET working folder

Two traps that each cost a full 8-minute Blender batch on Tidewright (3 Dec 2026), because the edit step "ran"
without changing anything and the render step ran on the old file.

1. **A helper named `R` is not yours.** `R` is the built-in alias of `Invoke-History`; aliases win over functions
   with no warning (so do `rd`, `rm`, `del`, `sc`, `mv`...). A replace helper called `R` threw on every call.
   Name helpers Verb-Noun (`Set-Rep`).
2. **`[IO.File]::ReadAllText('x.py')` does not use `cd`.** .NET resolves relative paths against the process's
   working folder, not PowerShell's location, so after `cd sub` it read and wrote `..\x.py` (and created a stray
   empty file there). Use `(Resolve-Path x.py).Path`, `Join-Path $PSScriptRoot ...`, or absolute paths.

Also: `powershell -File script.ps1 -Images a,b` passes the array as one string; call the script with `&` in the same
session when it takes arrays. And run the edit, check it printed no MISSING line, and only then start the expensive
render in a separate call.

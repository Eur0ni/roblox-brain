# PowerShell on a Czech Windows: numbers and text files

Jakub's second laptop runs Windows with Czech formats (1 Dec 2026). Three things went wrong in one afternoon:

- **`"{0:F3}" -f 1.5` writes `1,500`.** A CSV made that way had commas inside its numbers, and every column came
  back wrong. Write data with `[string]::Format([cultureinfo]::InvariantCulture, "{0:F3}", $x)` and read it with
  `[double]::Parse($s, [cultureinfo]::InvariantCulture)`.
- **`"{0:N0}" -f 4312` writes `4 312` with a non-breaking space (U+00A0).** It looks like a plain space, so an exact
  text replace can't find it. Format counts invariantly, or replace `[char]0xA0`.
- **Windows PowerShell 5.1 reads UTF-8 files without a BOM as ANSI.** `Get-Content -Raw` then `Set-Content` turned
  every `→` into `â†’`. Read with `-Encoding utf8` (or `[IO.File]::ReadAllText`), and write with
  `[IO.File]::WriteAllText($p, $t, (New-Object Text.UTF8Encoding $false))`. Better still, edit with the Edit tool.

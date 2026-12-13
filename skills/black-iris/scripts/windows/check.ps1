# black-iris self-lint, PowerShell edition. Same checks as universal/check.py.
# Run: pwsh scripts/windows/check.ps1   (Windows PowerShell 5.1 also works)
$ErrorActionPreference = 'Stop'
$skill = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$root  = Resolve-Path (Join-Path $skill '..\..')
Set-Location $skill
$fail = $false
function Hit($m)  { Write-Output "FAIL: $m"; $script:fail = $true }
function Want($label, $expected, $actual) { if ($expected -ne $actual) { Hit "${label}: expected $expected, found $actual" } }
function Count($pattern, $text) { ([regex]::Matches($text, $pattern, 'Multiline')).Count }
function Section($text, $start, $end) {
  $m = [regex]::Match($text, "(?ms)^" + [regex]::Escape($start) + ".*?(?=^" + [regex]::Escape($end) + ")")
  if ($m.Success) { $m.Value } else { '' }
}

# Cut list 1, 9, 10 applied to our own prose and scripts. Regex escapes, so
# this file never contains the characters it bans.
Get-ChildItem -Recurse -File -Path (Split-Path $skill -Parent),(Join-Path $root 'hooks') | Where-Object { [IO.File]::ReadAllBytes($_.FullName) -notcontains 0 } | ForEach-Object {
  $rel = $_.FullName.Substring($root.Path.Length + 1); $i = 0
  foreach ($line in Get-Content $_.FullName -Encoding UTF8) {
    $i++
    if ($line -match '[^\x00-\x7F]') { Hit "${rel}:${i}: non-ASCII byte (Cut list 1 and 9)" }
    if ($line -match '^Co-[Aa]uthored-[Bb]y:')  { Hit "${rel}:${i}: AI trailer (Cut list 10)" }
  }
}

$s = Get-Content SKILL.md -Raw -Encoding UTF8
Want 'shape rules'     10 (Count '^\d+\. \*\*' (Section $s '## Shape' '## Build'))
Want 'build rules'      5 (Count '^\d+\. \*\*' (Section $s '## Build' '## Cut list'))
Want 'cut list items'  10 (Count '^\d+\. '     (Section $s '## Cut list' 'Full catalog'))
$ids = [regex]::Matches((Get-Content references/deslop.md -Raw -Encoding UTF8), '(?m)^### (\d+)\. ') | ForEach-Object { [int]$_.Groups[1].Value }
if (($ids -join ',') -ne (($ids | Sort-Object -Unique) -join ',')) { Hit 'deslop pattern ids must be unique and ascending' }
$ideate = Get-Content references/ideate.md -Raw -Encoding UTF8
Want 'ideate frames'   15 (Count '^\| \*\*' (Section $ideate '## Frames' '## Output'))

# The router's cost is bytes, not lines. A line budget bought compression that
# cost clarity; the length cap stops a long line from gaming the byte budget.
$bytes = [System.Text.Encoding]::UTF8.GetByteCount($s)
if ($bytes -gt 16000) { Hit "SKILL.md is $bytes bytes, over the 16000 budget (about 4k tokens)" }
$i = 0
foreach ($line in ($s -split "\r?\n")) {
  $i++
  if ($line.Length -gt 100 -and -not $line.StartsWith('|') -and -not $line.StartsWith('   ')) {
    Hit "SKILL.md:${i}: prose line is $($line.Length) chars, over 100"
  }
}
$m = [regex]::Match($s, '(?ms)^description: >\r?\n(.*?)^license:')
$desc = if ($m.Success) { ($m.Groups[1].Value -split '\s+' | Where-Object { $_ }) -join ' ' } else { '' }
if (-not $desc) { Hit 'description block not found' }
if ($desc.Length -gt 1024) { Hit "description is $($desc.Length) chars, over the 1024 cap" }
# The Siq read-back cap is stated to the model and enforced by the script.
$cap = [regex]::Match((Get-Content -Raw 'siq/siq.py'), '(?m)^CAP = (\d+)')
if (-not $cap.Success -or -not (Get-Content -Raw 'references/siq.md').Contains("$($cap.Groups[1].Value) bytes")) { Hit "siq cap in siq.py and references/siq.md disagree" }

$hubText = if (Test-Path 'references/domains.md') { Get-Content 'references/domains.md' -Raw -Encoding UTF8 } else { '' }
$named  = [regex]::Matches($s + $hubText, '`references/([a-z-]+\.md)`') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
$onDisk = Get-ChildItem references -Filter *.md | ForEach-Object Name
foreach ($f in $named)  { if ($f -notin $onDisk) { Hit "SKILL.md points at missing references/$f" } }
foreach ($f in $onDisk) { if ($f -notin $named)  { Hit "references/$f exists but neither SKILL.md nor domains.md points at it" } }

# Mode commands: every routed reference has a skills\black-iris-<mode>\ folder.
$pointed = @()
foreach ($d in Get-ChildItem -Path (Split-Path $skill -Parent) -Directory -Filter 'black-iris-*') {
  $md = Join-Path $d.FullName 'SKILL.md'
  if (-not (Test-Path $md)) { Hit "$($d.Name)/ has no SKILL.md"; continue }
  $body = Get-Content $md -Raw -Encoding UTF8
  if ($body -notmatch "(?m)^name: $([regex]::Escape($d.Name))\r?$") { Hit "$($d.Name)/SKILL.md name does not match its folder" }
  if ($body -notmatch 'disable-model-invocation: true') { Hit "$($d.Name)/SKILL.md must set disable-model-invocation: true" }
  foreach ($m in [regex]::Matches($body, '`\.\./black-iris/references/([a-z-]+\.md)`')) {
    $f = $m.Groups[1].Value; $pointed += $f
    if ($f -notin $onDisk) { Hit "$($d.Name)/SKILL.md points at missing references/$f" }
  }
}
foreach ($f in $named) { if ($f -notin @('evals.md','domains.md','cut.md') -and $f -notin $pointed) { Hit "references/$f is routed but has no skills/black-iris-<mode>/ command" } }

# Each skills\black-iris-<x>\ has its Claude Code and Gemini copies, and no
# copy outlives its folder.
$cmd = Join-Path $root 'commands'
$kinds = Get-ChildItem -Path (Split-Path $skill -Parent) -Directory -Filter 'black-iris-*' | ForEach-Object { $_.Name.Substring(11) }
foreach ($k in $kinds) {
  foreach ($c in @("$k.md", "black-iris-$k.toml")) {
    if (-not (Test-Path (Join-Path $cmd $c))) { Hit "skills/black-iris-$k/ has no commands/$c" }
  }
}
foreach ($c in Get-ChildItem $cmd -File) {
  $k = [IO.Path]::GetFileNameWithoutExtension($c.Name) -replace '^black-iris-', ''
  if ($k -ne 'black-iris' -and $k -notin $kinds) { Hit "commands/$($c.Name) has no skills/black-iris-$k/" }
}

# Policy, from the unhobbling guidance: what a model reads states each rule
# once at normal volume, carries no verification ritual, and only shrinks.
# Code, `inline code`, "quoted text", and > quotes are exempt.
$boost = '\b(MUST|NEVER|ALWAYS|CRITICAL|IMPORTANT|MANDATORY)\b'
$ritual = '(?i)double[- ]check|think step by step|re-?read \w+( \w+)? before|take a deep breath'
$docs = @(Get-ChildItem (Split-Path $skill -Parent) -Recurse -Filter *.md) + @(Get-ChildItem $cmd -Filter *.md)
$total = 0
foreach ($f in $docs) {
  # A Windows checkout may turn LF into CRLF; count LF bytes like the other lints.
  $total += ([IO.File]::ReadAllText($f.FullName) -replace "`r", '').Length
  $fence = $false; $i = 0
  foreach ($line in [IO.File]::ReadAllLines($f.FullName)) {
    $i++
    if ($line.TrimStart().StartsWith('```')) { $fence = -not $fence; continue }
    if ($fence -or $line.TrimStart().StartsWith('>')) { continue }
    $prose = $line -replace '`[^`]*`|"[^"]*"', ''
    if ($prose -cmatch $boost -or $prose -match $ritual) { Hit "$($f.FullName):$i booster or ritual (state the rule plainly, once)" }
  }
}
$budget = [int]((Get-Content (Join-Path $skill 'scripts\budget') -TotalCount 1).Trim())
if ($total -gt $budget) { Hit "model-facing markdown is $total bytes, over the $budget budget in scripts/budget" }

# references\cut.md must match the Cut list and Pre-send check in SKILL.md.
if (Test-Path 'references/cut.md') {
  $sk = (Get-Content 'SKILL.md' -Raw -Encoding UTF8) -replace "`r", ''
  $sec = $sk.Substring($sk.IndexOf('## Cut list'), $sk.IndexOf('## Mode handoffs') - $sk.IndexOf('## Cut list')).TrimEnd("`n") + "`n"
  $ct = (Get-Content 'references/cut.md' -Raw -Encoding UTF8) -replace "`r", ''
  if (-not $ct.EndsWith($sec)) { Hit "references/cut.md has drifted from the Cut list and Pre-send check in SKILL.md" }
}

# Path names stay portable: a control byte or space breaks a Windows checkout.
Get-ChildItem -Recurse -Path (Split-Path $skill -Parent),(Join-Path $root 'hooks') | Where-Object { $_.Name -notmatch '^[A-Za-z0-9._@+-]+$' } | ForEach-Object { Hit "path name is not portable: $($_.FullName)" }

$hooks = Join-Path $root 'hooks\hooks.json'
if (Test-Path $hooks) { try { Get-Content $hooks -Raw | ConvertFrom-Json | Out-Null } catch { Hit "hooks.json is not valid JSON: $_" } }

if (-not $fail) { Write-Output 'clean'; exit 0 } else { exit 1 }

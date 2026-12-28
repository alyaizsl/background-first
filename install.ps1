# Run in PowerShell 7. No administrator rights or network access required.
[CmdletBinding()]
param([switch] $WithPreference)

$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$codex = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
$source = Join-Path $PSScriptRoot 'background-first'
$target = Join-Path $HOME '.agents/skills/background-first'
$alternate = Join-Path $codex 'skills/background-first'
if (Test-Path -LiteralPath $alternate) {
    if (Test-Path -LiteralPath $target) { throw "Two skill folders found. Review $target and $alternate." }
    $target = $alternate
}

# Check every source and destination before writing anything.
$items = foreach ($relative in 'SKILL.md', 'agents/openai.yaml') {
    $file = Join-Path $source $relative
    $dest = Join-Path $target $relative
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
    if ((Test-Path -LiteralPath $dest) -and (Get-FileHash -LiteralPath $dest).Hash -ne $hash) {
        throw "Local changes preserved. Review $dest before updating."
    }
    [pscustomobject]@{ Source = $file; Destination = $dest; Hash = $hash }
}

if ($WithPreference) {
    $rules = Join-Path $codex 'AGENTS.md'
    $override = Join-Path $codex 'AGENTS.override.md'
    if ((Test-Path -LiteralPath $override) -and [IO.File]::ReadAllText($override, $utf8).Trim()) {
        $rules = $override
    }
    $snippet = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'preference.md'), $utf8).Trim()
    $old = if (Test-Path -LiteralPath $rules) { [IO.File]::ReadAllText($rules, $utf8) } else { '' }
    $begin = '<!-- background-first begin -->'
    $end = '<!-- background-first end -->'
    if (!$snippet.StartsWith($begin) -or !$snippet.EndsWith($end)) { throw 'Invalid preference.md.' }
    $present = $old.Contains($begin) -or $old.Contains($end)
    if ($present -and (!$old.Replace([string][char]13,'').Contains($snippet.Replace([string][char]13,'')) -or
        [regex]::Matches($old,$begin).Count -ne 1 -or [regex]::Matches($old,$end).Count -ne 1)) {
        throw "Custom or incomplete preference preserved. Review $rules."
    }
}

[void][IO.Directory]::CreateDirectory((Join-Path $target 'agents'))
foreach ($item in $items) {
    if (!(Test-Path -LiteralPath $item.Destination)) {
        [IO.File]::Copy($item.Source, $item.Destination, $false)
    }
    if ((Get-FileHash -LiteralPath $item.Destination).Hash -ne $item.Hash) {
        throw "Verification failed for $($item.Destination)"
    }
}
Write-Output "Skill verified: $target"

if ($WithPreference -and !$present) {
    [void][IO.Directory]::CreateDirectory($codex)
    if (Test-Path -LiteralPath $rules) {
        if ([IO.File]::ReadAllText($rules, $utf8) -cne $old) { throw 'Instructions changed. Retry after review.' }
        $backup = $rules + '.before-background-first-' + (Get-Date -Format 'yyyyMMddHHmmssfff') + '.bak'
        [IO.File]::Copy($rules, $backup, $false)
        Write-Output "Saved previous instructions: $backup"
    }
    $nl = [Environment]::NewLine
    $append = if ($old.Length) { $nl + $nl + $snippet + $nl } else { $snippet + $nl }
    [IO.File]::AppendAllText($rules, $append, $utf8)
    if ([IO.File]::ReadAllText($rules, $utf8) -cne ($old + $append)) { throw "Check $rules" }
}
if ($WithPreference) { Write-Output "Preference verified: $rules" }
Write-Output 'Start a new Codex conversation to check skill discovery.'

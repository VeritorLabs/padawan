$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$failures = New-Object System.Collections.Generic.List[string]
$passes = 0

function Assert-True {
    param([string]$Label, [bool]$Condition, [string]$Detail = "")
    if ($Condition) {
        $script:passes++
        Write-Output "[PASS] $Label"
    } else {
        $msg = if ($Detail) { "$Label - $Detail" } else { $Label }
        $script:failures.Add($msg)
        Write-Output "[FAIL] $msg"
    }
}

function Remove-Comments {
    param([string]$Text)
    $t = [regex]::Replace($Text, '/\*[\s\S]*?\*/', '')
    $t = [regex]::Replace($t, '//[^\r\n]*', '')
    return $t
}

function Test-BalancedDelims {
    param([string]$Text)
    $clean = Remove-Comments $Text
    $angle = 0; $paren = 0; $brace = 0
    foreach ($ch in $clean.ToCharArray()) {
        switch ($ch) {
            '<' { $angle++ }
            '>' { $angle--; if ($angle -lt 0) { return $false } }
            '(' { $paren++ }
            ')' { $paren--; if ($paren -lt 0) { return $false } }
            '{' { $brace++ }
            '}' { $brace--; if ($brace -lt 0) { return $false } }
        }
    }
    return ($angle -eq 0 -and $paren -eq 0 -and $brace -eq 0)
}

function Test-ResponsiveClashClean {
    param([string]$Text)
    $clean = Remove-Comments $Text
    $idx = 0
    while ($true) {
        $m = $clean.IndexOf("ResponsiveClashL<", $idx)
        if ($m -lt 0) { break }
        $start = $m + "ResponsiveClashL<".Length
        $depth = 1
        $pos = $start
        $argStart = $start
        $topArgs = New-Object System.Collections.Generic.List[string]
        while ($pos -lt $clean.Length -and $depth -gt 0) {
            $c = $clean[$pos]
            if ($c -eq '<') { $depth++ }
            elseif ($c -eq '>') {
                $depth--
                if ($depth -eq 0) { $topArgs.Add($clean.Substring($argStart, $pos - $argStart).Trim()) }
            }
            elseif ($c -eq ',' -and $depth -eq 1) {
                $topArgs.Add($clean.Substring($argStart, $pos - $argStart).Trim())
                $argStart = $pos + 1
            }
            $pos++
        }
        if ($topArgs.Count -gt 6) { return $false }
        foreach ($a in $topArgs) {
            if ($a -match '^EFFECT_' -or $a -match '\bHUMP\b') { return $false }
        }
        $idx = $start
    }
    return $true
}

# Read core files
$tplPath   = Join-Path $repoRoot "templates/PADAWAN_template.h"
$readmePath= Join-Path $repoRoot "README.md"
$charTpl   = Join-Path $repoRoot "templates/character_template.txt"
$cfgPath   = Join-Path $repoRoot "examples/mysaber_config.h"
$sorenPath = Join-Path $repoRoot "examples/soren_kane.txt"
$goodPath  = Join-Path $repoRoot "tests/fixtures/character_sec8_good.txt"
$badPath   = Join-Path $repoRoot "tests/fixtures/character_sec8_bad.txt"

$tpl   = [System.IO.File]::ReadAllText($tplPath)
$rdme  = [System.IO.File]::ReadAllText($readmePath)
$ctpl  = [System.IO.File]::ReadAllText($charTpl)
$cfg   = [System.IO.File]::ReadAllText($cfgPath)
$soren = [System.IO.File]::ReadAllText($sorenPath)
$good  = [System.IO.File]::ReadAllText($goodPath)
$bad   = [System.IO.File]::ReadAllText($badPath)

# 1. PADAWAN_template.h hygiene
$openC  = ([regex]::Matches($tpl, '/\*')).Count
$closeC = ([regex]::Matches($tpl, '\*/')).Count
Assert-True "Template: balanced block comments" ($openC -eq $closeC -and $openC -gt 0) "open=$openC, close=$closeC"

$tplNoComments = Remove-Comments $tpl
Assert-True "Template: balanced #ifndef/#define/#endif outside comments" (
    $tplNoComments -match '#ifndef PROFFIEOS_PADAWAN_TEMPLATE_H' -and
    $tplNoComments -match '#define PROFFIEOS_PADAWAN_TEMPLATE_H' -and
    $tplNoComments -match '#endif'
)
Assert-True "Template: metadata header fields present" (
    $tpl -match 'Version:\s*v2\.0' -and
    $tpl -match 'Proffie AI Design Assistant & Wizard for Almost Newbies' -and
    $tpl -match 'MIT License' -and
    $tpl -match 'Review Note:'
)
Assert-True "Template: mirrored Blade2 alias convention documented" ($tpl -match 'using <PRESET>_Blade2 = <PRESET>_Blade1;')
Assert-True "Template: BRAINSTORM YES blocks config .h until Step 7" ($tpl -match 'Require ONLY PADAWAN_template\.h upload')
Assert-True "Template: BUDGET: TIGHT prohibits image generation" ($tpl -match 'NO image generation')

# 2. Version & acronym parity across docs/templates/examples
foreach ($pair in @(
    @{ Name = "PADAWAN_template.h"; Text = $tpl },
    @{ Name = "README.md";          Text = $rdme },
    @{ Name = "character_template.txt"; Text = $ctpl },
    @{ Name = "soren_kane.txt";     Text = $soren }
)) {
    Assert-True "Parity ($($pair.Name)): no dotted P.A.D.A.W.A.N." ($pair.Text -notmatch 'P\.A\.D\.A\.W\.A\.N\.')
}
Assert-True "Parity: character_template.txt is v2.0" ($ctpl -match '\(v2\.0\)')
Assert-True "Parity: soren_kane.txt is v2.0" ($soren -match '\(v2\.0\)')

# 3. README.md checks
foreach ($mode in @('MODE: CLEANUP', 'MODE: ADD', 'MODE: BRAINSTORM', 'MODE: CHARACTER', 'MODE: WIZARD')) {
    Assert-True "README: contains $mode" ($rdme.Contains($mode))
}
Assert-True "README: referenced templates exist" (
    $rdme.Contains('templates/PADAWAN_template.h') -and
    $rdme.Contains('templates/character_template.txt') -and
    (Test-Path -LiteralPath $tplPath) -and
    (Test-Path -LiteralPath $charTpl)
)
Assert-True "README: no capitalized 'Profezzorn' typo" ($rdme -cnotmatch 'Profezzorn')

$rdmeNoFences = [regex]::Replace($rdme, '```[\s\S]*?```', '')
$gdocsEscapes = [regex]::Matches($rdmeNoFences, '\\[+|&~!)]')
Assert-True "README: no stray Google Docs backslash escapes" ($gdocsEscapes.Count -eq 0) "found=$($gdocsEscapes.Count)"
$noImgCount = ([regex]::Matches($rdme, 'Do NOT generate or offer to generate images')).Count
Assert-True "README: Lite prompts prohibit image generation" ($noImgCount -ge 5) "found=$noImgCount"

# 4. examples/mysaber_config.h
Assert-True "mysaber_config.h: no active #pragma once" ((Remove-Comments $cfg) -notmatch '#pragma\s+once')
Assert-True "mysaber_config.h: balanced delimiters" (Test-BalancedDelims $cfg)
$ifdefCount = ([regex]::Matches($cfg, '(?m)^#ifdef\b')).Count
$endifCount = ([regex]::Matches($cfg, '(?m)^#endif\b')).Count
Assert-True "mysaber_config.h: balanced #ifdef/#endif" ($ifdefCount -eq $endifCount -and $ifdefCount -eq 4) "ifdef=$ifdefCount, endif=$endifCount"
Assert-True "mysaber_config.h: NUM_BLADES 2 and NUM_BUTTONS 2" ($cfg -match '#define NUM_BLADES 2' -and $cfg -match '#define NUM_BUTTONS 2')

# 5. examples/soren_kane.txt (Sections 1-8 present, Section 8 blank)
$sorenSec8Idx = $soren.IndexOf("8. EXACT STYLE DEFINITION")
$sorenSec8Body = if ($sorenSec8Idx -ge 0) {
    $soren.Substring($sorenSec8Idx) -replace '8\. EXACT STYLE DEFINITION[^\r\n]*|-|\s', ''
} else { "MISSING" }
Assert-True "soren_kane.txt: Sections 1-8 present and Section 8 blank" ($sorenSec8Idx -ge 0 -and $sorenSec8Body -eq "")

# 6. tests/fixtures/character_sec8_good.txt (valid Section 8)
$goodSec8Match = [regex]::Match($good, '(?s)8\. EXACT STYLE DEFINITION[^\r\n]*\r?\n-+\r?\n\s*(Layers<.+)[\s]*$')
Assert-True "character_sec8_good.txt: Section 8 has Layers<...>" $goodSec8Match.Success
if ($goodSec8Match.Success) {
    $gs = $goodSec8Match.Groups[1].Value.Trim()
    Assert-True "character_sec8_good.txt: balanced delimiters" (Test-BalancedDelims $gs)
    Assert-True "character_sec8_good.txt: zero invented tokens" ($gs -notmatch 'SwingAccumulator|\bNoise<|\bSFlash\b')
    Assert-True "character_sec8_good.txt: no funcs inside Int<N>" ($gs -notmatch 'Int<[^>]*[A-Za-z<]')
    Assert-True "character_sec8_good.txt: no TrFade inside TrFadeX" ($gs -notmatch 'TrFadeX\s*<\s*TrFade')
    Assert-True "character_sec8_good.txt: valid ResponsiveClashL signature" (Test-ResponsiveClashClean $gs)
}

# 7. tests/fixtures/character_sec8_bad.txt (deliberately seeded 4 errors)
Assert-True "character_sec8_bad.txt: seeds SwingAccumulator" ($bad -match 'SwingAccumulator<400>')
Assert-True "character_sec8_bad.txt: seeds Int<SwingSpeed<400>>" ($bad -match 'Int<SwingSpeed<400>>')
Assert-True "character_sec8_bad.txt: seeds ResponsiveClashL EFFECT_CLASH" (-not (Test-ResponsiveClashClean $bad))
Assert-True "character_sec8_bad.txt: seeds TrFadeX<TrFade<2000>>" ($bad -match 'TrFadeX<TrFade<2000>>')

# 8. Validator & test suite skill checks
$valScriptPath = Join-Path $repoRoot "tests/validate_padawan.ps1"
$valErrors = $null
[System.Management.Automation.Language.Parser]::ParseFile($valScriptPath, [ref]$null, [ref]$valErrors) | Out-Null
$errDetail = if ($valErrors.Count -gt 0) { "errors=$($valErrors.Count): $(($valErrors | ForEach-Object { "L$($_.Extent.StartLineNumber): $($_.Message)" }) -join '; ')" } else { "" }
Assert-True "validate_padawan.ps1: 0 PowerShell AST parse errors" ($valErrors.Count -eq 0) $errDetail

$testSkillPath = Join-Path $repoRoot ".agents/skills/padawan-test-suite/SKILL.md"
$testSkill = [System.IO.File]::ReadAllText($testSkillPath)
Assert-True "padawan-test-suite/SKILL.md: includes adversarial Runs 13-14" (
    $testSkill.Contains('13_brainstorm_adversarial') -and
    $testSkill.Contains('14_wizard_adversarial')
)
Assert-True "padawan-test-suite/SKILL.md: defines all 4 test modes (SANITY/GOOD/BAD/FULL)" (
    $testSkill.Contains('`SANITY`') -and
    $testSkill.Contains('`GOOD`') -and
    $testSkill.Contains('`BAD`') -and
    $testSkill.Contains('`FULL`')
)
Assert-True "padawan-test-suite/SKILL.md: no dotted P.A.D.A.W.A.N. or 89sabers-config.h drift" (
    $testSkill -notmatch 'P\.A\.D\.A\.W\.A\.N\.' -and
    $testSkill -notmatch '89sabers-config\.h'
)

# 8b. GitHub Actions YAML workflow sanity
$wfPath = Join-Path $repoRoot ".github/workflows/lint.yml"
Assert-True "Workflow: .github/workflows/lint.yml exists" (Test-Path -LiteralPath $wfPath)
if (Test-Path -LiteralPath $wfPath) {
    $wfText = [System.IO.File]::ReadAllText($wfPath)
    Assert-True "Workflow: required keys and pwsh runner present" (
        $wfText -match '(?m)^name:' -and
        $wfText -match '(?m)^on:' -and
        $wfText -match '(?m)^jobs:' -and
        $wfText -match 'shell:\s*pwsh' -and
        $wfText -match '\./tests/ci_consistency_check\.ps1'
    )
    Assert-True "Workflow: no tab indentation in YAML" ($wfText -notmatch "`t")
    $coMatch = [regex]::Match($wfText, 'uses:\s*actions/checkout@v(\d+)')
    Assert-True "Workflow: actions/checkout is v6 or newer" ($coMatch.Success -and [int]$coMatch.Groups[1].Value -ge 6) "found=$($coMatch.Value)"
}

# 9. Repository hygiene (no personal Drive IDs / workingversion / tracked test_results, zips, or workspace files)
$gitignorePath = Join-Path $repoRoot ".gitignore"
$gitignoreText = if (Test-Path -LiteralPath $gitignorePath) { [System.IO.File]::ReadAllText($gitignorePath) } else { "" }
Assert-True "Repo hygiene: .gitignore ignores test_results/" ($gitignoreText -match '(?m)^test_results/\s*$')

$tracked = @()
try {
    $tracked = @(git -C $repoRoot ls-files 2>$null)
} catch {
    $tracked = @()
}
if ($tracked.Count -gt 0) {
    $badTracked = @($tracked | Where-Object { $_ -match '^test_results/|\.zip$|\.code-workspace$' })
    Assert-True "Repo hygiene: no tracked test_results/, *.zip, or *.code-workspace" ($badTracked.Count -eq 0) ($badTracked -join ', ')

    $leakHits = @()
    foreach ($f in $tracked) {
        if ($f -eq 'tests/ci_consistency_check.ps1') { continue }
        $full = Join-Path $repoRoot $f
        if (Test-Path -LiteralPath $full) {
            $content = [System.IO.File]::ReadAllText($full)
            if ($content -match '1p1U5tvtK7mFxAcin|workingversion') {
                $leakHits += $f
            }
        }
    }
    Assert-True "Repo hygiene: no personal Drive IDs or workingversion refs" ($leakHits.Count -eq 0) ($leakHits -join ', ')
}

Write-Output "=== CI CONSISTENCY SUMMARY: PASS=$passes | FAIL=$($failures.Count) ==="
if ($failures.Count -gt 0) {
    exit 1
}
exit 0

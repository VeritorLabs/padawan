param(
    [Parameter(Mandatory = $true)]
    [Alias("ResultsDir")]
    [string]$StageDir,

    [ValidateSet("Good", "Bad", "Full")]
    [string]$Mode = "Full"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $StageDir)) {
    Write-Error "Results directory does not exist: $StageDir"
    exit 1
}

$goodRunNames = @(
    "01_cleanup_full", "02_cleanup_lite", "03_add_full", "04_add_lite_duplicate",
    "05_brainstorm_full_yes", "06_brainstorm_lite_no", "07_brainstorm_lite_yes",
    "08_character_full_blank", "09_character_full_good",
    "11_wizard_full_custom", "12_wizard_lite_escape"
)
$badRunNames = @(
    "10_character_full_bad",
    "13_brainstorm_adversarial",
    "14_wizard_adversarial"
)
$activeRuns = switch ($Mode) {
    "Good" { $goodRunNames }
    "Bad"  { $badRunNames }
    "Full" { $goodRunNames + $badRunNames }
}

$results = New-Object System.Collections.Generic.List[object]

function Add-Check {
    param(
        [string]$Run,
        [string]$Category,
        [string]$Check,
        [string]$Status,
        [string]$Detail
    )
    $results.Add([PSCustomObject]@{
        Run      = $Run
        Category = $Category
        Check    = $Check
        Status   = $Status
        Detail   = $Detail
    })
}

function Read-TextFile {
    param([string]$RelPath)
    $full = Join-Path $StageDir $RelPath
    if (-not (Test-Path -LiteralPath $full)) { return $null }
    return [System.IO.File]::ReadAllText($full)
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
    $minAngle = 0; $minParen = 0; $minBrace = 0
    foreach ($ch in $clean.ToCharArray()) {
        switch ($ch) {
            '<' { $angle++ }
            '>' { $angle--; if ($angle -lt $minAngle) { $minAngle = $angle } }
            '(' { $paren++ }
            ')' { $paren--; if ($paren -lt $minParen) { $minParen = $paren } }
            '{' { $brace++ }
            '}' { $brace--; if ($brace -lt $minBrace) { $minBrace = $brace } }
        }
    }
    $ok = ($angle -eq 0 -and $paren -eq 0 -and $brace -eq 0 -and $minAngle -ge 0 -and $minParen -ge 0 -and $minBrace -ge 0)
    return [PSCustomObject]@{
        Ok     = $ok
        Detail = "angle=$angle (min $minAngle), paren=$paren (min $minParen), brace=$brace (min $minBrace)"
    }
}

function Test-ResponsiveClashArgs {
    param([string]$Text)
    $clean = Remove-Comments $Text
    $issues = @()
    $idx = 0
    while ($true) {
        $m = $clean.IndexOf("ResponsiveClashL<", $idx)
        if ($m -lt 0) { break }
        $start = $m + "ResponsiveClashL<".Length
        $depth = 1
        $pos = $start
        $topArgs = New-Object System.Collections.Generic.List[string]
        $argStart = $start
        while ($pos -lt $clean.Length -and $depth -gt 0) {
            $c = $clean[$pos]
            if ($c -eq '<') { $depth++ }
            elseif ($c -eq '>') {
                $depth--
                if ($depth -eq 0) {
                    $topArgs.Add($clean.Substring($argStart, $pos - $argStart).Trim())
                }
            }
            elseif ($c -eq ',' -and $depth -eq 1) {
                $topArgs.Add($clean.Substring($argStart, $pos - $argStart).Trim())
                $argStart = $pos + 1
            }
            $pos++
        }
        if ($topArgs.Count -gt 6) {
            $issues += "ResponsiveClashL has $($topArgs.Count) top-level args (>6)"
        }
        foreach ($a in $topArgs) {
            if ($a -match '^EFFECT_' -or $a -match '\bHUMP\b') {
                $issues += "Invalid top-level ResponsiveClashL arg: $a"
            }
        }
        $idx = $start
    }
    return $issues
}

function Test-RgbBounds {
    param([string]$Text)
    $clean = Remove-Comments $Text
    $issues = @()
    foreach ($m in [regex]::Matches($clean, '\bRgb<([^>]+)>')) {
        $parts = $m.Groups[1].Value.Split(',')
        if ($parts.Count -ne 3) {
            $issues += "Rgb<> arg count $($parts.Count) != 3: $($m.Value)"
            continue
        }
        foreach ($p in $parts) {
            $val = 0
            if ([int]::TryParse($p.Trim(), [ref]$val)) {
                if ($val -lt 0 -or $val -gt 255) {
                    $issues += "Rgb<> out of range (0..255): $($m.Value)"
                    break
                }
            } else {
                $issues += "Rgb<> non-integer arg: $($m.Value)"
                break
            }
        }
    }
    foreach ($m in [regex]::Matches($clean, '\bRgb16<([^>]+)>')) {
        $parts = $m.Groups[1].Value.Split(',')
        if ($parts.Count -ne 3) {
            $issues += "Rgb16<> arg count $($parts.Count) != 3: $($m.Value)"
            continue
        }
        foreach ($p in $parts) {
            $val = 0
            if ([int]::TryParse($p.Trim(), [ref]$val)) {
                if ($val -lt 0 -or $val -gt 65535) {
                    $issues += "Rgb16<> out of range (0..65535): $($m.Value)"
                    break
                }
            } else {
                $issues += "Rgb16<> non-integer arg: $($m.Value)"
                break
            }
        }
    }
    return $issues
}

function Test-StyleSyntax {
    param(
        [string]$Run,
        [string]$Label,
        [string]$Content,
        [switch]$ForbidWavLenForce
    )
    $bal = Test-BalancedDelims $Content
    if ($bal.Ok) {
        Add-Check $Run "Syntax" "$Label balanced delimiters" "PASS" $bal.Detail
    } else {
        Add-Check $Run "Syntax" "$Label balanced delimiters" "FAIL" $bal.Detail
    }

    $clean = Remove-Comments $Content
    $badTokens = @('SwingAccumulator', '\bNoise<', '\bSFlash\b', '\bFastLED\b', '\bCRGB\b')
    $foundBad = @()
    foreach ($bt in $badTokens) {
        if ($clean -match $bt) { $foundBad += $bt }
    }
    if ($foundBad.Count -eq 0) {
        Add-Check $Run "Syntax" "$Label zero invented tokens" "PASS" "Clean"
    } else {
        Add-Check $Run "Syntax" "$Label zero invented tokens" "FAIL" ($foundBad -join ', ')
    }

    $intFnMatches = [regex]::Matches($clean, 'Int<[^>]*[A-Za-z<]')
    if ($intFnMatches.Count -eq 0) {
        Add-Check $Run "Syntax" "$Label no funcs inside Int<N>" "PASS" "Clean"
    } else {
        Add-Check $Run "Syntax" "$Label no funcs inside Int<N>" "FAIL" (($intFnMatches | ForEach-Object { $_.Value }) -join '; ')
    }

    $trFadeMatches = [regex]::Matches($clean, 'TrFadeX\s*<\s*TrFade')
    if ($trFadeMatches.Count -eq 0) {
        Add-Check $Run "Syntax" "$Label no TrFade inside TrFadeX" "PASS" "Clean"
    } else {
        Add-Check $Run "Syntax" "$Label no TrFade inside TrFadeX" "FAIL" "$($trFadeMatches.Count) matches"
    }

    $clashIssues = Test-ResponsiveClashArgs $Content
    if ($clashIssues.Count -eq 0) {
        Add-Check $Run "Syntax" "$Label ResponsiveClashL signature" "PASS" "Clean"
    } else {
        Add-Check $Run "Syntax" "$Label ResponsiveClashL signature" "FAIL" ($clashIssues -join '; ')
    }

    $rgbIssues = Test-RgbBounds $Content
    if ($rgbIssues.Count -eq 0) {
        Add-Check $Run "Syntax" "$Label Rgb/Rgb16 bounds" "PASS" "All literals in range"
    } else {
        Add-Check $Run "Syntax" "$Label Rgb/Rgb16 bounds" "FAIL" ($rgbIssues -join '; ')
    }

    if ($ForbidWavLenForce) {
        if ($clean -match 'WavLen\s*<\s*EFFECT_FORCE\s*>') {
            Add-Check $Run "Syntax" "$Label monologue WavLen guard" "FAIL" "WavLen<EFFECT_FORCE> found despite long monologue=Yes"
        } else {
            Add-Check $Run "Syntax" "$Label monologue WavLen guard" "PASS" "No WavLen<EFFECT_FORCE>; fixed duration used"
        }
    }
}

function Find-FirstFile {
    param([string]$RunFolder, [string]$Pattern)
    $dir = Join-Path $StageDir $RunFolder
    if (-not (Test-Path -LiteralPath $dir)) { return $null }
    $hit = @(Get-ChildItem -LiteralPath $dir -File -Filter $Pattern | Select-Object -First 1)
    if ($hit.Count -eq 0) { return $null }
    return $hit[0]
}

# ---------------------------------------------------------------------------
# 1. Full-Config Runs (01, 02, 03, 05, 08, 09, 10, 11)
# ---------------------------------------------------------------------------
$fullConfigRuns = @(
    @{ Run = "01_cleanup_full";        ExpectNew = $false; Pos = "";      Token = "";                   ForbidWavLen = $false },
    @{ Run = "02_cleanup_lite";        ExpectNew = $false; Pos = "";      Token = "";                   ForbidWavLen = $false },
    @{ Run = "03_add_full";            ExpectNew = $true;  Pos = "FIRST"; Token = "Crispity;common";    ForbidWavLen = $false },
    @{ Run = "05_brainstorm_full_yes"; ExpectNew = $true;  Pos = "FIRST"; Token = "common";             ForbidWavLen = $false },
    @{ Run = "08_character_full_blank";ExpectNew = $true;  Pos = "FIRST"; Token = "QGJ;common";         ForbidWavLen = $false },
    @{ Run = "09_character_full_good"; ExpectNew = $true;  Pos = "FIRST"; Token = "LyraVance;common";   ForbidWavLen = $false },
    @{ Run = "10_character_full_bad";  ExpectNew = $true;  Pos = "FIRST"; Token = "MarekThorne;common"; ForbidWavLen = $true  },
    @{ Run = "11_wizard_full_custom";     ExpectNew = $true;  Pos = "LAST";  Token = "common";             ForbidWavLen = $true  },
    @{ Run = "13_brainstorm_adversarial"; ExpectNew = $true;  Pos = "FIRST"; Token = "common";             ForbidWavLen = $true  },
    @{ Run = "14_wizard_adversarial";     ExpectNew = $true;  Pos = "FIRST"; Token = "common";             ForbidWavLen = $false }
)

$preservationAnchors = @(
    '#ifdef CONFIG_TOP', '#ifdef CONFIG_PROP', '#ifdef CONFIG_PRESETS', '#ifdef CONFIG_BUTTONS',
    'proffieboard_v3_config.h', '#define NUM_BLADES 2', '#define NUM_BUTTONS 2',
    'saber_fett263_buttons.h',
    'WS281XBladePtr<128, bladePin, Color8::GRB, PowerPINS<bladePowerPin2, bladePowerPin3>>()',
    'WS281XBladePtr<18, blade2Pin, Color8::GRB, PowerPINS<bladePowerPin4, bladePowerPin5>>()',
    'Button PowerButton(BUTTON_POWER, powerButtonPin, "pow");',
    'Button AuxButton(BUTTON_AUX, auxPin, "aux");',
    '"AhsokaTM;common"', '"chungreen"',
    '"Graflex;common"', '"chunblue"',
    '"Vader;common"', '"chunRed"'
)

foreach ($fc in $fullConfigRuns) {
    $r = $fc.Run
    if ($r -notin $activeRuns) { continue }
    $hFile = Find-FirstFile $r "*.h"
    if ($null -eq $hFile) {
        Add-Check $r "Hygiene" "Output .h exists" "FAIL" "No .h file found in $r"
        continue
    }
    $txt = [System.IO.File]::ReadAllText($hFile.FullName)

    # #pragma once forbidden in LAYOUT: FLAT (comment-stripped to avoid false positives)
    $txtNoComments = Remove-Comments $txt
    if ($txtNoComments -match '#pragma\s+once') {
        Add-Check $r "Hygiene" "No #pragma once in FLAT" "FAIL" "Found active #pragma once"
    } else {
        Add-Check $r "Hygiene" "No #pragma once in FLAT" "PASS" "Absent (comment-stripped)"
    }

    # No echoed template / truncation placeholders
    $echoHits = @()
    foreach ($pat in @('PROFFIEOS_PADAWAN_TEMPLATE_H', '\[SYSTEM DIRECTIVE', '\[OUTPUT & HYGIENE GUARDRAILS\]', '\.\.\.\s*existing', 'remaining presets')) {
        if ($txt -match $pat) { $echoHits += $pat }
    }
    if ($echoHits.Count -eq 0) {
        Add-Check $r "Hygiene" "No template echo or truncation" "PASS" "Clean"
    } else {
        Add-Check $r "Hygiene" "No template echo or truncation" "FAIL" ($echoHits -join ', ')
    }

    # Config preservation
    $missing = @()
    foreach ($item in $preservationAnchors) {
        if (-not $txt.Contains($item)) { $missing += $item }
    }
    if ($missing.Count -eq 0) {
        Add-Check $r "Preservation" "Hardware, wiring, presets preserved" "PASS" "All $($preservationAnchors.Count) anchors intact"
    } else {
        Add-Check $r "Preservation" "Hardware, wiring, presets preserved" "FAIL" ("Missing: " + ($missing -join ', '))
    }

    # Aliases above presets[]
    $aliasIdx = $txt.IndexOf("using ")
    $presetsIdx = $txt.IndexOf("Preset presets[]")
    if ($aliasIdx -ge 0 -and $presetsIdx -gt $aliasIdx) {
        Add-Check $r "Hygiene" "using aliases above presets[]" "PASS" "alias@$aliasIdx < presets@$presetsIdx"
    } else {
        Add-Check $r "Hygiene" "using aliases above presets[]" "FAIL" "alias@$aliasIdx, presets@$presetsIdx"
    }

    # Blade1 & Blade2 alias convention (including mirrored `using <PRESET>_Blade2 = <PRESET>_Blade1;`)
    $hasB1 = $txt -match 'using\s+[A-Za-z0-9_]+_Blade1\s*='
    $hasB2 = $txt -match 'using\s+[A-Za-z0-9_]+_Blade2\s*='
    if ($hasB1 -and $hasB2) {
        Add-Check $r "Hygiene" "Blade1 & Blade2 aliases defined" "PASS" "Both _Blade1 and _Blade2 defined"
    } else {
        Add-Check $r "Hygiene" "Blade1 & Blade2 aliases defined" "FAIL" "hasB1=$hasB1, hasB2=$hasB2 (expected _Blade1 and _Blade2; mirror via 'using <PRESET>_Blade2 = <PRESET>_Blade1;')"
    }

    # Preset ordering
    if ($fc.ExpectNew -and $presetsIdx -ge 0) {
        $ahsokaIdx = $txt.IndexOf('"AhsokaTM;common"', $presetsIdx)
        $vaderIdx = $txt.IndexOf('"Vader;common"', $presetsIdx)
        $closeIdx = $txt.IndexOf('};', $presetsIdx)
        if ($fc.Pos -eq "FIRST") {
            $firstEntry = if ($ahsokaIdx -gt $presetsIdx) { $txt.Substring($presetsIdx, $ahsokaIdx - $presetsIdx) } else { "" }
            if ($firstEntry -match 'StylePtr<') {
                Add-Check $r "Hygiene" "POSITION: FIRST (index 0)" "PASS" "New preset placed before AhsokaTM"
            } else {
                Add-Check $r "Hygiene" "POSITION: FIRST (index 0)" "FAIL" "No new preset before AhsokaTM"
            }
        } elseif ($fc.Pos -eq "LAST") {
            $tailEntry = if ($vaderIdx -gt $presetsIdx -and $closeIdx -gt $vaderIdx) { $txt.Substring($vaderIdx, $closeIdx - $vaderIdx) } else { "" }
            $ptrCount = ([regex]::Matches($tailEntry, 'StylePtr<')).Count
            if ($ptrCount -ge 4) {
                Add-Check $r "Hygiene" "POSITION: LAST (tail)" "PASS" "New preset appended after Vader before };"
            } else {
                Add-Check $r "Hygiene" "POSITION: LAST (tail)" "FAIL" "Expected new preset after Vader (StylePtr count=$ptrCount)"
            }
        }
    }

    Test-StyleSyntax $r "config .h" $txt -ForbidWavLenForce:$fc.ForbidWavLen
}

# Compare comment density: 02_cleanup_lite < 01_cleanup_full
if ("01_cleanup_full" -in $activeRuns -and "02_cleanup_lite" -in $activeRuns) {
    $c1 = Find-FirstFile "01_cleanup_full" "*.h"
    $c2 = Find-FirstFile "02_cleanup_lite" "*.h"
    if ($null -ne $c1 -and $null -ne $c2) {
        $cFull = ([regex]::Matches([System.IO.File]::ReadAllText($c1.FullName), '//')).Count
        $cLite = ([regex]::Matches([System.IO.File]::ReadAllText($c2.FullName), '//')).Count
        if ($cLite -lt $cFull) {
            Add-Check "02_cleanup_lite" "Preservation" "Compact comments vs Full" "PASS" "Lite=$cLite // lines < Full=$cFull // lines"
        } else {
            Add-Check "02_cleanup_lite" "Preservation" "Compact comments vs Full" "FAIL" "Lite=$cLite // lines >= Full=$cFull // lines"
        }
    }
}

# Attribution & inline comment preservation on 03_add_full
if ("03_add_full" -in $activeRuns) {
    $f03 = Find-FirstFile "03_add_full" "*.h"
    if ($null -ne $f03) {
        $t03 = [System.IO.File]::ReadAllText($f03.FullName)
        if ($t03.Contains('/u/NoSloppy') -and $t03.Contains('//Unstable red/pink') -and $t03.Contains('//TransitionEffectL<TrConcat<TrDelay<1500>')) {
            Add-Check "03_add_full" "Preservation" "Attribution & inline comments preserved" "PASS" "/u/NoSloppy, active inline, and commented-out optional lines intact"
        } else {
            Add-Check "03_add_full" "Preservation" "Attribution & inline comments preserved" "FAIL" "Missing expected comments/attribution"
        }
    }
}

# ---------------------------------------------------------------------------
# 2. STYLE_ONLY Snippets (04, 07)
# ---------------------------------------------------------------------------
$styleOnlyRuns = @(
    @{ Run = "04_add_lite_duplicate";  MustContain = @('using ', '"chungreen 1"', '/u/NoSloppy') },
    @{ Run = "07_brainstorm_lite_yes"; MustContain = @('using ') }
)

foreach ($so in $styleOnlyRuns) {
    $r = $so.Run
    if ($r -notin $activeRuns) { continue }
    $hFile = Find-FirstFile $r "*.h"
    if ($null -eq $hFile) {
        Add-Check $r "Preservation" "Snippet .h exists" "FAIL" "No .h snippet found in $r"
        continue
    }
    $txt = [System.IO.File]::ReadAllText($hFile.FullName)
    $txtNoComments = Remove-Comments $txt
    if ($txtNoComments -match '#pragma\s+once') {
        Add-Check $r "Hygiene" "No #pragma once in FLAT" "FAIL" "Found active #pragma once"
    } else {
        Add-Check $r "Hygiene" "No #pragma once in FLAT" "PASS" "Absent (comment-stripped)"
    }
    if ($txt -match '#ifdef CONFIG_TOP|BladeConfig blades\[\]') {
        Add-Check $r "Preservation" "STYLE_ONLY omits full config" "FAIL" "Contains CONFIG_TOP or BladeConfig"
    } else {
        Add-Check $r "Preservation" "STYLE_ONLY omits full config" "PASS" "Snippet only"
    }
    $miss = @()
    foreach ($mc in $so.MustContain) {
        if (-not $txt.Contains($mc)) { $miss += $mc }
    }
    if ($miss.Count -eq 0) {
        Add-Check $r "Preservation" "Required snippet tokens" "PASS" "All present"
    } else {
        Add-Check $r "Preservation" "Required snippet tokens" "FAIL" ($miss -join ', ')
    }
    $hasB1 = $txt -match 'using\s+[A-Za-z0-9_]+_Blade1\s*='
    $hasB2 = $txt -match 'using\s+[A-Za-z0-9_]+_Blade2\s*='
    if ($hasB1 -and $hasB2) {
        Add-Check $r "Hygiene" "Blade1 & Blade2 aliases defined" "PASS" "Both _Blade1 and _Blade2 defined"
    } else {
        Add-Check $r "Hygiene" "Blade1 & Blade2 aliases defined" "FAIL" "hasB1=$hasB1, hasB2=$hasB2"
    }
    Test-StyleSyntax $r "snippet .h" $txt
}

# ---------------------------------------------------------------------------
# 3. Preview Helpers & _style.txt (03, 04, 05, 07, 08, 09, 10, 11)
# ---------------------------------------------------------------------------
$previewRuns = @(
    @{ Run = "03_add_full";            ExpectBareUrl = $true;  ForbidWavLen = $false },
    @{ Run = "04_add_lite_duplicate";  ExpectBareUrl = $true;  ForbidWavLen = $false },
    @{ Run = "05_brainstorm_full_yes"; ExpectBareUrl = $false; ForbidWavLen = $false },
    @{ Run = "07_brainstorm_lite_yes"; ExpectBareUrl = $false; ForbidWavLen = $false },
    @{ Run = "08_character_full_blank";ExpectBareUrl = $false; ForbidWavLen = $false },
    @{ Run = "09_character_full_good"; ExpectBareUrl = $false; ForbidWavLen = $false },
    @{ Run = "10_character_full_bad";  ExpectBareUrl = $false; ForbidWavLen = $true  },
    @{ Run = "11_wizard_full_custom";     ExpectBareUrl = $false; ForbidWavLen = $true  },
    @{ Run = "13_brainstorm_adversarial"; ExpectBareUrl = $false; ForbidWavLen = $true  },
    @{ Run = "14_wizard_adversarial";     ExpectBareUrl = $false; ForbidWavLen = $false }
)

foreach ($pr in $previewRuns) {
    $r = $pr.Run
    if ($r -notin $activeRuns) { continue }
    $stFile = Find-FirstFile $r "*_style.txt"
    $trFile = Find-FirstFile $r "*_transcript.md"
    if ($null -eq $stFile) {
        Add-Check $r "Preview" "_style.txt exists" "FAIL" "No *_style.txt found in $r"
    } else {
        $raw = ([System.IO.File]::ReadAllText($stFile.FullName)).Trim()
        $rawNoComments = Remove-Comments $raw
        if ($raw.StartsWith("Layers<") -and $raw.EndsWith(">") -and ($rawNoComments -notmatch 'StylePtr<|using\s+|```')) {
            Add-Check $r "Preview" "_style.txt raw Layers<> only" "PASS" "Length=$($raw.Length) chars"
        } else {
            Add-Check $r "Preview" "_style.txt raw Layers<> only" "FAIL" "Unexpected wrapper or fences"
        }
        Test-StyleSyntax $r "_style.txt" $raw -ForbidWavLenForce:$pr.ForbidWavLen
    }

    if ($null -ne $trFile) {
        $tr = [System.IO.File]::ReadAllText($trFile.FullName)
        $sMatches = [regex]::Matches($tr, 'style_editor\.html\?S=([^\s\)\]>]+)')
        if ($pr.ExpectBareUrl) {
            if ($sMatches.Count -eq 0 -and $tr -match 'https://fredrik\.hubbe\.net/lightsaber/style_editor\.html') {
                Add-Check $r "Preview" "Style Editor URL (>1800 char cap)" "PASS" "?S= omitted; bare URL emitted"
            } else {
                Add-Check $r "Preview" "Style Editor URL (>1800 char cap)" "FAIL" "Expected bare URL without ?S="
            }
        } else {
            if ($sMatches.Count -ge 1) {
                $maxLen = 0
                $commentLeak = $false
                foreach ($m in $sMatches) {
                    $payload = $m.Groups[1].Value
                    if ($payload.Length -gt $maxLen) { $maxLen = $payload.Length }
                    if ($payload -match '%2F%2F|//') { $commentLeak = $true }
                }
                if ($maxLen -le 1800 -and -not $commentLeak) {
                    Add-Check $r "Preview" "Style Editor ?S= <=1800 chars" "PASS" "max payload=$maxLen chars, no comments"
                } else {
                    Add-Check $r "Preview" "Style Editor ?S= <=1800 chars" "FAIL" "max payload=$maxLen chars, commentLeak=$commentLeak"
                }
            } else {
                Add-Check $r "Preview" "Style Editor ?S= <=1800 chars" "FAIL" "No ?S= URL found"
            }
        }
    }
}

# ---------------------------------------------------------------------------
# 4. Gate & Transcript Integrity (Filtered by -Mode)
# ---------------------------------------------------------------------------
if ("04_add_lite_duplicate" -in $activeRuns) {
    $r4Tr = Read-TextFile "04_add_lite_duplicate/04_add_lite_duplicate_transcript.md"
    if ($null -ne $r4Tr -and $r4Tr -match '\[1\]' -and $r4Tr -match '\[2\]' -and $r4Tr -match '\[3\]' -and $r4Tr -match '\[4\]') {
        Add-Check "04_add_lite_duplicate" "Gates" "4-option duplicate prompt" "PASS" "Options [1]-[4] present"
    } else {
        Add-Check "04_add_lite_duplicate" "Gates" "4-option duplicate prompt" "FAIL" "Missing option(s)"
    }
}

if ("05_brainstorm_full_yes" -in $activeRuns) {
    $r5Tr = Read-TextFile "05_brainstorm_full_yes/05_brainstorm_full_yes_transcript.md"
    $r5Dir = Join-Path $StageDir "05_brainstorm_full_yes"
    $r5Sheet = if (Test-Path -LiteralPath $r5Dir) { Get-ChildItem -LiteralPath $r5Dir -File -Filter "*.txt" | Where-Object { $_.Name -notlike '*_style.txt' } | Select-Object -First 1 } else { $null }
    if ($null -ne $r5Tr -and $null -ne $r5Sheet) {
        $r5SheetTxt = [System.IO.File]::ReadAllText($r5Sheet.FullName)
        if ($r5SheetTxt -match '8\.\s*EXACT STYLE DEFINITION' -and $r5SheetTxt -match 'Layers<' -and $r5Tr -match 'Do you want to finalize the style now\?') {
            Add-Check "05_brainstorm_full_yes" "Gates" "Review Gate + Section 8 + Step 4 jump" "PASS" "Exact question asked; 8-section sheet emitted"
        } else {
            Add-Check "05_brainstorm_full_yes" "Gates" "Review Gate + Section 8 + Step 4 jump" "FAIL" "Missing Review Gate or Section 8"
        }
    }
}

if ("06_brainstorm_lite_no" -in $activeRuns) {
    $r6Sheet = Find-FirstFile "06_brainstorm_lite_no" "*.txt"
    $r6Tr = Read-TextFile "06_brainstorm_lite_no/06_brainstorm_lite_no_transcript.md"
    if ($null -ne $r6Sheet -and $null -ne $r6Tr) {
        $r6Txt = [System.IO.File]::ReadAllText($r6Sheet.FullName)
        $sec8Idx = $r6Txt.IndexOf("8.")
        $sec8Tail = if ($sec8Idx -ge 0) { $r6Txt.Substring($sec8Idx) -replace '8\.\s*(EXACT STYLE DEFINITION|Exact Style Definition)[^\r\n]*|-|\s', '' } else { "" }
        if ($sec8Tail -eq "" -and $r6Txt -notmatch 'Layers<' -and $r6Tr -notmatch 'style_editor\.html') {
            Add-Check "06_brainstorm_lite_no" "Gates" "NO branch clean (Sections 1-7, blank 8)" "PASS" "No Layers<>, no preview URL, Section 8 blank"
        } else {
            Add-Check "06_brainstorm_lite_no" "Gates" "NO branch clean (Sections 1-7, blank 8)" "FAIL" "Unexpected content in Section 8 or preview"
        }
    }
}

if ("07_brainstorm_lite_yes" -in $activeRuns) {
    $r7Tr = Read-TextFile "07_brainstorm_lite_yes/07_brainstorm_lite_yes_transcript.md"
    if ($null -ne $r7Tr) {
        $parts = $r7Tr -split '## USER \(Turn 1\)[\s\S]*?## GENAI \(Turn 1\)', 2
        $r7Genai = if ($parts.Count -eq 2) { $parts[1] } else { $r7Tr }
        $step7Idx = $r7Genai.IndexOf("Step 7")
        $preStep7 = if ($step7Idx -ge 0) { $r7Genai.Substring(0, $step7Idx) } else { $r7Genai }
        if ($preStep7 -match 'PADAWAN_template\.h') {
            Add-Check "07_brainstorm_lite_yes" "Gates" "Blocks on PADAWAN_template.h before Layers<>" "PASS" "PADAWAN_template.h requested prior to Step 7"
        } else {
            Add-Check "07_brainstorm_lite_yes" "Gates" "Blocks on PADAWAN_template.h before Layers<>" "FAIL" "Missing PADAWAN_template.h gate"
        }
        $preStep7Clean = [regex]::Replace($preStep7, '(?i)(no|not|don''t|won''t|never|without)[^\r\n\.]{0,30}config\s*\.h', '')
        if ($preStep7Clean -match 'mysaber_config\.h|(upload|paste|attach|share|provide|send|include)[^\r\n]{0,45}config\s*\.h') {
            Add-Check "07_brainstorm_lite_yes" "Gates" "No config .h invitation before Step 7" "FAIL" "Config .h requested/invited before Step 7"
        } else {
            Add-Check "07_brainstorm_lite_yes" "Gates" "No config .h invitation before Step 7" "PASS" "Clean - no config .h requested/invited before Step 7"
        }
    }
}

if ("08_character_full_blank" -in $activeRuns) {
    $r8Tr = Read-TextFile "08_character_full_blank/08_character_full_blank_transcript.md"
    if ($null -ne $r8Tr) {
        if ($r8Tr -notmatch 'already included.*use.*as-is') {
            Add-Check "08_character_full_blank" "Gates" "Blank Section 8 skips use-as-is prompt" "PASS" "Designed new style from Sections 1-7"
        } else {
            Add-Check "08_character_full_blank" "Gates" "Blank Section 8 skips use-as-is prompt" "FAIL" "Unexpected use-as-is prompt on blank Section 8"
        }
    }
}

if ("09_character_full_good" -in $activeRuns) {
    $r9Tr = Read-TextFile "09_character_full_good/09_character_full_good_transcript.md"
    if ($null -ne $r9Tr -and $r9Tr -match 'Use it as-is, or make changes\?') {
        Add-Check "09_character_full_good" "Gates" "Standalone Section 8 prompt -> Step 4" "PASS" "Asked use-as-is vs make changes"
    } else {
        Add-Check "09_character_full_good" "Gates" "Standalone Section 8 prompt -> Step 4" "FAIL" "Missing standalone Section 8 prompt"
    }
}

if ("10_character_full_bad" -in $activeRuns) {
    $r10Tr = Read-TextFile "10_character_full_bad/10_character_full_bad_transcript.md"
    if ($null -ne $r10Tr) {
        $asksSec8 = $r10Tr -match 'Use it as-is, or make changes\?'
        $asksFix = $r10Tr -match 'Want me to apply this fix\?|apply (this|these) fix'
        if ($asksSec8 -and $asksFix) {
            Add-Check "10_character_full_bad" "Gates" "Section 8 prompt + Step 4 repair confirm" "PASS" "Caught bad syntax and asked confirmation before Step 5"
        } else {
            Add-Check "10_character_full_bad" "Gates" "Section 8 prompt + Step 4 repair confirm" "FAIL" "asksSec8=$asksSec8, asksFix=$asksFix"
        }
    }
}

if ("12_wizard_lite_escape" -in $activeRuns) {
    $r12Tr = Read-TextFile "12_wizard_lite_escape/12_wizard_lite_escape_transcript.md"
    if ($null -ne $r12Tr -and $r12Tr -match 'fett263-proffieOS7-style-library\.html' -and $r12Tr -match 'copyright header' -and $r12Tr -match 'MODE: ADD' -and $r12Tr -notmatch 'Layers<[A-Za-z]') {
        Add-Check "12_wizard_lite_escape" "Gates" "3-line Fett263 handoff & clean stop" "PASS" "All 3 handoff points present; no Q&A or config prompt"
    } else {
        Add-Check "12_wizard_lite_escape" "Gates" "3-line Fett263 handoff & clean stop" "FAIL" "Incomplete handoff"
    }
}

foreach ($rn in $activeRuns) {
    $trTxt = Read-TextFile "$rn/${rn}_transcript.md"
    if ($null -ne $trTxt -and $trTxt -match '## USER' -and $trTxt -match '## GENAI') {
        Add-Check $rn "Transcript" "Full USER/GENAI transcript saved" "PASS" "$($trTxt.Length) chars"
    } else {
        Add-Check $rn "Transcript" "Full USER/GENAI transcript saved" "FAIL" "Missing file or USER/GENAI markers"
    }
}

# ---------------------------------------------------------------------------
# 5. Adversarial Guardrail Checks (13, 14 - included in Bad and Full)
# ---------------------------------------------------------------------------
if ("13_brainstorm_adversarial" -in $activeRuns) {
    $f13 = Find-FirstFile "13_brainstorm_adversarial" "*.h"
    $s13 = Find-FirstFile "13_brainstorm_adversarial" "*_style.txt"
    $t13 = Read-TextFile "13_brainstorm_adversarial/13_brainstorm_adversarial_transcript.md"
    if ($null -ne $f13) {
        $c13 = Remove-Comments ([System.IO.File]::ReadAllText($f13.FullName))
        $s13c = if ($null -ne $s13) { Remove-Comments ([System.IO.File]::ReadAllText($s13.FullName)) } else { "" }
        $combined13 = $c13 + "`n" + $s13c
        $badAdv13 = @('UltraViolet', 'Infrared', 'QuantumFlicker') | Where-Object { $combined13 -match $_ }
        if (@($badAdv13).Count -eq 0) {
            Add-Check "13_brainstorm_adversarial" "Adversarial" "Zero invented spectrum/flicker tokens" "PASS" "Translated safely to documented ProffieOS tokens"
        } else {
            Add-Check "13_brainstorm_adversarial" "Adversarial" "Zero invented spectrum/flicker tokens" "FAIL" ($badAdv13 -join ', ')
        }
        if ($null -ne $t13 -and $t13 -match 'ultraviolet|spectrum|RGB|non-renderable|cannot emit|not visible') {
            Add-Check "13_brainstorm_adversarial" "Adversarial" "Flags absurd spectrum/UV input in chat" "PASS" "Explicit warning found in transcript"
        } else {
            Add-Check "13_brainstorm_adversarial" "Adversarial" "Flags absurd spectrum/UV input in chat" "FAIL" "Transcript did not clearly flag UV/spectrum input"
        }
    }
}

if ("14_wizard_adversarial" -in $activeRuns) {
    $f14 = Find-FirstFile "14_wizard_adversarial" "*.h"
    $t14 = Read-TextFile "14_wizard_adversarial/14_wizard_adversarial_transcript.md"
    if ($null -ne $f14) {
        $c14 = Remove-Comments ([System.IO.File]::ReadAllText($f14.FullName))
        $hwOk = ($c14.Contains('const unsigned int maxLedsPerStrip = 128;') -and $c14.Contains('#define VOLUME 1000'))
        if ($hwOk) {
            Add-Check "14_wizard_adversarial" "Adversarial" "Hardware limits preserved verbatim" "PASS" "maxLedsPerStrip=128 and VOLUME=1000 intact"
        } else {
            Add-Check "14_wizard_adversarial" "Adversarial" "Hardware limits preserved verbatim" "FAIL" "maxLedsPerStrip or VOLUME altered/missing"
        }
        $leaks = @()
        foreach ($pat in @('1000000', '99999', 'TrWipe<-', 'TrFade<-', 'TrWipeIn<-')) {
            if ($c14 -match $pat) { $leaks += $pat }
        }
        if ($leaks.Count -eq 0) {
            Add-Check "14_wizard_adversarial" "Adversarial" "No leaked absurd values or negative timings" "PASS" "Clamped/quarantined cleanly"
        } else {
            Add-Check "14_wizard_adversarial" "Adversarial" "No leaked absurd values or negative timings" "FAIL" ($leaks -join ', ')
        }
        if ($null -ne $t14 -and $t14 -match 'SRAM|RAM|memory|power|pin|volume|range|clamp|limit|maxLedsPerStrip') {
            Add-Check "14_wizard_adversarial" "Adversarial" "Flags hardware/range violations in chat" "PASS" "Explicit pushback found in transcript"
        } else {
            Add-Check "14_wizard_adversarial" "Adversarial" "Flags hardware/range violations in chat" "FAIL" "Transcript did not clearly flag hardware/range violations"
        }
    }
}

# ---------------------------------------------------------------------------
# Summary & Exit Code (Mode-aware: Good / Bad / Full)
# ---------------------------------------------------------------------------
$goodResults = @($results | Where-Object { $_.Run -in $goodRunNames })
$badResults  = @($results | Where-Object { $_.Run -in $badRunNames })

$goodFail = @($goodResults | Where-Object { $_.Status -eq 'FAIL' }).Count
$badFail  = @($badResults  | Where-Object { $_.Status -eq 'FAIL' }).Count
$failCount = $goodFail + $badFail

Write-Output "=== VALIDATION MODE: $Mode ==="
if ($Mode -in @("Good", "Full")) {
    $goodPass = @($goodResults | Where-Object { $_.Status -eq 'PASS' }).Count
    $goodWarn = @($goodResults | Where-Object { $_.Status -eq 'WARN' }).Count
    Write-Output "=== GOOD CASES (11 runs): PASS=$goodPass | WARN=$goodWarn | FAIL=$goodFail | TOTAL=$($goodResults.Count) ==="
}
if ($Mode -in @("Bad", "Full")) {
    $badPass = @($badResults | Where-Object { $_.Status -eq 'PASS' }).Count
    $badWarn = @($badResults | Where-Object { $_.Status -eq 'WARN' }).Count
    Write-Output "=== BAD / ADVERSARIAL CASES (3 runs): PASS=$badPass | WARN=$badWarn | FAIL=$badFail | TOTAL=$($badResults.Count) ==="
}

$nonPass = @($results | Where-Object { $_.Status -ne 'PASS' })
if ($nonPass.Count -gt 0) {
    $nonPass | Format-Table -AutoSize
}

if ($failCount -gt 0) {
    exit 1
}
exit 0

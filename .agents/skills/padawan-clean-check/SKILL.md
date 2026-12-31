---
name: padawan-clean-check
description: >-
  Run a repeatable, zero-context cold audit of PADAWAN (Proffie AI Design
  Assistant & Wizard for Almost Newbies) template and documentation files
  (`PADAWAN_template.h`, `README.md`, and `character_template.txt`) to catch
  contradictions, rule drift, prompt-execution traps, and ProffieOS 7.x/8.x
  syntax errors before live testing or release. Use when the user asks for a
  "clean check", "clean context check", "cold check", "consistency check", or
  "audit" of PADAWAN files.
---

# padawan-clean-check

Run a repeatable, zero-context audit of the PADAWAN (*Proffie AI Design
Assistant & Wizard for Almost Newbies*) ProffieOS template and documentation
files to catch ambiguities, contradictions, prompt-execution traps, ProffieOS
syntax errors, or rule drift before live testing or release.

## When to Use

- The user asks for a "clean check", "clean context check", "cold check",
  "consistency check", or "audit" of `PADAWAN_template.h`, `README.md`, or
  `character_template.txt`.
- The user wants to verify that all `LAYOUT: FLAT` prompts in `README.md` align
  cleanly with `PADAWAN_template.h`.
- The user updated the template, README, or character sheet and wants a quick
  regression check before testing, committing, or releasing.

## Steps

### 1. Enforce True Zero-Context Isolation

- **Always delegate the audit to a fresh read-only `research` subagent**
  (`invoke_subagent` with `TypeName: "research"`, `Role: "Zero-Context PADAWAN
  Auditor"`). Do **not** pass prior chat edits, history, or assumptions into the
  subagent prompt—only pass the target file paths, optional ProffieOS header
  path, and the checklist below.
- If subagents are unavailable, treat the files strictly on their own merits
  without filling gaps from prior chat memory.

### 2. Locate and Read the Target Files

Pass the latest target files in priority order:

1. **Local repository files (default):**
   - `README.md`
   - `templates/PADAWAN_template.h`
   - `templates/character_template.txt`
   *(Or any specific files attached/named by the user.)*
2. **Google Drive fallback (only if local files are unavailable or the user asks
   to audit Drive copies):** Use `gdrive` / `gdocs` to read the current working
   copies (`PADAWAN_template-workingversion.h`, `README.md`,
   `character_template`) and ignore older archive/duplicate copies.
3. **ProffieOS source headers (optional verification):** If a local `ProffieOS/`
   checkout is accessible, cross-check C++ signatures, types, prop behavior, and
   `presets.ini` rules directly against `styles/`, `functions/`, `props/`, and
   `common/`.

### 3. Apply the Scope Filter

- Honor the `Review Note` in `PADAWAN_template.h`: **ignore `LAYOUT: MODULAR`
  edge cases, folder trees, or ambiguities** unless the user explicitly asks to
  audit `LAYOUT: MODULAR`.
- Read-only audit only—do not modify files during the check unless the user
  subsequently asks to apply fixes.

### 4. Audit `PADAWAN_template.h` Against the Core Checklist

- **C++ & Header Hygiene:**
  - Every `/*` / `/**` block comment has a matching `*/` (especially before
    `#endif`).
  - `#ifndef` / `#define` / `#endif` include guards are balanced and outside any
    comment.
  - No unused or stray `#define` macros that conflict with the "do not echo
    template" guardrail.
  - No Google Docs copy-paste whitespace artifacts (double-spaced blank lines
    breaking tables or sentences).
- **Header Metadata & Review Note:**
  - Version, date, author, MIT license, and correct initialism (*Proffie AI
    Design Assistant & Wizard for Almost Newbies*) match across
    `PADAWAN_template.h`, `README.md`, and `character_template.txt`.
  - Explicit `Review Note` instructs reviewers to ignore `LAYOUT: MODULAR`
    ambiguities unless asked.
- **Operational Matrix, Directives & Degradation Rules:**
  - Defaults are explicitly marked (`BUDGET: FULL`, `SCOPE: FULL_CONFIG`,
    `POSITION: FIRST`, `LAYOUT: FLAT`) and no undocumented layout modes (such as
    `INLINE`) are listed.
  - `LOW CHATTER / NO VICTORY LAPS` is scoped to code/config output turns so it
    does not conflict with interactive modes (`BRAINSTORM`, `WIZARD`), Step 4
    plain-English feedback, Steps 6–8 prompts, or `STYLE_ONLY` splice notes.
  - `Commenting Density` applies full-file line-by-line commenting only to
    `MODE: CLEANUP + BUDGET: FULL` (compact block-level under `BUDGET: TIGHT`),
    while style-adding modes (`ADD`, `CHARACTER`, `WIZARD`) comment only the new
    alias/preset and leave existing presets, hardware, and wiring untouched.
  - Full-config modes forbid truncation/omission placeholders while explicitly
    permitting targeted `// TODO:` stubs with sanity-check notes when details
    are unknown.
  - `BUDGET: TIGHT` preserves existing inline comments and copyright/attribution
    headers in `MODE: ADD` and still emits all 3 Section 5 preview helpers.
  - `SCOPE: STYLE_ONLY` specifies the `using <PRESET>_Blade1` alias block,
    single `presets[]` entry, brief splice note, and all 3 preview helpers (no
    invalid `Layers<...>()` syntax).
  - Automatic Degradation never forces `MODE: CLEANUP` down to `STYLE_ONLY`
    (keeps `SCOPE: FULL_CONFIG` with `BUDGET: TIGHT`).
- **Shared Downstream Pipeline (Steps 4–9):**
  - **Step 4:** `[STYLE-GEN & VALIDATION]` scope is consistent—`MODE: ADD`
    validates supplied styles as-is (applying authoring/repair rules only with
    user confirmation), while `CHARACTER`, `WIZARD`, and `BRAINSTORM` YES apply
    full authoring + validation rules.
  - **Step 5 / Section 5:** All 3 preview helpers are consistent across the
    template and README: (a) minified, comment-stripped Style Editor URL capped
    at `<= 1,800` chars on the encoded `?S=` payload (bare URL + paste
    instructions if exceeded, attributed to profezzorn's Style Editor), (b) raw
    unencoded `Layers<...>` block (stripped of `StylePtr<...>()`), and (c)
    downloadable `<preset>_style.txt`.
  - **Step 6:** Single confirmation prompt before requesting the config `.h`.
  - **Step 7:** Late Config Upload Gate asks for config `.h`, SD card sound font
    folder name, short display name, and track path (`tracks/font.wav`).
  - **Step 8:** Post-Upload Audit covers `NUM_BLADES` / multi-blade prompt,
    4-option duplicate preset check (1. Overwrite, 2. Next free number, 3.
    Different name, 4. Abort), `";common"` font path check, accurate prop
    mismatch check (props that don't support `EFFECT_POWERSAVE` /
    `EFFECT_BATTERY_LEVEL` such as default `saber.h`, NOT falsely flagging
    1-button Fett263 or BC props), stock quirks, and
    `KEEP_SAVEFILES_WHEN_PROGRAMMING` / `presets.ini` warning.
  - **Step 9:** Defaults to `POSITION: FIRST` (`POSITION: LAST` override) with
    `LAYOUT: FLAT` aliases immediately above `presets[]`.
- **Mode-Specific Rules & Self-Containment:**
  - `MODE: CLEANUP`: Preserves hardware, wiring, blade counts, and copyright
    headers; detects orphaned macros / malformed `BladeConfig` / comma
    mismatches; targets ProffieOS STM32 (Proffieboard) / Teensy Arduino rules
    (not ESP32).
  - `MODE: ADD`: Supports `.txt`/`.h` files and pasted `StylePtr<...>()` /
    `Layers<...>` code; preserves copyright/attribution headers (e.g., Fett263 /
    Fernando da Rosa) and active inline comments; leaves commented-out optional
    lines untouched.
  - `MODE: BRAINSTORM`: Zero-config ideation; embeds Sections 1–7 + optional
    Section 8 in Section 3 so it works without `character_template.txt`; Review
    Gate **YES** drafts Section 8, outputs `<character>.txt`, preserves
    `BUDGET`/`SCOPE` from the active track (e.g., Lite Track stays `TIGHT` +
    `STYLE_ONLY`), and jumps straight to Step 4 (no redundant "use as-is?"
    re-prompt); **NO** outputs only `<character>.txt` with no config upload and
    no preview helpers.
  - `MODE: CHARACTER`: Standalone Section 8 check (`use as-is` vs. `make
    changes`) routes to **Step 4** (not Step 7); Section 3 fields align with
    `character_template.txt`.
  - `MODE: WIZARD`: Offers optional Fett263 Style Library escape hatch (3-line
    handoff to `MODE: ADD`), then 6–8 Q&A + 3–5 bullet confirmation → Steps 4–9.
- **Identifier Hygiene & ProffieOS 7.x/8.x Technical Guardrails:**
  - C++ alias prefixes and modular `.h` filenames sanitized to
    alphanumeric/underscores (lowercase filenames); OLED display strings in
    `presets[]` remain human-readable.
  - `#pragma once` strictly scoped to `LAYOUT: MODULAR` (omitted in `FLAT`).
  - Canonical `Responsive*L` signatures match ProffieOS 7.x/8.x headers (no
    invalid `HUMP`/`EFFECT` args on `ResponsiveClashL`; accurate `SIZE1`/`SIZE2`
    /`LOCATION`/`CONDITION` and `ResponsiveMeltL` defaults).
  - Type safety: `Int<N>` accepts compile-time integer literals only (never
    `Scale<>`/`SwingSpeed<>`); `WavLen<EFFECT_FORCE>` (or zero-arg `WavLen<>`)
    is an integer ms function used inside `*X<>` transitions—fixed-duration
    fallback replaces `WavLen<>` with `Int<2000>`/`Int<3000>` inside `*X<>` or
    replaces the full `TrFadeX<WavLen<...>>` with `TrFade<2000>`/`TrFade<3000>`.

### 5. Audit `README.md` & `character_template.txt` Against `PADAWAN_template.h`

- Check all five `LAYOUT: FLAT` modes (`CLEANUP`, `ADD`, `BRAINSTORM`,
  `CHARACTER`, `WIZARD`) across both Full Track and Lite Track prompts.
- Verify each prompt specifies its `MODE:`, keeps `LAYOUT: FLAT`, sets
  `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` on Lite Track (except `CLEANUP` Lite,
  which keeps `SCOPE: FULL_CONFIG`), matches Steps 4–9 and audit checks, and
  contains no conflicting instructions.
- Verify documentation hygiene: accurate repo paths
  (`templates/PADAWAN_template.h`, `templates/character_template.txt`), valid
  troubleshooting links and accurate `presets.ini` / `NUM_BLADES` / `WavLen`
  advice, consistent `profezzorn` casing, no duplicate Credits sections, and no
  stray Google Docs backslash escapes (`\+`, `\|`, `\&`, `\~`, `\!`, `\)`).

### 6. Deliver a Crisp Pass/Fail Report

- **One-sentence verdict:** State **Pass**, **Pass with Minor Polish**, or
  **Needs Fixes**.
- **Compact checklist table:** Show **Pass**, **Minor Polish**, or **Blocker**
  for each audited area.
- **Concrete findings:** Group remaining issues by severity (**Blocker**,
  **Minor Polish**) with exact `file:line` references and concise, actionable
  fixes. Do not propose speculative rewrites.

## Gotchas

- Do not flag `LAYOUT: MODULAR` rules as blockers or ambiguities during a
  standard clean check unless explicitly asked.
- Do not flag `BUDGET: TIGHT` / `SCOPE: STYLE_ONLY` fallbacks as comment-coverage
  misses when explicitly scoped for constrained tiers.
- Do not rely on prior conversation memory to excuse a missing rule in the file;
  if it is not written in the file, flag it.
- Keep the report tight and scannable so the user can fix blockers immediately.

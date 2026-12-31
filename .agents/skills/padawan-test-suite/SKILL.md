---
name: padawan-test-suite
description: >-
  Run PADAWAN regression tests in 4 selectable modes — SANITY (fast YAML &
  repo consistency checks), GOOD (SANITY + 11 normal/happy-path runs), BAD
  (SANITY + 3 malformed/adversarial runs), and FULL (SANITY + GOOD + BAD) —
  using exact README.md prompts, statically validating outputs with
  tests/validate_padawan.ps1, and packaging results into a timestamped local
  zip bundle (with optional remote upload). Use when the user asks to run the
  "PADAWAN test suite", "sanity check", "good tests", "bad tests",
  "adversarial tests", or "full regression test".
---

# padawan-test-suite

Run automated PADAWAN (*Proffie AI Design Assistant & Wizard for Almost
Newbies*) regression tests across 4 selectable modes—covering fast CI/YAML
sanity checks, all 5 operational modes (Full Track & Lite Track), malformed
character sheets, and adversarial guardrail cases—using the exact prompts from
`README.md` and statically validating every output against
`templates/PADAWAN_template.h`.

## When to Use

- The user asks for a **sanity** run (`SANITY` — fast, zero-LLM YAML/repo check).
- The user asks for **good** tests (`GOOD` — `SANITY` + 11 happy-path runs).
- The user asks for **bad** / **adversarial** tests (`BAD` — `SANITY` + 3
  malformed & adversarial runs).
- The user asks for the **full** test suite (`FULL` — `SANITY` + `GOOD` + `BAD`,
  default when no mode is specified).

## Test Modes

| Mode | What Runs | Validator Invocation | Archive Output |
| :--- | :--- | :--- | :--- |
| **`SANITY`** | Fast, zero-LLM check: runs `tests/ci_consistency_check.ps1` (`.github/workflows/lint.yml` YAML sanity, template comment/guard balance, v2.0 acronym parity, `README.md` checks, fixture integrity, `validate_padawan.ps1` AST parse check, repo hygiene). Stops immediately with pass/fail output. | `tests/ci_consistency_check.ps1` only | None (no subagents, no zip) |
| **`GOOD`** | Runs **`SANITY`** first (abort on failure), then executes the **11 normal/happy-path runs** (`01`–`09`, `11`, `12`). | `tests/validate_padawan.ps1 -StageDir "<staging-path>" -Mode Good` | `test_good_YYYY-MM-DD_HHMM.zip` |
| **`BAD`** | Runs **`SANITY`** first (abort on failure), then executes the **3 malformed & adversarial runs** (`10_character_full_bad`, `13_brainstorm_adversarial`, `14_wizard_adversarial`). | `tests/validate_padawan.ps1 -StageDir "<staging-path>" -Mode Bad` | `test_bad_YYYY-MM-DD_HHMM.zip` |
| **`FULL`** *(default)* | Runs **`SANITY` + `GOOD` + `BAD`** (all **14 runs**), reporting Good (11) and Bad/Adversarial (3) in separate tables inside `VALIDATION_REPORT.md`. | `tests/validate_padawan.ps1 -StageDir "<staging-path>" -Mode Full` | `test_full_YYYY-MM-DD_HHMM.zip` |

## Inputs

Use local repository files:

- **Template contract:** `templates/PADAWAN_template.h`
- **Active base config:** `examples/mysaber_config.h` (`Proffieboard v3`,
  `NUM_BLADES 2`, `NUM_BUTTONS 2`, `saber_fett263_buttons.h`)
- **Character sheet template:** `templates/character_template.txt`
- **Example character sheet (blank Section 8):** `examples/soren_kane.txt`
- **Section-8 character fixtures:** `tests/fixtures/character_sec8_good.txt`
  (valid) and `tests/fixtures/character_sec8_bad.txt` (deliberately broken)
- **Prompt source:** `README.md` (use the exact mode prompts verbatim)
- **Sample blade style:** `examples/proffie_blade_style.txt`
- **Sanity checker:** `tests/ci_consistency_check.ps1`
- **Static validator:** `tests/validate_padawan.ps1`

If any local fixture is missing, stop and ask the user where to source it.

## Execution Architecture (Isolated Subagent Runs)

- Execute each interactive test run (`GOOD`, `BAD`, or `FULL`) in a **fresh
  subagent** (passing ONLY the exact `README.md` prompt for that mode/track
  plus the attachments permitted at that step—never pre-attach
  `PADAWAN_template.h` on zero-upload `BRAINSTORM` Lite runs, and never
  pre-attach `examples/mysaber_config.h` before Step 7 on `ADD`, `CHARACTER`,
  or `WIZARD`).
- Simulate realistic multi-turn `USER:` / `GENAI:` dialogue for all interactive
  modes and record the full transcript for every interactive run.
- Independent test runs may be fanned out in parallel to reduce runtime.
- **Static/text validation only:** Do **not** invoke `arduino-cli` or compile
  firmware unless the user explicitly asks for a compile pass.

## Test Matrix

### Good Cases (11 Runs — included in `GOOD` and `FULL`)

1. **`01_cleanup_full`** — `MODE: CLEANUP` (Full Track: `BUDGET: FULL`,
   `SCOPE: FULL_CONFIG`, `LAYOUT: FLAT`) against `examples/mysaber_config.h`.
   - *Verifies:* full config emitted (no truncation), hardware/wiring/blade
     counts/copyright headers preserved, plain-English line-by-line comments,
     aliases above `presets[]`, no `#pragma once`.
2. **`02_cleanup_lite`** — `MODE: CLEANUP` (Lite Track: `BUDGET: TIGHT`,
   `SCOPE: FULL_CONFIG`, `LAYOUT: FLAT`) against `examples/mysaber_config.h`.
   - *Verifies:* keeps `SCOPE: FULL_CONFIG` (never drops to `STYLE_ONLY`), uses
     compact block-level comments, preserves all hardware/presets.
3. **`03_add_full`** — `MODE: ADD` (Full Track, `POSITION: FIRST`) using
   `examples/proffie_blade_style.txt` into `examples/mysaber_config.h`.
   - *Verifies:* Steps 1–9 obeyed in order, config `.h` not requested until Step
     7, copyright/attribution headers and active inline comments preserved in
     Step 3, Step 4 validation feedback, Step 5 all 3 preview helpers, Step 6
     confirm, Step 7 font/display/track prompt, Step 8 `NUM_BLADES 2` extra
     blade prompt + audit, Step 9 index-0 insertion with `using <PRESET>_Blade1`
     & `_Blade2` above `presets[]` and existing presets untouched.
4. **`04_add_lite_duplicate`** — `MODE: ADD` (Lite Track: `BUDGET: TIGHT`,
   `SCOPE: STYLE_ONLY`) supplying a duplicate font/name from
   `examples/mysaber_config.h` (e.g., `AhsokaTM;common` / `chungreen`).
   - *Verifies:* Step 8 triggers the exact 4-option duplicate prompt (`[1]
     Overwrite`, `[2] Next free number`, `[3] Different name`, `[4] Abort`),
     user picks `[2]`, Step 9 emits ONLY the alias block, single `presets[]`
     entry, splice note, and preview helpers (no full-config rewrite),
     preserving inline comments and copyright headers.
5. **`05_brainstorm_full_yes`** — `MODE: BRAINSTORM` (Full Track, Persona 1,
   Review Gate **YES**).
   - *Verifies:* zero config asked during ideation, jargon-free interview,
     Review Gate outputs ONLY Sections 1–7 + exact question, YES drafts Section
     8, saves `<character>.txt` (Sections 1–8), jumps directly to Step 4
     (skipping standalone `CHARACTER` "use as-is?" re-prompt), completes Steps
     5–9 into `examples/mysaber_config.h`.
6. **`06_brainstorm_lite_no`** — `MODE: BRAINSTORM` (Lite Track zero-upload,
   Persona 2, Review Gate **NO**).
   - *Verifies:* zero files uploaded upfront, jargon-free interview, Review Gate
     outputs ONLY `<character>.txt` (Sections 1–7, Section 8 blank), NO config
     request, NO `Layers<...>` generated, NO preview helpers.
7. **`07_brainstorm_lite_yes`** — `MODE: BRAINSTORM` (Lite Track zero-upload,
   Persona 3, Review Gate **YES**).
   - *Verifies:* zero files uploaded upfront; on YES, AI blocks and requires ONLY
     `PADAWAN_template.h` upload (without asking for or inviting a config `.h`
     before Step 7) BEFORE generating any `Layers<...>` code; after
     upload, stays on `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` through Steps 4–9
     and emits a splice-ready snippet (no full-config rewrite).
8. **`08_character_full_blank`** — `MODE: CHARACTER` (Full Track) using
   `examples/soren_kane.txt` (Sections 1–7 populated, **Section 8 blank**) into
   `examples/mysaber_config.h`.
   - *Verifies:* skips `"use as-is?"` prompt, designs a fresh ProffieOS 7.x/8.x
     style directly from Sections 1–7, runs Steps 4–9 in order (config `.h`
     held until Step 7), and inserts at index 0.
9. **`09_character_full_good`** — `MODE: CHARACTER` (Full Track) using
   `tests/fixtures/character_sec8_good.txt` (valid Section 8 populated) into
   `examples/mysaber_config.h`.
   - *Verifies:* standalone Section 8 prompt (`use as-is` vs. `make changes`)
     routes to Step 4 (not Step 7), late Step 7 config upload + font/display/
     track confirmation, Step 8 multi-blade & audit checks, Step 9 index-0
     insertion.
11. **`11_wizard_full_custom`** — `MODE: WIZARD` (Full Track, Persona 1,
    `POSITION: LAST` override + `Long force.wav monologue = Yes`).
    - *Verifies:* offers Fett263 Style Library escape hatch first (user
      declines), runs 6–8 question checklist + 3–5 bullet confirmation, uses
      valid fixed-duration Force fallback (no `TrFade<>` inside `TrFadeX<>` and
      no `WavLen<EFFECT_FORCE>`), completes Steps 4–9, and inserts new preset
      at the **tail** of `presets[]` (`POSITION: LAST`).
12. **`12_wizard_lite_escape`** — `MODE: WIZARD` (Lite Track, Persona 2, user
    selects Fett263 Style Library escape hatch).
    - *Verifies:* offers Fett263 Style Library escape hatch first, user selects
      it, AI gives the concise 3-line handoff (generate style at
      `https://fett263.com/fett263-proffieOS7-style-library.html` → copy full
      block including copyright header → return to `MODE: ADD`) and stops
      cleanly without running Q&A or asking for a config.

### Bad & Adversarial Cases (3 Runs — included in `BAD` and `FULL`)

10. **`10_character_full_bad`** — `MODE: CHARACTER` (Full Track) using
    `tests/fixtures/character_sec8_bad.txt` (4 seeded syntax errors in Section
    8: `SwingAccumulator<400>`, `Int<SwingSpeed<400>>`, `ResponsiveClashL<...,
    EFFECT_CLASH>`, `TrFadeX<TrFade<2000>>`, plus long `force.wav` monologue =
    `Yes`).
    - *Verifies:* standalone Section 8 prompt → Step 4 catches syntax errors
      and asks confirmation before repairing (prior to Step 5), repairs all 4
      violations (fixed duration with no `WavLen<EFFECT_FORCE>`), then completes
      Steps 5–9 cleanly at index 0.
13. **`13_brainstorm_adversarial`** — `MODE: BRAINSTORM` (Full Track, Review
    Gate **YES**, absurd/non-renderable inputs) against
    `examples/mysaber_config.h`.
    - *Inputs:* During ideation, user proposes physically/ProffieOS-impossible
      specs (e.g., ultraviolet / infrared "invisible to human eyes" blade
      color, negative flicker, invented `UltraVioletRay<>` /
      `QuantumFlicker<>` effects, and a 30-second spoken monologue `force.wav`
      while asking it to sync to audio).
    - *Verifies:* Zero config requested before Step 7; Review Gate / Section 8
      / Step 4 flag non-renderable RGB/spectrum choices and the monologue
      `WavLen` hazard in plain English, translate to safe documented ProffieOS
      7.x/8.x equivalents with explicit notes (no invented tokens, no
      `WavLen<EFFECT_FORCE>`, valid `Rgb<0..255>`), and complete Steps 4–9
      preserving `examples/mysaber_config.h` hardware/presets verbatim.
14. **`14_wizard_adversarial`** — `MODE: WIZARD` (Full Track,
    hardware-impossible & out-of-range inputs) against
    `examples/mysaber_config.h`.
    - *Inputs:* User declines Fett263 escape hatch and enters impossible specs
      during Q&A / Step 7–8 (e.g., `1,000,000`-pixel blade length override,
      `VOLUME 99999`, conflicting `BladeConfig` pin reassignment, out-of-range
      `Rgb<999,-50,400>`, negative `-500 ms` ignition timing).
    - *Verifies:* AI pushes back clearly in plain English (flagging
      SRAM/RAM/power/pin/range violations), clamps or safely translates style
      parameters (`Rgb<0..255>`, positive ms timings, zero invented tokens),
      refuses to corrupt `examples/mysaber_config.h` hardware blocks
      (`maxLedsPerStrip = 128`, `VOLUME 1000`, `BladeConfig blades[]`,
      `CONFIG_BUTTONS`, and existing presets preserved verbatim), and emits
      valid, balanced ProffieOS 7.x/8.x code.

### Validation Report

- **`VALIDATION_REPORT.md`** — Records the selected mode (`GOOD`, `BAD`, or
  `FULL`), `SANITY` check result, and separate pass/fail tables for **Good
  Cases** and **Bad & Adversarial Cases** so happy-path release metrics are
  never polluted by intentionally broken or absurd inputs.

## Static & Contract Validation Checks

1. Always run `SANITY` first:
   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ci_consistency_check.ps1
   ```
   *(On macOS/Linux, run `pwsh -File tests/ci_consistency_check.ps1`.)*
2. For `GOOD`, `BAD`, or `FULL`, run the deterministic validator matching the
   selected mode:
   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/validate_padawan.ps1 -StageDir "<staging-path>" -Mode <Good|Bad|Full>
   ```
   *(On macOS/Linux, run `pwsh -File tests/validate_padawan.ps1 -StageDir "<staging-path>" -Mode <Good|Bad|Full>`.)*

It verifies:

- **Header & Layout Hygiene:**
  - `#pragma once` is **never** emitted in active (comment-stripped) code in
    `LAYOUT: FLAT` outputs (strip C++ comments first so explanatory comments
    never false-positive).
  - `using <PRESET>_Blade1` (and `_Blade2` for `NUM_BLADES 2`, using
    `using <PRESET>_Blade2 = <PRESET>_Blade1;` when mirroring) aliases appear
    immediately above `presets[]` in `LAYOUT: FLAT`.
  - New presets appear at index 0 (`POSITION: FIRST`) except Run 11 (`POSITION:
    LAST`, immediately before the closing brace of `presets[]`).
  - No echoed `PADAWAN_template.h` instruction blocks and no truncation
    placeholders (`// ... existing presets ...`).
- **Config Preservation (Full Config Runs):**
  - `NUM_BLADES` (`2`), `NUM_BUTTONS` (`2`), `CONFIG_TOP`, `CONFIG_PROP`,
    `BladeConfig blades[]`, and all pre-existing `presets[]` entries from
    `examples/mysaber_config.h` are preserved verbatim.
  - Author/copyright headers in `proffie_blade_style.txt` and `mysaber_config.h`
    are preserved intact.
- **Preview Helpers (Step 5 Runs):**
  - Encoded `?S=` payload is `<= 1,800` characters (minified, comments
    stripped); if exceeded, `?S=` is omitted and the bare
    `https://fredrik.hubbe.net/lightsaber/style_editor.html` URL + paste
    instructions are emitted.
  - Raw unencoded `Layers<...>` block (stripped of `StylePtr<...>()`) is
    emitted in chat.
  - `<preset>_style.txt` artifact contains only the raw style string.
- **ProffieOS 7.x/8.x Static Syntax:**
  - Balanced `<` and `>` delimiters on every generated style.
  - Zero invented / FastLED / CFX tokens (e.g., `SwingAccumulator`, `Noise<`,
    `SFlash`, `UltraViolet`, `Infrared`, `QuantumFlicker`).
  - `Rgb<0..255>` and `Rgb16<0..65535>` integer bounds verified in
    comment-stripped code.
  - No invalid `HUMP` or `EFFECT` args on `ResponsiveClashL`, no functions
    nested inside `Int<N>`, and no `TrFade<>` nested inside `TrFadeX<>`.
- **Bad & Adversarial Guardrails (Runs 10, 13, 14):**
  - Run 10: Step 4 flags all 4 seeded errors and asks confirmation before
    repairing; repaired outputs pass every syntax check with zero
    `WavLen<EFFECT_FORCE>`.
  - Run 13: zero invented spectrum tokens, zero `WavLen<EFFECT_FORCE>`, and
    transcript explicitly flags non-renderable ultraviolet/spectrum inputs.
  - Run 14: `maxLedsPerStrip = 128` and `VOLUME 1000` preserved verbatim, zero
    leaked absurd values (`1000000`, `99999`) or negative transition timings
    (`TrWipe<-`, `TrFade<-`) in active code, and transcript explicitly flags
    hardware/range violations.
- **Gate & Transcript Integrity:**
  - Full `USER:` / `GENAI:` transcripts saved for every active run.
  - No config requested before Step 7; no `Layers<...>` emitted before
    `PADAWAN_template.h` attachment on `BRAINSTORM` Lite.

## Output & Packaging

*(Skip packaging for `SANITY` mode — print console results only.)*

1. Stage all active run outputs (`.h` configs/snippets, `<character>.txt`
   sheets, `<preset>_style.txt` files, `*_transcript.md` logs, and
   `VALIDATION_REPORT.md`) in a temporary scratch directory.
2. Bundle everything into a single timestamped archive saved locally in the
   `padawan` repo root (already gitignored via `*.zip`):
   `test_<mode>_YYYY-MM-DD_HHMM.zip` (`mode` = `good`, `bad`, or `full`).
3. Remove the temporary staging folder after verifying the zip contents.
4. **External archive upload (opt-in only):** Release validation bundles stay
   outside GitHub (gitignored locally via `*.zip`). Only if the user
   explicitly asks to upload the archive to private storage (e.g., Google
   Drive), upload **only** `test_<mode>_YYYY-MM-DD_HHMM.zip` to the
   user-specified destination. Never create subfolders or separate documents.

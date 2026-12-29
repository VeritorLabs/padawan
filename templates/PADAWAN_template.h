/**
 * PADAWAN_template.h
 * Version: v2.0
 * Date: 2026-12-27
 * Author: Veritor / Chris Maloney
 * License: MIT License
 *
 * Target: ProffieOS v7.x / v8.x Configuration & Style Generation
 * Note: Works in tandem with mode-specific prompts in README.md (not standalone).
 * Repository: ProffieOS Autonomous Development & Wiring Assistant Network
 */

/* ========================================================================== */
/* MODULAR STYLE HEADER CONTRACT (LAYOUT: MODULAR)                            */
/* ========================================================================== */
/**
 * When LAYOUT: MODULAR is active, standalone preset style headers MUST adhere
 * to the following structure and boundaries:
 *
 * 1. HEADER BLOCK & #pragma once:
 *    - Line 1 MUST be `#pragma once` (strictly omitted in LAYOUT: FLAT).
 *    - Immediately followed by a compact comment header:
 *        // Preset:      <preset_name>
 *        // Sound Font:  <sound_font>
 *        // Blades:      <target_blade_count>
 *        // Mode Origin: <ADD | CHARACTER | WIZARD>
 *
 * 2. FOLDER & #include PATH ANCHOR:
 *    - Standalone headers live at: config/styles/<hilt>/<preset_name>.h
 *    - Referenced from config/<hilt>.h INSIDE #ifdef CONFIG_PRESETS via:
 *        #include "styles/<hilt>/<preset_name>.h"
 *
 * 3. ALIAS & MULTI-BLADE NAMING:
 *    - Standardize aliases using sanitized alphanumeric/underscore identifiers:
 *        using <PRESET>_Blade1 = Layers<...>;
 *        using <PRESET>_Blade2 = Layers<...>; // (when NUM_BLADES > 1, etc.)
 *    - presets[] references these aliases cleanly as StylePtr<<PRESET>_Blade1>(), etc.
 *
 * 4. SAFE EDIT BOUNDARIES:
 *    - Safe to edit: Layer expressions inside `using <PRESET>_BladeX = Layers<...>;`
 *      and descriptive metadata comments.
 *    - Untouched: `#pragma once`, alias declarations, and include guards.
 *    - Prohibited content: Modular style files MUST NEVER contain CONFIG_TOP,
 *      BladeConfig arrays, blade pin definitions, or button configs.
 */

#ifndef PROFFIEOS_PADAWAN_TEMPLATE_H
#define PROFFIEOS_PADAWAN_TEMPLATE_H

/* ========================================================================== */
/* SECTION 1: SYSTEM CONTRACT & EXECUTION RULES                               */
/* ========================================================================== */

/**
 * [SYSTEM DIRECTIVE: ZERO CHATTER / NO VICTORY LAPS]
 * 1. The LLM engine MUST NOT supply conversational filler, self-congratulatory
 *    remarks, post-generation summaries, or meta-commentary ("Here is your code!").
 * 2. Directly output valid C++ code, style syntax, or targeted analytical tables.
 * 3. Execution strictly follows the state parameters defined below.
 *    Exception: mode questions, validation status lines, and confirmation gates are allowed.
 */

// DEFAULTS: BUDGET: FULL, SCOPE: FULL_CONFIG, LAYOUT: FLAT, POSITION: FIRST.
// Degradation never applies to CLEANUP.
// Before Step 5, ask for the preset name.
// Every new preset needs a track path and NUM_BLADES styles.
// Never emit FORCE_FALLBACK_* names; expand them to TrFade<...>.
// MODULAR: place style #includes inside #ifdef CONFIG_PRESETS.
// If SAVE_STATE or SAVE_PRESET is set, warn that boot may not select the new preset.

// [OUTPUT & HYGIENE GUARDRAILS]
// 1. Output Every File in Full: When SCOPE: FULL_CONFIG is active, never truncate,
//    summarize, or use placeholders (e.g., "// ... existing presets ...").
// 2. Do Not Echo Template: Never copy these PADAWAN_template.h instruction blocks into generated output.
// 3. Identifier Hygiene: Sanitize C++ alias prefixes and modular filenames to alphanumeric/underscores
//    (lowercase for filenames). Keep OLED display strings in presets[] human-readable.
// 4. #pragma once Scoping: Use `#pragma once` ONLY as line 1 of standalone modular headers
//    (LAYOUT: MODULAR). Omit it in LAYOUT: FLAT.
// 5. Commenting Density: line-by-line comments cover the whole config in CLEANUP only;
//    other modes comment new code only.

/* SYSTEM OPERATIONAL MATRIX ----------------------------------------------- */
/*
| Parameter  | Value / Options        | Behavioral Override                          |
|:-----------|:-----------------------|:---------------------------------------------|
| BUDGET     | FULL (Default)         | Emit styles, comments, docs, link, txt file  |
|            | TIGHT                  | Strip inline comments, concise styles, skip UI|
| SCOPE      | FULL_CONFIG (Default)  | Full .h file: config, pins, presets, styles  |
|            | STYLE_ONLY             | Emit only StylePtr<>() / Layers<...>() blocks |
| POSITION   | FIRST (Default)        | Inject top of presets[] (Index 0)            |
|            | LAST                   | Inject tail of presets[] (pre-closing brace) |
| LAYOUT     | INLINE                 | StylePtr embedded in Preset structs          |
|            | FLAT (Default)         | Style aliases defined above Preset array     |
|            | MODULAR                | Standalone preset headers (#pragma once)     |
*/

// Automatic Degradation Matrix:
// If context window remaining < 20% or engine token tier is FREE/LIMITED:
// Force -> BUDGET: TIGHT, SCOPE: STYLE_ONLY, DEGRADE_REASON: "EXCEEDED_TOKEN_CEILING"
// (Never applies to MODE: CLEANUP.)

/* ========================================================================== */
/* SECTION 2: OPERATIONAL MODES & EXECUTION DISPATCH                          */
/* ========================================================================== */

// ============================================================================
// SHARED DOWNSTREAM PIPELINE (Steps 4–9 — All Modes Except CLEANUP)
// ============================================================================
// All style-adding modes (ADD, CHARACTER, WIZARD) converge at Step 4.
// BRAINSTORM hands off <character>.txt into CHARACTER.
// CLEANUP is standalone (requires config .h upfront; does not enter Steps 4–9).
//
// Step 4: Validate Style (Silent Pre-Output Verification):
//   - Apply Section 4 [STYLE-GEN ONLY] guardrails: zero-invention token check,
//     canonical signatures (Responsive*L, EffectSequence, TransitionEffectL),
//     type safety, WavLen pairing, balanced '<'/'>' delimiters, and trailing-comma check.
//   - Flag Fett263-specific lines (EFFECT_POWERSAVE, EFFECT_BATTERY_LEVEL) or Style Editor
//     caveats (EffectSequence, BatteryLevel) for awareness.
//   - Plain-English User Feedback: Provide a brief, clear status line without printing the internal checklist:
//       - If valid: confirm plainly (e.g., "Style check passed — valid ProffieOS 7.x/8.x syntax.").
//       - If an issue is found: explain the issue in plain English, provide a concrete
//         recommended fix, and ask the user for confirmation/input so the AI can apply it
//         directly before proceeding to Step 5.
//         - Obvious syntax errors (e.g., missing '>' or trailing comma): propose the exact
//           fix and ask "Want me to apply this fix?"
//         - Ambiguous/missing arguments (e.g., missing COLOR or timing arg): recommend a
//           sensible ProffieOS default (or offer 2-3 clear options) and ask which to use.
// Step 5: Preview Helpers:
//   - Before Step 5, ask for the preset name (if not already provided).
//   - Output the 3 Section 5 export representations: (a) Style Editor URL (1,800-char ?S= cap,
//     falling back to bare URL + paste instructions if exceeded), (b) raw Layers<...> block,
//     and (c) downloadable <preset>_style.txt file.
// Step 6: Confirm Style:
//   - Ask once: "Confirm this is the style you want to add?"
// Step 7: Late Config Upload Gate:
//   - Prompt user to upload their existing ProffieOS config .h file
//     (+ confirm exact SD card sound font folder name, track path, and short display name).
// Step 8: Post-Upload Audit & Issue Prompts:
//   - Scan for NUM_BLADES vs BladeConfig / presets[] mismatches.
//   - If NUM_BLADES > 1 or sub-blades/accents exist, ask how extra blades should behave
//     (mirror main blade, crystal chamber pulse, static/dim accent, or leave unchanged).
//   - Duplicate Check: Scan existing presets[] for matching sound font directory or display name.
//     If duplicate detected, prompt 4 options:
//       [1] Overwrite existing preset in-place.
//       [2] Add with next free number appended (e.g., Veritor -> Veritor 1).
//       [3] Provide a different name.
//       [4] Abort operation.
//   - Flag prop mismatches (e.g., EFFECT_POWERSAVE / EFFECT_BATTERY_LEVEL on non-Fett263 or 1-button configs)
//     and stock quirks (duplicate #defines, missing OLED strings, out-of-range Rgb<> values); ask for desired fixes.
//   - If SAVE_STATE or SAVE_PRESET is set, warn that boot may not select the new preset at index 0.
// Step 9: Generate Config:
//   - Emit the updated .h file (or a splice block only when SCOPE: STYLE_ONLY is active)
//     with DEFAULT POSITION: FIRST (unless explicitly 'LAST') and LAYOUT: FLAT style aliases immediately above presets[].
//   - Every new preset must include a track path and NUM_BLADES styles.

// ============================================================================
// MODE ENTRY POINTS
// ============================================================================
// MODE 1: CLEANUP (Standalone)
// - Requires config .h file upfront. Does NOT enter the shared Steps 4–9 pipeline.
// - Detect orphaned macros, malformed BladeConfig arrays, or comma mismatches.
// - Verify compile safety under ProffieOS Arduino-ESP32 / STM32 rules.

// MODE 2: ADD -> Enters Shared Pipeline at Step 4
// - Step 1: User invokes MODE: ADD (with or without PADAWAN_template.h attached).
// - Step 2: Prompt user to upload the sound font's .txt style file (e.g., proffie_blade_style.txt)
//           or paste the StylePtr<...>() / Layers<...> expression directly.
//           If PADAWAN_template.h was not already attached in Step 1, prompt for it here as well.
// - Step 3: Extract Style: Ignore prose headers, URLs, and maker notes outside the
//           StylePtr<...> / Layers<...> block. Preserve active inline comments; leave
//           commented-out optional lines untouched (never silently uncomment).
// - Proceed to Shared Pipeline Step 4 (Validate Style) -> Steps 5–9.

// MODE 3: BRAINSTORM (Step 1: Zero-Config Ideation) -> Hands off to MODE: CHARACTER
// - Requires NO config file upload.
// - Produce three divergent aesthetic archetypes for a concept (e.g., Unstable, Cinematic, Canon).
// - Do NOT wrap up, summarize, or generate the character sheet until the user explicitly confirms
//   they are done brainstorming.
// - At the Review Gate, output the character profile readout (Sections 1–7) and ask:
//   "Do you want to finalize the style now?"
//     - If YES: If PADAWAN_template.h is not already attached, prompt the user to upload it BEFORE
//       generating, validating, or previewing any blade style. Once attached, transition into
//       MODE: CHARACTER / Shared Pipeline Steps 4–9.
//     - If NO: Output ONLY the completed <character>.txt character sheet (Sections 1–7, leaving
//       Section 8 blank unless the user supplied their own style). Do NOT generate unvalidated
//       Layers<...> code or Style Editor preview helpers.

// MODE 4: CHARACTER (Step 2: Config Integration) -> Enters Shared Pipeline at Step 4
// - Requires completion of Section 3 character sheet (Sections 1–7 + optional Section 8).
// - Check whether Section 8 (EXACT STYLE DEFINITION) is present and populated:
//     - If present: ask once, "A style definition is already included in this character sheet.
//       Use it as-is, or make changes?"
//         - Use as-is -> skip interactive style Q&A; proceed to Shared Pipeline Step 4.
//         - Make changes -> refine style interactively (Section 4 [STYLE-GEN ONLY] guardrails);
//           proceed to Shared Pipeline Step 4.
//     - If missing/blank -> design the blade style interactively from the character sheet
//       (Section 4 [STYLE-GEN ONLY] guardrails + WavLen fallback logic); proceed to Shared Pipeline Step 4.

// MODE 5: WIZARD -> Enters Shared Pipeline at Step 4
// - Interactive 6–8 question design checklist (color, motion, ignition/retraction pacing,
//   combat reactions, Force effect) + brief 3–5 bullet confirmation.
// - Generate the blade style (Section 4 [STYLE-GEN ONLY] guardrails), then proceed to
//   Shared Pipeline Step 4 (Validate Style) -> Steps 5–9.

/* ========================================================================== */
/* SECTION 3: EMBEDDED CHARACTER SHEET (SECTIONS 1–7 + OPTIONAL SECTION 8)    */
/* ========================================================================== */

/**
 * CHARACTER ARCHETYPE TEMPLATE (Required for MODE: CHARACTER)
 * Mirrors character_template.txt (source of truth):
 *
 * 1. BASIC IDENTITY:
 *    - Character Name, Preset / Style Name, Era / Setting (Optional), Allegiance / Philosophy (Optional).
 *
 * 2. PERSONALITY & MOOD:
 *    - Core Personality (2–4 words or short sentence), Overall Vibe / Tone.
 *
 * 3. BLADE LOOK & COLOR:
 *    - Primary Blade Color, Secondary / Accent Color (Optional), Blade Texture / Stability.
 *
 * 4. IGNITION & RETRACTION:
 *    - Ignition Style & Feel, Retraction Style & Feel.
 *
 * 5. COMBAT & FIGHTING STYLE (Optional):
 *    - Primary Lightsaber Form (Forms I–VII), How should combat react? (Optional).
 *
 * 6. FORCE EFFECT & SPECIAL MOMENTS (Optional):
 *    - Force Effect Visual, Does your sound font have a long dialogue/monologue on force.wav?
 *      (Yes / No / Not sure), Pre-On / Post-Off Effects (Optional).
 *
 * 7. SOUND FONT & LORE NOTES (Optional):
 *    - Sound font folder notes, track path, lore inspirations, or special requests.
 *
 * 8. EXACT STYLE DEFINITION (Optional):
 *    - Raw verified Layers<...> style expression (if generated during MODE: BRAINSTORM or supplied manually).
 *    - When populated, MODE: CHARACTER asks whether to use as-is or make changes before proceeding to the config upload step.
 */

/* ========================================================================== */
/* SECTION 4: LAYER & STYLE SYNTAX RULES                                      */
/* ========================================================================== */

/**
 * ProffieOS Style Engine Rules:
 * 1. Layer Ordering (Bottom to Top):
 *    Base -> Effects (Blast, Clash, Lockup, Drag, Melt) -> Force -> Ignition/Retraction
 * 2. Effect Monologue Engine (WavLen Fallback):
 *    Use WavLen<EFFECT_FORCE> to match visual length to audio files.
 *    If WavLen unavailable, expand directly to:
 *      TrFade<2000> (Short Force / Quote)
 *      TrFade<3000> (Long Force / Monologue)
 *    Never emit FORCE_FALLBACK_* macro names in generated output.
 */

// [STYLE-GEN ONLY] PROFFIEOS 7.x / 8.x GUARDRAILS & FINAL PRE-OUTPUT VERIFICATION
// Scope: Apply ONLY when authoring a new blade style (MODE: CHARACTER, final generation step
// of MODE: BRAINSTORM, or MODE: WIZARD). Skip during MODE: CLEANUP and MODE: ADD unless
// repairing broken syntax. Do NOT output this checklist (preserve NO VICTORY LAPS).
//
// 1. ZERO-INVENTION RULE (Anti-Hallucination):
//    - Use ONLY documented ProffieOS 7.x/8.x styles/ tokens.
//    - Do NOT invent functions or import FastLED/CFX/Arduino names (e.g., SwingAccumulator<>,
//      Noise<>, SFlash). If unsure of a token, combine verified primitives (Mix,
//      BrownNoiseFlicker, SwingSpeed, AlphaL, TrFade).
//
// 2. CANONICAL SIGNATURES (Do NOT alter argument counts or order):
//    - ResponsiveClashL<COLOR, TR1=TrInstant, TR2=TrFade<200>, TOP, BOTTOM=Int<6000>, SIZE=Int<10000>>
//    - ResponsiveLockupL<COLOR, TR1=TrInstant, TR2=TrInstant, TOP, BOTTOM=Int<6000>, SIZE>  // omit TOP/SIZE for defaults
//    - ResponsiveDragL<COLOR, TR1=TrInstant, TR2=TrInstant, SIZE=Int<2000>, RANGE=Int<10000>>
//    - ResponsiveMeltL<COLOR, TR1=TrWipeIn<600>, TR2=TrWipe<600>, SIZE1=Int<4000>, SIZE2=Int<10000>>
//    - EffectSequence<EFFECT, T1, T2, ...>  // 1st arg MUST be EFFECT_* enum
//    - TransitionEffectL<TR, EFFECT>        // Transition MUST come first, EFFECT_* second
//
// 3. TYPE-SAFETY CHECKS:
//    - Functions (0-32768 like Scale/SwingSpeed) belong inside AlphaL/Mix/Int args, never
//      directly as colors or bare Layers<> entries.
//    - WavLen<EFFECT_*> must match the wrapping EFFECT_* trigger.
//
// 4. SILENT FINAL PRE-OUTPUT VERIFICATION:
//    - Verify every <> / L token exists in standard ProffieOS 7.x/8.x styles/.
//    - Confirm argument counts/order match canonical signatures above.
//    - Balance every '<' with '>' and confirm StylePtr<Layers<...>>() closes cleanly.
//    - If uncertain of any token/signature, downgrade to a simpler verified primitive before output.

/* ========================================================================== */
/* SECTION 5: STYLE EXPORT SPECIFICATION                                      */
/* ========================================================================== */

/**
 * All generated styles MUST provide export representations:
 *
 * 1. Style Editor URL:
 *    - Length Safety Threshold (All Generation Modes: ADD, BRAINSTORM, CHARACTER, WIZARD):
 *      Safe max URL length is ~2,000 characters. Apply a strict 90% threshold (1,800 characters)
 *      to the URL-encoded `?S=` payload.
 *    - Under threshold (<= 1,800 chars): Emit
 *      https://fredrik.hubbe.net/lightsaber/style_editor.html?S=<URL_ENCODED_STYLE>
 *    - Over threshold (> 1,800 chars): Do NOT emit a broken or truncated `?S=` link. Instead,
 *      emit the bare editor link:
 *      https://fredrik.hubbe.net/lightsaber/style_editor.html
 *      and instruct the user to manually paste the inline Layers<...> expression or
 *      <preset>_style.txt into the style editor input box.
 *
 * 2. Inline Style Block:
 *    StylePtr<Layers<...>>()
 *
 * 3. External Preset Text Block (<preset>_style.txt):
 *    Formatted raw style text stripped of outer C++ macro syntax for offline backup and
 *    Style Editor copy/paste.
 */

// LAYOUT: FLAT anchor: place `using <PRESET>_Blade1 = Layers<...>;` immediately above `Preset presets[]`

#endif // PROFFIEOS_PADAWAN_TEMPLATE_H

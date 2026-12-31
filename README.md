# PADAWAN

***P**roffie **A**I **D**esign **A**ssistant & **W**izard for **A**lmost **N**ewbies*  
A prompt-driven workflow that pairs a C++ header contract (`PADAWAN_template.h`) with the mode-specific prompts in this README, designed to drop into any GenAI chat (Gemini, ChatGPT, Claude, etc.) alongside your ProffieOS config, style snippet, or character idea. It gives the AI strict rules so you get **clean, heavily commented, compile-ready ProffieOS 7.x / 8.x code**—without truncated presets, outdated syntax, or unwanted Edit Mode boilerplate. New presets default to the **first position** (top of `presets[]`) so you can test them immediately on boot, with an optional `POSITION: LAST` override.

---

## Why Use PADAWAN?

You probably bought a Proffie-based saber because you heard about the endless customization. Then you actually looked into how to customize it—and ran straight into a wonderful, deeply capable, and completely overwhelming wall of configurators, forums, and code.

* **The tools are fantastic, but you have to know what you want first:** When you're new to the hobby, it's hard to translate the look and feel in your head into specific blade layers, transitions, and effects.  
* **The community is welcoming, but can be intimidating:** Plenty of people love helping out, but it's easy to feel lost, figure you'll never learn this on your own, and give up before ever flashing a single custom blade.  
* **Even AI needs the right guardrails:** If you try asking a GenAI chat for help on your own, you probably don't know the right questions to ask—or how to keep it from giving you broken or overly complicated output.

This template bridges that gap. It's built to help new (and experienced) users focus on **what you want your blade to look and feel like**, without getting bogged down in **how to make it happen**.

---

## Getting Started (The Traditional Setup)

Before using any GenAI template, you'll want the standard ProffieOS environment set up on your computer. This is the traditional way of customizing a Proffieboard:

1. **Install the Arduino IDE & Proffieboard Plugin:** Follow profezzorn's (Fredrik Hubinette's) official setup instructions at the [ProffieOS Wiki / Hubbe.net](https://fredrik.hubbe.net/lightsaber/proffieos.html) and [The Crucible](https://crucible.hubbe.net/). This installs the software you'll use to verify and upload your saber's code over USB.  
2. **Locate Your Config File:** Your saber's brain is controlled by a single `.h` file inside your `ProffieOS/config/` folder—usually named after your hilt or vendor, such as `89sabers-config.h`, `sabertrio-config.h`, or `my_saber.h`. (Many vendors also include a backup copy on the saber's SD card.) **Always make a backup copy before changing anything.**  
   * **Missing Config File? (Common on Lower-End / TXQ Hilts):** Many budget Proffie sabers do not ship with a backup `.h` file on the SD card, and you cannot pull the exact original config back off the board. Never flash a generic config blindly without confirming your board version (`v2.2` vs. `v3.9`), button count (`1` vs. `2`), pixel count, and wiring. Use these official resources to build a safe baseline first:  
     * [ProffieOS Docs — Your First Config File](https://pod.hubbe.net/config/your-first-config-file.html)  
     * [ProffieOS Official Configuration Generator](https://pod.hubbe.net/config/generator.html) (choose the version matching your board: v1, v2, or v3)  
     * [The Crucible — Creating a Config Without an Original ("No config" thread)](https://crucible.hubbe.net/t/no-config/5152)  
     * [Fett263 OS7 Config Helper](https://www.fett263.com/fett263-os7-config-helper.html) (best once you know your blade configuration)  
3. **Locate `templates/PADAWAN_template.h`:** This file is located under `templates/` in this repo/zip—keep it somewhere handy so you can drop it into your favorite AI chat (Gemini, ChatGPT, Claude, etc.) whenever you want to work on your saber.

Because **`LAYOUT: FLAT`** is the default, every example below keeps your entire setup in one self-contained `.h` file inside `ProffieOS/config/`—no extra folders to manage. Newly generated presets default to the top of `presets[]` (first position) unless specified with `POSITION: LAST`, while style alias definitions (such as `using <PRESET>_Blade1`) cleanly sit above `presets[]`.  
**Note on editable styles:** Style arguments (which let you change colors or settings without reflashing) are optional. If a style uses them, follow the [ProffieOS style arguments list](https://pod.hubbe.net/config/styles/style_arguments.html) so Edit Mode and the Workbench recognize each setting properly. Also keep in mind that on-saber changes are saved in `presets.ini` on the SD card—in ProffieOS 7.x/8.x, reflashing normally refreshes presets unless `KEEP_SAVEFILES_WHEN_PROGRAMMING` is enabled (in which case stale `presets.ini` / `presets.tmp` files override your config until cleared).

## Recommended AI Models & Tiers

Depending on your budget and which AI platform you prefer, you can choose between two main approaches:

* **Full Track (Paid Tiers / Large-Context Workflows):** Best suited for handling full config files, multi-file setups, and complete end-to-end rewrites without worrying about truncation or strict context ceilings.  
* **Lite Track (Free Tiers / Tight Context & Upload Caps):** Focused on lightweight prompting, style-only generation, and zero-upload handoffs to avoid mid-session rate limits, file upload restrictions, or memory cutoffs.

Here are our recommended platforms and how they perform with PADAWAN:

* [**Google AI Studio**](https://aistudio.google.com/)**:** Best free-tier starting point for large context windows and multi-file configs; check current rate limits and regional availability.  
* [**Gemini**](https://gemini.google.com/)**:** Strong option for paid Pro/high-context workflows and Drive/Doc integration.  
* [**Claude**](https://claude.ai/)**:** Reliable C++ structure, strong contract auditing, and noticeably more usable on free/session tiers than ChatGPT; note that full-file rewrites can still hit session/length ceilings.  
* [**ChatGPT**](https://chatgpt.com/)**:** Great for character generation. Best reserved for `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` and the zero-upload `BRAINSTORM (Lite)` handoff; Free-tier upload and context ceilings make untrimmed full-config `CHARACTER` passes prone to restarts.

**Other GenAI Options:** Other platforms—such as Microsoft Copilot, DeepSeek, and OpenRouter—will likely work as well, though they have not yet been validated across full PADAWAN runs.  
**Rule of thumb:** Use `BUDGET: FULL` + `SCOPE: FULL_CONFIG` on paid/large-context runs, and `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` (plus local/script splicing) whenever a chat hits length or upload pressure.  
---

## About Sound Fonts

A sound font is a folder on your saber's MicroSD card that holds all the audio files for a blade—the hum, swings, clashes, ignition, retraction, and Force effects. There are almost certainly several sound fonts already installed on your saber's MicroSD card from the factory. If you want something different, you can also find free third-party sound fonts online—or, as you get further into the hobby, purchase custom fonts from independent sound designers.

* **Free Sound Fonts:**  
  * [Greyscale Fonts — Free Soundfonts](https://www.greyscalefonts.com/free_stuff) (includes Proffie blade styles)  
  * [BVM Sabers — Free & Premium Fonts](https://www.bvm-sabers.co.uk/fonts)  
  * [SaberSourcing — List of Free Lightsaber Sound Fonts](https://sabersourcing.com/list-of-free-lightsaber-sound-fonts/)  
* **Custom Sound Fonts to Purchase (Supporting Community Makers):**  
  * [KSith Saber Fonts](https://www.ksithsaberfonts.com/)  
  * [Greyscale Fonts](https://www.greyscalefonts.com/free_stuff) & [BVM Sabers](https://www.bvm-sabers.co.uk/fonts)  
  * Community maker directory (including Kyberphonic, BlueForce Company, BK Saber Sounds, and more) at [Crystal Focus Soundfont Sellers](https://crystalfocus.net/soundfonts)  
* **Installing Sound Fonts (Helpful Guides):**  
  * [ProffieOS Official Guide — How to Install a New Sound Font](https://pod.hubbe.net/howto/how-to-install-a-new-font.html) (covers copying the folder to your SD card root and safely ejecting)  
  * [CC Sabers — Proffieboard Setup Guide](https://www.ccsabers.com/blogs/ccsabers-blog/proffieboard-saber-setup-guide) (beginner-friendly walkthrough from SD card copy to reflashing)  
  * [Sabertrio — Importing & Installing Sound Fonts](https://sabertrio.com/pages/importing-sound-fonts) (great step-by-step example, especially for Sabertrio hilts)

---

### Clean Up a Stock Config (`MODE: CLEANUP`)

**Why use this:** Vendor stock configs are often messy walls of code with zero comments, making it nearly impossible to tell what each blade layer, color, or sound effect actually does. Running `MODE: CLEANUP` takes your working stock file, leaves your hardware/button wiring untouched, flags structural issues (such as orphaned macros, malformed `BladeConfig` arrays, or comma mismatches), and rewrites the presets cleanly with plain-English comments—so you can understand what your saber already does and learn from it.  
**What you need:**

* Your existing config file (e.g., `89sabers-config.h` or `sabertrio-config.h`)  
* `PADAWAN_template.h`

**How to use it:** Upload both `PADAWAN_template.h` and your stock config file (e.g., `89sabers-config.h` or `sabertrio-config.h`).  
**Full Track (Paid Tiers / Large-Context):** Generates a full config file with comprehensive plain-English comments across every preset and setting:

```

Please follow the attached PADAWAN_template.h and run MODE: CLEANUP on my attached stock config file.
Keep LAYOUT: FLAT so everything stays in one self-contained file.
Preserve all hardware settings, button wiring, and blade counts exactly as they are, and add clear plain-English comments to every line.
```

**Lite Track (Free-Tier / Tight Context):** Use this option to avoid token truncation or lengthy line-by-line commentary when working within tight context limits:

```

Please follow the attached PADAWAN_template.h and run MODE: CLEANUP.
BUDGET: TIGHT
SCOPE: FULL_CONFIG
Keep LAYOUT: FLAT so everything stays in one self-contained file.
Preserve all hardware settings, button wiring, and blade counts exactly as they are, but use compact block-level comments to keep context small and avoid line-by-line prose bloat.
```

---

### Add a Blade Style (`MODE: ADD`)

**Why use this:** Once you find a cool blade style online (or receive one with a sound font), pasting it into `presets[]` without breaking a comma, bracket, or font path can be stressful. `MODE: ADD` introduces the unified 9-step guided workflow (all style-adding modes—**ADD**, **CHARACTER**, and **WIZARD**—share this exact same downstream pipeline from **Step 4–9**, while `MODE: BRAINSTORM` hands off into `MODE: CHARACTER` and `MODE: CLEANUP` remains standalone). It lets you paste or upload the style first, extracts and validates it, provides Style Editor preview helpers, confirms before touching your config, prompts for your config `.h` file at Step 7, audits for issues (like `NUM_BLADES` mismatches, prop mismatches, duplicates, and stock quirks), and safely inserts the preset at the **first position** (top of `presets[]`, unless `POSITION: LAST` is specified) while placing `using <PRESET>_Blade1` aliases above `presets[]` in `LAYOUT: FLAT`.  
**What you need:**

* `PADAWAN_template.h` (can be attached upfront or when prompted)  
* The blade style (a `.txt` file such as `proffie_blade_style.txt`, a `.h` file, or pasted `StylePtr<...>()` / `Layers<...>` code)  
* Your existing config file (e.g., `89sabers-config.h` or `sabertrio-config.h`, uploaded only when prompted at Step 7)  
* A sound font folder name on your saber's MicroSD card (see the [About Sound Fonts](#about-sound-fonts) section above) and your preferred display name

**How to use it (9-Step Workflow):** Start by pasting the prompt (with or without `PADAWAN_template.h` attached). The AI prompts for the style file/text, extracts it (Step 3), validates it (Step 4), provides Style Editor preview helpers (Step 5), asks for confirmation (Step 6), prompts for your config file and font details as the late upload gate (Step 7), audits for issues and prompts for desired fixes (Step 8), and generates the updated config (Step 9).  
**Full Track (Paid Tiers / Large-Context):** Guides you through the 9 steps and rewrites your complete config file with the new preset inserted at the top of `presets[]` by default (or end if `POSITION: LAST` is specified), placing aliases above `presets[]`:  
When the AI prompts you, give either the name of a sound font that is **already on your MicroSD card**, or—if you added a new font—the name of the new folder you copied onto the card. **Important: the name you give must match the exact directory name on the SD card** (spelling, capitalization, and symbols must match).

```
Please follow PADAWAN_template.h and run MODE: ADD using the 9-step workflow:

1. If PADAWAN_template.h is not already attached, prompt me to upload it along with my blade style.
2. Prompt me to upload the sound font's .txt style file (e.g., proffie_blade_style.txt) or paste the StylePtr<...>() / Layers<...> expression directly. Do NOT ask for my config .h file yet.
3. Extract Style: strip surrounding prose and non-copyright maker notes around the style block, preserve all copyright/attribution headers (e.g., Fett263 / Fernando da Rosa) and active inline comments, and leave commented-out optional lines untouched.

4. Validate Style: flag Fett263/Style Editor caveats (EffectSequence, BatteryLevel, EFFECT_POWERSAVE, EFFECT_BATTERY_LEVEL), silently verify tokens, signatures, and </> delimiter balance, confirm in plain English when the style is valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide (a) a URL-encoded ProffieOS Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to the bare editor URL with copy/paste instructions if exceeded), (b) the raw copy/pasteable Layers<...> style expression in chat, and (c) a downloadable <preset>_style.txt file containing only the style string.
6. Confirm Style: ask me to confirm this is the style I want to add before proceeding.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config .h file and confirm the exact SD card sound font folder name and short display name. Also confirm the track path for the new preset (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: check NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), run a 4-option check for duplicate preset names/paths, check for prop mismatches (e.g., EFFECT_POWERSAVE / EFFECT_BATTERY_LEVEL on props that don't support them, such as default saber.h), check ";common", flag stock quirks and KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides, and prompt for my desired fixes.
9. Generate Config: generate my updated full config file, inserting the new preset at the top of presets[] (first position) by default (or POSITION: LAST if requested), keeping LAYOUT: FLAT with using <PRESET>_Blade1 aliases placed above presets[], and leaving existing presets, hardware settings, and button wiring untouched.
```

**Lite Track (Free-Tier / Tight Context):** Upload `PADAWAN_template.h` and the new style (a `.txt`/`.h` file or pasted `StylePtr<...>()` / `Layers<...>` code), holding your config file until prompted at Step 7 for a splice-ready snippet:

```
Please follow PADAWAN_template.h and run MODE: ADD.
BUDGET: TIGHT
SCOPE: STYLE_ONLY

Follow the 9-step workflow:
1. If PADAWAN_template.h is not already attached, prompt me to upload it.
2. Prompt me to upload my sound font's style file (.txt/.h) or paste the StylePtr<...>() / Layers<...> expression directly. Do NOT ask for my config file yet.
3. Extract Style: strip surrounding non-copyright notes, preserve all copyright/attribution headers (e.g., Fett263 / Fernando da Rosa) and active inline comments, and leave commented-out options untouched.

4. Validate Style: flag Fett263/Style Editor caveats (EffectSequence, BatteryLevel, EFFECT_POWERSAVE, EFFECT_BATTERY_LEVEL), verify tokens and </> balance, confirm in plain English when valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly.
5. Preview Helpers: provide (a) a URL-encoded Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to bare URL + paste instructions if exceeded), (b) the raw Layers<...> expression in chat, and (c) a downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want to add.

7. Late Config Upload Gate: prompt me to upload my config .h file, confirm the SD card font folder name, and confirm display name. Also confirm the track path for the new preset (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: identify any issues (NUM_BLADES mismatches, 4-option duplicate preset check, prop mismatches, ";common", stock quirks, KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides) and ask for desired fixes.
9. Generate Config: do NOT rewrite my full config. Emit only the alias block (using <PRESET>_Blade1 to place above presets[]), the single presets[] entry (defaulting to first position / top of presets[] unless POSITION: LAST is requested), and a brief splice note showing where to paste it.
```

**Note:** If you aren't sure of the exact spelling of your sound font folder, you can simply drop a screenshot of your SD card's folder list into the chat.  
---

### Brainstorm a Character (`MODE: BRAINSTORM`)

**Why use this:** Don't have a character sheet filled out yet—and don't want to answer technical lightsaber questions? `MODE: BRAINSTORM` is **Step 1: Zero-Config Ideation**. It turns character creation into a relaxed, free-form "campfire story" conversation with zero Proffie jargon and zero config files required during ideation. You can ramble about an idea, pitch a vibe, or ask for a few contrasting vibe directions. At the Review Gate, if you say **NO**, it outputs only your downloadable character sheet (`<character>.txt`, Sections 1–7) without ever touching a config file. If you say **YES**, it drafts **Section 8: EXACT STYLE DEFINITION**, outputs `<character>.txt` (Sections 1–8), and hands off directly into **Shared Pipeline Steps 4–9** (validation, Style Editor preview helpers, and late Step 7 config integration—staying on `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` on the Lite Track).  
**What you need:**

* `PADAWAN_template.h` (no config file needed for brainstorming!)

**How to use it:**  
**Full Track (Paid Tiers / Large-Context):** Upload `PADAWAN_template.h` upfront (no config file needed) and paste this prompt:

```
Please follow the attached PADAWAN_template.h and run MODE: BRAINSTORM (Step 1: Zero-Config Ideation).
Do NOT ask for or require any config file during ideation.
Start the free-form character brainstorming chat—no Proffie jargon yet. Guide me through character lore, fighting style, blade vibe, ignition/retraction pacing, and sound aesthetic (offer 2–3 contrasting vibe directions if I want inspiration). Do NOT wrap up, summarize, generate the character sheet, or draft a blade style until I explicitly confirm I am ready (keep asking deepening follow-ups or offering options until then).

Review Gate: When I confirm I am ready, output ONLY the character profile readout (Sections 1–7) and explicitly ask: "Do you want to finalize the style now?"
- If I say YES: Since PADAWAN_template.h is attached, draft/refine the blade style into Section 8: EXACT STYLE DEFINITION using standard ProffieOS 7.x/8.x Layers<...> tokens (no invented FastLED/CFX functions, balanced </> delimiters), output the completed downloadable <character>.txt sheet (Sections 1–8), and jump directly into Shared Pipeline Steps 4–9 (skipping the standalone MODE: CHARACTER "use as-is?" re-prompt) for validation, Style Editor preview helpers, and Step 7 late config integration.
- If I say NO: Output ONLY the downloadable <character>.txt sheet covering Sections 1–7 (leaving Section 8 blank unless I supplied my own style) without asking for a config file or emitting preview helpers, so I can save it and return to MODE: CHARACTER later.
```

**Lite Track (Zero-Upload Interview):** Start with zero file uploads to save quota and prevent mid-session memory cutoffs. Paste this prompt first to run the brainstorming interview:

```
Please act as PADAWAN (Proffie AI Design Assistant & Wizard for Almost Newbies) in MODE: BRAINSTORM (Lite - Step 1: Zero-Config Ideation).
BUDGET: TIGHT
SCOPE: STYLE_ONLY
We will do a zero-upload character interview with NO Proffie or C++ jargon and NO config files during ideation.
Ask me questions one or two at a time about my character's background, personality, fighting style, blade vibe, ignition/retraction pacing, and sound aesthetic (offer 2–3 contrasting vibe directions if I want inspiration). Do NOT wrap up, summarize, generate the character sheet, or draft a blade style until I explicitly confirm I am ready (keep asking deepening follow-ups or offering options until then).

Review Gate: When I confirm I am ready, output ONLY the clean character profile readout (Sections 1–7) and explicitly ask: "Do you want to finalize the style now?"
- If I say YES: Prompt me to upload PADAWAN_template.h before generating, validating, or previewing any blade style. Do NOT generate any Layers<...> code until PADAWAN_template.h is attached. Once uploaded, draft/refine Section 8: EXACT STYLE DEFINITION, provide <character>.txt (Sections 1–8), and jump directly into Shared Pipeline Steps 4–9 keeping BUDGET: TIGHT + SCOPE: STYLE_ONLY (skipping the standalone MODE: CHARACTER "use as-is?" re-prompt) for validation, Style Editor preview helpers, and a splice-ready snippet at Step 9.
- If I say NO: Output ONLY the downloadable <character>.txt character sheet covering Sections 1–7 (leaving Section 8 blank unless I supplied my own style) without asking for a config file or emitting preview helpers, so I can save it and proceed to MODE: CHARACTER later.
```

Once you download your confirmed `<character>.txt` sheet, you can save and edit it anytime, then proceed to `MODE: CHARACTER` (Step 2: Config Integration) by uploading `PADAWAN_template.h` and your character sheet.  
---

### Build from a Character Sheet (`MODE: CHARACTER`)

**Why use this:** **MODE: CHARACTER** is **Step 2: Config Integration**. It reads your completed `<character>.txt` character sheet (from `MODE: BRAINSTORM` or edited from scratch) and seamlessly connects into the unified downstream pipeline (Steps 4–9) shared across all style-adding modes. If **Section 8: EXACT STYLE DEFINITION** is present and you choose to **use it as-is**, the AI silently verifies the style and jumps straight into **Step 4: Validate Style** (Step 4 Validate Style → Step 5 Preview Helpers → Step 6 Confirm Style → Step 7 Late Config Upload Gate → Step 8 Post-Upload Audit & Issue Prompts → Step 9 Generate Config). If Section 8 is missing, blank, or you choose to **make changes**, the AI generates or refines the blade style from the character sheet first (applying `[STYLE-GEN & VALIDATION]` guardrails) before proceeding to **Step 4**. You do not need to upload your config file upfront; the AI prompts for your config `.h` file at Step 7 right before generating the final code, where it inspects `NUM_BLADES` (asking how extra blades/accents should behave), checks for duplicates, and flags stock quirks before inserting the new preset at the **first position** (top of `presets[]`, unless `POSITION: LAST` is specified) with `using <PRESET>_Blade1` aliases above `presets[]` in `LAYOUT: FLAT`.  
**What you need:**

* `PADAWAN_template.h`  
* `templates/character_template.txt` (included in the repo/zip)  
* A sound font folder name on your saber's MicroSD card (see the [About Sound Fonts](#about-sound-fonts) section above)

**How to use it:** Upload `PADAWAN_template.h` and your filled `<character>.txt` sheet. Do NOT upload your config file upfront; the AI will prompt for it at Step 7 right before code generation.  
**Full Track (Paid Tiers / Large-Context):** Upload `PADAWAN_template.h` and your character file upfront. The AI reviews the character profile and style, prompts for your config file at Step 7, and rewrites your complete config file at Step 9:  
When the AI prompts you, give either the name of a sound font that is **already on your MicroSD card**, or—if you added a new font—the name of the new folder you copied onto the card. **Important: the name you give must match the exact directory name on the SD card** (spelling, capitalization, and symbols must match).

```
Please follow the attached PADAWAN_template.h and run MODE: CHARACTER (Step 2: Config Integration).
Here is my character profile in the attached character file.
Do NOT ask for my config file upfront.

First, read my character sheet:
- If Section 8 (EXACT STYLE DEFINITION) is present and I choose to use it as-is, run silent verification and jump straight into Step 4 of the shared pipeline.
- If Section 8 is missing/blank (or I choose to make changes), generate or refine the blade style from the character profile first (applying [STYLE-GEN & VALIDATION] guardrails), then proceed to Step 4 of the shared pipeline.

Follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, signatures, caveats, and </> delimiter balance; confirm in plain English when the style is valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide (a) a URL-encoded ProffieOS Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to bare URL + paste instructions if exceeded), (b) the raw copy/pasteable Layers<...> style expression in chat, and (c) a downloadable <preset>_style.txt file containing only the style string.
6. Confirm Style: ask me to confirm this is the style I want to add before proceeding.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config .h file and confirm my SD card sound font folder name, short display name, and track path (e.g., tracks/font.wav) if not already provided in the character sheet.
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), run a 4-option duplicate preset check, check for prop mismatches, verify ";common", flag stock quirks and KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides, and prompt for desired fixes.
9. Generate Config: generate my updated full config file, inserting the new preset at the top of presets[] (first position) by default (or POSITION: LAST if requested), keeping LAYOUT: FLAT with using <PRESET>_Blade1 aliases above presets[], and leaving existing presets, hardware settings, and button wiring untouched.
```

**Lite Track (Free-Tier / Tight Context):** Upload `PADAWAN_template.h` and your character sheet (or paste it inline). Generates only the new character style, preset line, and preview helpers without rewriting or re-commenting your entire stock config, prompting for your config file at Step 7:

```
Please follow the attached PADAWAN_template.h and run MODE: CHARACTER.
BUDGET: TIGHT
SCOPE: STYLE_ONLY
Here is my character profile (attached or pasted inline below).
Do NOT ask for my config file upfront.

First, read my character sheet:
- If Section 8 (EXACT STYLE DEFINITION) is present and I choose to use it as-is, run silent verification and jump straight into Step 4 of the shared pipeline.
- If Section 8 is missing/blank (or I choose to make changes), generate/refine the blade style from the character profile first (applying [STYLE-GEN & VALIDATION] guardrails), then proceed to Step 4 of the shared pipeline.

Follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, caveats, and </> balance; confirm in plain English when valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly.
5. Preview Helpers: provide (a) a URL-encoded Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to bare URL + paste instructions if exceeded), (b) raw Layers<...> expression in chat, and (c) downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want to add.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config .h file right before emitting the splice snippet, and confirm my SD card sound font folder name, short display name, and track path (e.g., tracks/font.wav) if not already provided in the character sheet.
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), run a 4-option duplicate preset check, check for prop mismatches, verify ";common", flag stock quirks and KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides, and prompt for desired fixes.
9. Generate Config: do NOT rewrite or re-comment my existing stock config. Emit only the alias block (using <PRESET>_Blade1 to place above presets[]), the single presets[] entry (defaulting to first position / top of presets[] unless POSITION: LAST is requested), and a brief splice note showing where to paste it.
```

---

### Quick Style Wizard (`MODE: WIZARD`)

**Why use this:** Already know roughly what you want your blade to look like—or prefer a fast, structured checklist instead of a character brainstorm? `MODE: WIZARD` acts like a friendly designer, skipping the lore and first offering a quick escape hatch to browse [Fett263's ProffieOS7 Style Library](https://fett263.com/fett263-proffieOS7-style-library.html) if you want a ready-made canon or Edit Mode style (handing off to `MODE: ADD`). Otherwise, it asks one short batch of 6–8 plain-English questions about color, motion, ignition pacing, combat reactions, and Force effects, confirms the plan in a few bullets, and plugs directly into the shared downstream pipeline (Steps 4–9). It validates the style at Step 4, provides preview helpers at Step 5, confirms at Step 6, prompts for your config file at **Step 7: Late Config Upload Gate**, audits for issues at Step 8, and generates the finished code at Step 9, inserting the new preset at the **first position** (top of `presets[]`, unless `POSITION: LAST` is specified) while placing `using <PRESET>_Blade1` aliases above `presets[]` in `LAYOUT: FLAT`.  
**What you need:**

* `PADAWAN_template.h`  
* A sound font folder name on your saber's MicroSD card (see the [About Sound Fonts](#about-sound-fonts) section above)

**How to use it:** Upload `PADAWAN_template.h`. Do NOT upload your config file upfront; the AI will prompt for it at Step 7 after the Q&A checklist and preview confirmation.  
**Full Track (Paid Tiers / Large-Context):** Offers the optional Fett263 Style Library escape hatch, runs through the Q&A process, moves through the shared Steps 4–9 pipeline (validating, preview helpers, confirmation, Step 7 late config upload, Step 8 audit), and generates your full updated config file at Step 9, inserting the new preset at the top of `presets[]` by default (or end of `presets[]` if `POSITION: LAST` is specified), with aliases above `presets[]`:

```
Please follow the attached PADAWAN_template.h and run MODE: WIZARD.
Do NOT ask for my config file upfront. Offer the optional Fett263 Style Library escape hatch first; if I want a custom style, walk me through the Q&A checklist so we can design one together.

Then follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, signatures, caveats, and </> balance; confirm in plain English when the style is valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide (a) a URL-encoded Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to bare URL + paste instructions if exceeded), (b) raw copy/pasteable Layers<...> expression in chat, and (c) downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config .h file and confirm the exact SD card sound font folder name, short display name, and track path (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), run a 4-option duplicate preset check, check for prop mismatches, verify ";common", flag stock quirks and KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides, and prompt for desired fixes.
9. Generate Config: generate my updated full config file, inserting the new preset at the top of presets[] (first position) by default (or POSITION: LAST if requested), keeping LAYOUT: FLAT with using <PRESET>_Blade1 aliases above presets[], and leaving existing presets, hardware settings, and button wiring untouched.
```

**Lite Track (Free-Tier / Tight Context):** Offers the optional Fett263 escape hatch, runs a fast 6–8 question Q&A and 3–5 bullet confirmation, proceeds through Steps 4–6, prompts for your config file at Step 7, audits at Step 8, and emits only the generated style and splice instructions at Step 9:

```
Please follow the attached PADAWAN_template.h and run MODE: WIZARD.
BUDGET: TIGHT
SCOPE: STYLE_ONLY
Do NOT ask for my config file upfront.

Offer the optional Fett263 Style Library escape hatch first; if I want a custom style, walk me through the 6-8 question design checklist and confirm the plan in 3-5 bullets.
Then follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, caveats, and </> balance; confirm in plain English when valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly.
5. Preview Helpers: provide (a) a URL-encoded Style Editor preview link (if the encoded ?S= payload is <= 1,800 characters / 90% safe URL limit, falling back to bare URL + paste instructions if exceeded), (b) raw Layers<...> expression in chat, and (c) downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config .h file and confirm the exact SD card sound font folder name, short display name, and track path (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), run a 4-option duplicate preset check, check for prop mismatches, verify ";common", flag stock quirks and KEEP_SAVEFILES_WHEN_PROGRAMMING / presets.ini overrides, and prompt for desired fixes.
9. Generate Config: do NOT rewrite my full config. Emit only the alias block (using <PRESET>_Blade1 to place above presets[]), the single presets[] entry (defaulting to first position / top of presets[] unless POSITION: LAST is requested), and a brief splice note showing where to paste it.
```

---

**Style Validation & Generation Verification (ADD Step 4, BRAINSTORM YES finalization, CHARACTER, WIZARD):** Before outputting or integrating a blade style, verify per the `[STYLE-GEN & VALIDATION]` block in `PADAWAN_template.h`—no invented/FastLED/CFX tokens, canonical ProffieOS 7.x/8.x signatures for `Responsive*L` / `EffectSequence` / `TransitionEffectL`, balanced `<`/`>` delimiters, and fallback to simpler verified primitives if uncertain (`MODE: ADD` validates user-supplied styles as-is and only repairs syntax with confirmation). Confirm validity or explain issues, recommend a fix, and ask for confirmation/choice to apply it directly before proceeding to preview helpers.

### Previewing Your New Style

Whenever a blade style enters Shared Pipeline Step 5 (in `MODE: ADD`, `MODE: CHARACTER`, `MODE: WIZARD`, or `MODE: BRAINSTORM` after confirming **YES** at the Review Gate), PADAWAN outputs three preview helpers alongside your config or splice block:

* **Clickable Style Editor Preview Link:** A direct, URL-encoded link (`https://fredrik.hubbe.net/lightsaber/style_editor.html?S=<URL_ENCODED_STYLE>`) minified with comments stripped, emitted only if the encoded `?S=` payload is at or under **1,800 characters** (~90% of the typical ~2,000-character safe URL limit) so you can test and preview the blade animation immediately in your browser. If the encoded `?S=` payload exceeds 1,800 characters, `?S=` is omitted and the bare link (`https://fredrik.hubbe.net/lightsaber/style_editor.html`) is provided instead, with instructions to copy/paste the inline `Layers<...>` block or `<preset>_style.txt` directly into the editor's style text box.  
* **Inline Style Text Block:** A clean, unencoded `Layers<...>` code block right in the chat (stripped of outer `StylePtr<...>()` syntax) for instant copy-pasting into the ProffieOS Style Editor web interface.  
* **Downloadable `<preset>_style.txt` File:** A text file containing solely the raw style string for convenient offline backup and future copy/pasting.

---

### Compile & Flash Your Saber

Once the AI gives you your updated `.h` file:

1. Save the file inside your `ProffieOS/config/` folder (making sure the `#define CONFIG_FILE` line in `ProffieOS.ino` points to your file name, like `"config/89sabers-config.h"`).  
2. Connect your Proffieboard via a **data-capable** micro-USB cable.  
3. Open `ProffieOS.ino` in the Arduino IDE, click **Verify** (the checkmark) to confirm there are zero errors, and click **Upload** (the right arrow) to flash your board.

For full troubleshooting, driver steps, and Zadig / DFU mode help, always refer to the official guides:

* [ProffieOS Official Setup & Upload Guide (Fredrik Hubinette / profezzorn)](https://fredrik.hubbe.net/lightsaber/proffieos.html)  
* [The Crucible (Official ProffieOS Community & Support Forum)](https://crucible.hubbe.net/)

**Tip on `WavLen<EFFECT_FORCE>`:** If a font's `force.wav` is a long dialogue or monologue clip, `WavLen<EFFECT_FORCE>` will stretch the blade effect to match the full track length. Ask the AI to flag this if your font has a long force.wav.  
---

## Troubleshooting

| Issue | Recommended Steps |
| :---- | :---- |
| **Stale presets or old colors/fonts after flashing (`presets.ini` override)** | 1\. Note that older ProffieOS builds (such as OS 5.9) may not use `presets.ini` at all, so skip if your changes already boot.2\. Check whether `KEEP_SAVEFILES_WHEN_PROGRAMMING` is set in your config; if you are changing preset counts or styles, remove/comment it out before flashing and back up `presets.ini` / `presets.tmp` first if you care about on-saber edits.3\. If you don't want to pull the battery or SD card, set Arduino **Tools → USB Type** to **Serial + WebUSB + Mass Storage**, recompile/reflash, access the SD card over USB, back up and clear stale `presets.ini` / `presets.tmp`, and safely eject.See [ProffieOS](https://fredrik.hubbe.net/lightsaber/proffieos.html), [ProffieOS Edit Mode](https://www.fett263.com/proffieOS6-edit-mode.html), and [ProffieOS Docs](https://pod.hubbe.net/POD.html). |
| **Board not detected or upload fails over USB** | 1\. Swap to a known data-capable micro-USB cable (charge-only cables fail uploads).2\. Confirm your Proffieboard plugin/drivers and DFU/BOOT-RESET steps.3\. Close serial monitors or competing tools holding the port.See [ProffieOS](https://fredrik.hubbe.net/lightsaber/proffieos.html). |
| **FLASH memory overflow during compile** | 1\. Check **Tools → USB Type**—switching to **Serial** only (when you don't need Mass Storage during a flash) frees memory.2\. Deduplicate styles with `using` aliases, trim unused defines, and re-verify.See [Saving FLASH Memory](https://pod.hubbe.net/howto/saving-memory.html). |
| **"Error in Font Directory" or missing audio prompts** | 1\. Verify the SD card folder name matches your preset's font string (including `;common` paths) and isn't double-nested.2\. If using Edit Mode/Workbench, confirm required prompt `.wav` files exist in the font/common folders.See [ProffieOS Edit Mode](https://www.fett263.com/proffieOS6-edit-mode.html). |
| **Style Editor preview breaks or won't load a link** | 1\. If the encoded `?S=` payload is over the 1,800-character cap, use the bare Style Editor URL and paste from `<preset>_style.txt`.2\. Strip unsupported preview lines (`EffectSequence` / `BatteryLevel`) only when testing in the browser, keeping your `.h` config intact.See [ProffieOS Docs](https://pod.hubbe.net/POD.html). |
| **New style/preset added, but on-saber edits vanished or can't be edited** | 1\. Remember Workbench and Edit Mode write to `presets.ini` / `presets.tmp` rather than rewriting your `.h` source.2\. Keep a dated backup of your `.ini` files off the SD card and port keepers back into your `.h` config.See [ProffieOS Workbench Thread](https://crucible.hubbe.net/t/question-s-about-proffieos-workbench/7700) and [ProffieOS Edit Mode](https://www.fett263.com/proffieOS6-edit-mode.html). |
| **`NUM_BLADES` mismatch or secondary blade/accent stays dark** | 1\. Verify every preset entry in `presets[]` provides a sound font directory string, a track path, exactly `NUM_BLADES` style pointers, and a display name.2\. Confirm `BladeConfig blades[]` matches your hardware wiring and that `Blade2` (or crystal chamber/accent) was not left empty or omitted.See [ProffieOS Official Setup](https://fredrik.hubbe.net/lightsaber/proffieos.html). |
| **Force visual stays stuck on for 15–30+ seconds (`WavLen<EFFECT_FORCE>` monologue)** | 1\. If your sound font's `force.wav` is a long dialogue or monologue clip, `WavLen<EFFECT_FORCE>` stretches the blade effect to match the full track length.2\. Replace `WavLen<EFFECT_FORCE>` with a fixed integer duration (`Int<2000>` or `Int<3000>`) inside `*X<>` transitions (e.g., `TrFadeX<Int<2000>>`), or replace the entire `TrFadeX<WavLen<EFFECT_FORCE>>` transition with `TrFade<2000>` or `TrFade<3000>`.See [ProffieOS Docs](https://pod.hubbe.net/POD.html). |

## Experimental (Use at Your Own Risk): Modular Mode (`LAYOUT: MODULAR`)

If you manage multiple hilts or keep your configs under Git/source control while pulling ProffieOS updates cleanly, explicitly specify **`LAYOUT: MODULAR`** in your prompt:  
**Note: Work in Progress.** `LAYOUT: MODULAR` is still experimental and will be finalized in a future release. For everyday use, stick with the default `LAYOUT: FLAT`.

* Modular style headers live under:

```
config/
├── <hilt>.h
└── styles/
    └── <hilt>/
        └── <preset_name>.h
```

* Every modular `.h` file begins with `#pragma once`, defines collision-safe `<PRESET>_` color/helper aliases, and exports `using <PRESET>_Blade1 = Layers<...>;` (plus `_Blade2`, `_Blade3`, etc. for multi-blade hilts).  
* Your `config/<hilt>.h` stays concise by referencing `#include "styles/<hilt>/<preset_name>.h"` and calling `StylePtr<<PRESET>_Blade1>()` inside `presets[]`.

All five modes (`MODE: CLEANUP`, `MODE: ADD`, `MODE: BRAINSTORM`, `MODE: CHARACTER`, and `MODE: WIZARD`) still apply when using `LAYOUT: MODULAR`. Instead of keeping everything in one self-contained `.h` file, the AI splits each preset into its own header under `config/styles/<hilt>/<preset_name>.h` and wires it into `config/<hilt>.h` via `#include` (defaulting new presets to the first position / top of `presets[]` unless `POSITION: LAST` is specified). Simply swap `LAYOUT: FLAT` for `LAYOUT: MODULAR` in your prompt:

### Clean Up a Stock Config (`MODE: CLEANUP` — Modular)

```

Please follow the attached PADAWAN_template.h and run MODE: CLEANUP on my attached stock config file.
Use LAYOUT: MODULAR so each preset is split into its own header under config/styles/<hilt>/<preset_name>.h with #include wiring in config/<hilt>.h.
Preserve all hardware settings, button wiring, and blade counts exactly as they are, and add clear plain-English comments to every line.
```

### Add a Blade Style (`MODE: ADD` — Modular)

```
Please follow PADAWAN_template.h and run MODE: ADD.
LAYOUT: MODULAR

Follow the 9-step workflow:
1. If PADAWAN_template.h is not already attached, prompt me to upload it.
2. Prompt me to upload the sound font's style file (.txt/.h) or paste the StylePtr<...>() / Layers<...> expression directly. Do NOT ask for my config file yet.
3. Extract Style: strip surrounding non-copyright notes, preserve all copyright/attribution headers (e.g., Fett263 / Fernando da Rosa) and active inline comments, and leave commented-out options untouched.

4. Validate Style: flag Fett263/Style Editor caveats (EffectSequence, BatteryLevel, EFFECT_POWERSAVE, EFFECT_BATTERY_LEVEL), silently verify syntax and </> balance, confirm in plain English when the style is valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide (a) a URL-encoded Style Editor preview link (under 1,800 characters, falling back to bare URL + paste instructions if exceeded), (b) the raw Layers<...> expression in chat, and (c) a downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want to add.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config file, sound font folder name on SD card, and display name. Also confirm the track path for the new preset (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: identify any issues (NUM_BLADES mismatches, multi-blade behavior, duplicate preset 4-option check, prop mismatches, ";common", and stock quirks) and prompt for desired fixes.
9. Generate Config: emit the new modular header file under config/styles/<hilt>/<preset_name>.h with #pragma once, collision-safe aliases, and using <PRESET>_Blade1 = Layers<...>;, and update config/<hilt>.h with the #include line and the new preset at the top of presets[] (first position) by default (or use POSITION: LAST if requested), leaving existing presets, hardware settings, and button wiring untouched.
```

### Brainstorm a Character (`MODE: BRAINSTORM` — Modular)

```
Please follow the attached PADAWAN_template.h and run MODE: BRAINSTORM (Step 1: Zero-Config Ideation).
Do NOT ask for or require any config file.
Start the free-form character brainstorming chat—no Proffie jargon yet. Guide me through character lore, fighting style, blade vibe, ignition/retraction pacing, and sound aesthetic. Do NOT wrap up, summarize, generate the character sheet, or draft a blade style until I explicitly confirm I am ready (keep asking deepening follow-ups or offering options until then).

Review Gate: When I confirm I am ready, output ONLY the character profile readout (Sections 1–7) and explicitly ask: "Do you want to finalize the style now?"
- If I say YES: If PADAWAN_template.h is not already attached, prompt me to upload it before generating, validating, or previewing any blade style (no Layers<...> code until attached). Once attached, draft Section 8: EXACT STYLE DEFINITION (using standard ProffieOS 7.x/8.x Layers<...> tokens, no invented FastLED/CFX functions, balanced </> delimiters), output the completed <character>.txt sheet, and transition into MODE: CHARACTER (Step 2 / shared pipeline Steps 4–9) using LAYOUT: MODULAR.
- If I say NO: Generate ONLY the downloadable <character>.txt sheet covering Sections 1–7 (leaving Section 8 blank) so I can save it and return to MODE: CHARACTER later.
```

### Build from a Character Sheet (`MODE: CHARACTER` — Modular)

```
Please follow the attached PADAWAN_template.h and run MODE: CHARACTER (Step 2: Config Integration).
Here is my character profile in the attached character file.
Do NOT ask for my config file upfront.

First, read my character sheet:
- If Section 8 (EXACT STYLE DEFINITION) is present and I choose to use it as-is, run silent verification and jump straight into Step 4 of the shared pipeline.
- If Section 8 is missing/blank (or I choose to make changes), generate/refine the blade style from the character profile first (applying [STYLE-GEN & VALIDATION] guardrails), then proceed to Step 4 of the shared pipeline.
- Confirm my sound font folder name and preset display name.

Follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, signatures, caveats, and </> delimiter balance; confirm in plain English when the style is valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide (1) URL-encoded Style Editor link (under 1,800 characters), (2) raw style expression in chat, and (3) downloadable <preset>_style.txt file.
6. Confirm Style: ask me to confirm this is the style I want to add.

7. Late Config Upload Gate: once confirmed, prompt me to upload my existing config file. Also confirm the track path for the new preset (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), check for duplicates, verify ";common", and flag stock quirks.
9. Generate Config: use LAYOUT: MODULAR so the new style is saved in config/styles/<hilt>/<preset_name>.h with #include wiring in config/<hilt>.h, inserting the preset at the top of presets[] (first position) by default (or use POSITION: LAST if specified), keeping all existing presets, hardware settings, button wiring, and blade counts untouched.
```

### Quick Style Wizard (`MODE: WIZARD` — Modular)

```
Please follow the attached PADAWAN_template.h and run MODE: WIZARD.
Do NOT ask for my config file upfront. Walk me through the Q&A so we can design a custom blade style together.

Follow the shared pipeline from Step 4 onward:

4. Validate Style: verify tokens, caveats, and </> balance; confirm in plain English when valid, or explain any issues, recommend a fix, and ask for my confirmation/choice so you can apply it directly before proceeding.
5. Preview Helpers: provide preview helpers (Style Editor link under 1,800 chars, raw style expression, and downloadable <preset>_style.txt file).
6. Confirm Style: ask me to confirm the style.

7. Late Config Upload Gate: prompt me to upload my existing config file. Also confirm the track path for the new preset (e.g., tracks/font.wav).
8. Post-Upload Audit & Issue Prompts: inspect NUM_BLADES (asking how extra blades/accents should behave if multiple blades exist), check for duplicates, and check ";common".
9. Generate Config: use LAYOUT: MODULAR so the new style is saved in config/styles/<hilt>/<preset_name>.h with #include wiring in config/<hilt>.h (defaulting to first position in presets[] unless POSITION: LAST is specified).
```

---

## Roadmap

To keep the template lightweight and approachable, the following enhancements are planned for future releases:

* **Finalize Modular Mode (`LAYOUT: MODULAR`):** Complete testing and standardization of multi-file `#include` layouts, `.ino` / `sketch.yaml` handling, and multi-saber folder organization so Modular Mode graduates out of Experimental status.  
* **Fett263 Button Config Integration:** Opt-in `CONFIG_PROP` (`saber_fett263_buttons.h`) and commented `FETT263_*` menu toggles in `CONFIG_TOP`, kept separate from style behavior.  
* **Configurable `STYLE PREFERENCES` Block:** A key-value header block letting users pre-set `IGNITION_TIMING`, `RETRACTION_TIMING`, `FORCE_TIMING` (`WAV` | `FIXED` | `ASK`), `EDIT_MODE_ARGS`, and `PROP_FILE`.  
* **Optional `RgbArg` / `IntArg` Support:** Opt-in Edit Mode / Workbench argument wrappers for users who want on-the-fly color and timing tuning without forcing those wrappers onto clean default styles.  
* **Style Optimization Pass:** Add a workflow option to inspect an existing blade style (from a config or `.txt` file) and identify ways to simplify or make it more efficient (e.g., reducing redundant layers, flash/RAM overhead, or overly complex transitions) while preserving its visual intent.  
* **Missing-Config Recovery / Baseline Builder Use Case:** Add a dedicated guided workflow for hilts that ship without a backup `.h` file (common on lower-end TXQ installs) to safely gather board version, button count, blade/pixel specs, and SD font folders—and output a clearly flagged baseline config requiring bench verification (or hold in `STYLE_ONLY` mode until hardware wiring is confirmed).

---

## Why AI-Assisted (and Where It Stops)

If you're skeptical of "AI-generated" ProffieOS configs, you should be. A confident hallucination in a `.h` file can waste an evening chasing compiler errors—or worse, push bad defaults onto hardware you paid real money for.

PADAWAN is **not** a one-click "magic saber generator," and it doesn't pretend to replace learning how ProffieOS works. It's prompt-assisted scaffolding with explicit guardrails, built to get past the blank-page wall without hiding what's happening underneath.

### What It Does

* **Formats and structures** presets, soundfont entries, and blade styles into your existing `ProffieOS` config layout.  
* **Walks through choices step by step** (`CLEANUP`, `ADD`, `BRAINSTORM`, `CHARACTER`, `WIZARD`) so you can see and adjust every decision before a file is touched.  
* **Preserves upstream attribution** by keeping copyright headers (such as Fett263's) intact whenever you paste in a style.  
* **Flags what it doesn't know** with explicit `TODO` stubs and sanity-check notes rather than guessing.

### Where It Stops

* **It does not touch your board.** You still review the `.h`, preview styles in [profezzorn's Style Editor](https://fredrik.hubbe.net/lightsaber/style_editor.html), compile in Arduino IDE, and verify on your own hardware.  
* **It cannot reverse-engineer compiled firmware.** If a saber shipped without a `.h` config on the SD card, compiled blade styles are gone—no AI can pull them back off the chip.  
* **It does not scrape or redistribute upstream style libraries.** When you want proven canon looks or OS7/OS8 Edit Mode features, PADAWAN links directly to [Fett263's ProffieOS7 Style Library](https://fett263.com/fett263-proffieOS7-style-library.html) so you can generate the style there and bring it back to `MODE: ADD`.  
* **You still own the safety checks.** Backing up your SD card, confirming data vs. charge-only USB cables, checking `presets.ini`, and testing at safe brightness remain mandatory human steps.

Think of PADAWAN less like an autopilot and more like a strict checklist and template engine: it handles the repetitive syntax and layout work so you can spend your energy verifying and enjoying the saber.

---

## Credits, Upstream Tools & Acknowledgments

PADAWAN is built to work alongside—never replace—the official ProffieOS ecosystem:

* **Author:** Veritor (Chris Maloney)  
* **Co-Design & Drafting:** Gemini AI  
* **Upstream Tools:**  
  * [profezzorn's Style Editor](https://fredrik.hubbe.net/lightsaber/style_editor.html) — visual preview and syntax check for `Layers<...>` blade styles (Fredrik Hubinette / profezzorn)  
  * [Fett263's ProffieOS7 Style Library](https://fett263.com/fett263-proffieOS7-style-library.html) — ready-made canon looks, OS7/OS8 Edit Mode features, and prop documentation (Fernando da Rosa / Fett263)  
* **ProffieOS Ecosystem Luminaries:** Built on the work and documentation of **Fredrik Hubinette (profezzorn)** (ProffieOS), **Fett263** (Style Library, Config Helper, and prop architecture), **NoSloppy**, **Megtooth Sith**, **Sabersense**, **SA22C**, and the broader ProffieOS / Crucible community—with sincere apologies to anyone missed.

*PADAWAN is free and open source. If it saved you time or frustration, consider making an optional [donation](https://webforms.eleoonline.com/FormDatas/73/6fa9080f-7d95-46ae-94cf-610442ba5582) to [Special Strides](https://specialstrides.com/) (EIN: 22-3667820)—an equine-assisted therapy nonprofit that means a great deal to me and my family.*

---

## License (MIT)

Copyright (c) 2026 Chris Maloney

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
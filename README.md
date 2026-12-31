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

## How the Modes & Shared 9-Step Pipeline Work

PADAWAN gives you five focused modes in [templates/PADAWAN_template.h](templates/PADAWAN_template.h):

* **`MODE: CLEANUP`** *(standalone)* — Rewrites a messy stock config with clear plain-English comments and flags structural issues without touching your hardware or wiring.
* **`MODE: ADD`** — Takes an existing blade style (`.txt`, `.h`, or pasted code) and safely integrates it into your config.
* **`MODE: BRAINSTORM`** *(Step 1)* — Zero-config, jargon-free character interview that outputs a downloadable `<character>.txt` sheet (and optionally hands off directly into Steps 4–9).
* **`MODE: CHARACTER`** *(Step 2)* — Turns a filled `<character>.txt` sheet into a verified blade style and integrates it into your config.
* **`MODE: WIZARD`** — Offers a quick Fett263 Style Library escape hatch or runs a fast 6–8 question custom blade checklist.

All style-adding modes (`ADD`, `CHARACTER`, `WIZARD`, and `BRAINSTORM` after confirming **YES** at the Review Gate) share the same **Steps 4–9 pipeline** defined in `PADAWAN_template.h`:

* **Steps 1–3:** Mode-specific input, extraction (preserving copyright headers & inline comments), or style design.
* **Step 4 — Validate Style:** Silently verifies ProffieOS 7.x/8.x tokens, canonical signatures (`Responsive*L`, `EffectSequence`, `TransitionEffectL`), type safety, and `</>` balance per `[STYLE-GEN & VALIDATION]` in `PADAWAN_template.h` (`MODE: ADD` validates user styles as-is and only repairs syntax with confirmation).
* **Step 5 — Preview Helpers:** Outputs the Style Editor link (`<= 1,800`-char encoded `?S=` payload, or bare URL fallback), raw `Layers<...>` block, and downloadable `<preset>_style.txt`.
* **Step 6 — Confirm Style:** Asks you to confirm before touching any config file.
* **Step 7 — Late Config Upload Gate:** Prompts for your config `.h` file plus your SD card sound font folder name, short display name, and track path (e.g., `tracks/font.wav`).
* **Step 8 — Post-Upload Audit:** Checks `NUM_BLADES` / multi-blade behavior, 4-option duplicate presets, `";common"`, prop mismatches, stock quirks, and `KEEP_SAVEFILES_WHEN_PROGRAMMING` / `presets.ini` overrides, then asks which fixes you want.
* **Step 9 — Generate Config:** Emits your updated full `.h` file (`FULL_CONFIG`) or splice-ready alias + `presets[]` snippet (`STYLE_ONLY`), leaving existing presets, hardware, and wiring untouched.

> **Quick Prompt Tips:**
> - **SD Card Sound Font Name:** When prompted at Step 7, give the exact folder name on your MicroSD card (spelling, capitalization, and symbols must match—or drop a screenshot of your SD card's folder list).
> - **Preset Position:** Prompts default to `POSITION: FIRST` (top of `presets[]` for instant testing on boot). Swap to `POSITION: LAST` to append to the end instead.

---

### Clean Up a Stock Config (`MODE: CLEANUP`)

**Why use this:** Vendor stock configs are often messy walls of code with zero comments. `MODE: CLEANUP` preserves your hardware, button wiring, blade counts, and copyright headers, flags structural issues (orphaned macros, malformed `BladeConfig` arrays, comma mismatches), and adds clean plain-English comments.

**What you need:** `templates/PADAWAN_template.h` + your existing config file (e.g., `89sabers-config.h`).

**Full Track (Paid Tiers / Large-Context):** Upload both files and paste:

```
Please follow the attached PADAWAN_template.h and run MODE: CLEANUP on my attached stock config file.
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: FLAT

Preserve all hardware settings, button wiring, blade counts, and copyright headers exactly as they are; flag any structural issues and add clear plain-English line-by-line comments across the config.
```

**Lite Track (Free-Tier / Tight Context):** Upload both files and paste (keeps `SCOPE: FULL_CONFIG` with compact block-level comments to avoid truncation):

```
Please follow the attached PADAWAN_template.h and run MODE: CLEANUP on my attached stock config file.
BUDGET: TIGHT
SCOPE: FULL_CONFIG
LAYOUT: FLAT

Preserve all hardware settings, button wiring, blade counts, and copyright headers exactly as they are; flag any structural issues and use compact block-level comments to stay within tight context limits.
```

---

### Add a Blade Style (`MODE: ADD`)

**Why use this:** Safely integrates a third-party or font-bundled blade style (`.txt`, `.h`, or pasted `StylePtr<...>()` / `Layers<...>` code) through the full Steps 1–9 workflow without breaking commas, brackets, or copyright headers.

**What you need:** `templates/PADAWAN_template.h`, the blade style, and (only when prompted at Step 7) your config `.h` file and SD card font/track details.

**Full Track (Paid Tiers / Large-Context):** Attach `PADAWAN_template.h` (and optionally your style file) and paste:

```
Please follow PADAWAN_template.h and run MODE: ADD.
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: FLAT
POSITION: FIRST

If PADAWAN_template.h or my blade style (.txt/.h file or pasted Layers<...>/StylePtr<...> code) is not already attached, prompt me for it first—do NOT ask for my config .h file until Step 7. Follow Steps 3–9 of PADAWAN_template.h strictly (preserving copyright headers and active inline comments, validating in Step 4, emitting all 3 Step 5 preview helpers, confirming in Step 6, auditing in Step 8, and leaving existing presets/hardware untouched in Step 9).
```

**Lite Track (Free-Tier / Tight Context):** Attach `PADAWAN_template.h` (and optionally your style file), holding your config `.h` until Step 7 for a splice-ready snippet:

```
Please follow PADAWAN_template.h and run MODE: ADD.
BUDGET: TIGHT
SCOPE: STYLE_ONLY
LAYOUT: FLAT
POSITION: FIRST

If PADAWAN_template.h or my blade style (.txt/.h file or pasted Layers<...>/StylePtr<...> code) is not already attached, prompt me for it first—do NOT ask for my config .h file until Step 7. Follow Steps 3–9 of PADAWAN_template.h strictly (preserving copyright headers and active inline comments, running Steps 4–8 without skipping gates, and emitting only the splice-ready alias block, presets[] entry, and splice note at Step 9).
```

---

### Brainstorm a Character (`MODE: BRAINSTORM`)

**Why use this:** Turns character creation into a relaxed, jargon-free "campfire story" conversation with zero config files required during ideation. At the Review Gate, saying **NO** outputs only your downloadable `<character>.txt` sheet (Sections 1–7); saying **YES** drafts **Section 8: EXACT STYLE DEFINITION**, saves `<character>.txt` (Sections 1–8), and hands off directly into **Shared Pipeline Steps 4–9** (staying on `BUDGET: TIGHT` + `SCOPE: STYLE_ONLY` on the Lite Track).

**What you need:** `templates/PADAWAN_template.h` on Full Track (or zero uploads upfront on Lite Track—no config file needed for brainstorming!).

**Full Track (Paid Tiers / Large-Context):** Upload `PADAWAN_template.h` upfront and paste:

```
Please follow the attached PADAWAN_template.h and run MODE: BRAINSTORM (Step 1: Zero-Config Ideation).
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: FLAT
POSITION: FIRST

Do NOT ask for any config file during ideation. Run the free-form, jargon-free character interview (offer 2–3 contrasting vibe directions if I want inspiration), and do NOT wrap up, summarize, or draft a style until I explicitly confirm I am ready. At the Review Gate, output ONLY Sections 1–7 and ask: "Do you want to finalize the style now?"
- If YES: Draft Section 8 per Section 4 of PADAWAN_template.h, output <character>.txt (Sections 1–8), and enter Shared Pipeline Steps 4–9 directly (skipping the standalone MODE: CHARACTER "use as-is?" prompt).
- If NO: Output ONLY <character>.txt (Sections 1–7; leave Section 8 blank unless I supplied a style) with no config prompt and no preview helpers.
```

**Lite Track (Zero-Upload Interview):** Start with zero file uploads to save quota and prevent context cutoffs:

```
Please act as PADAWAN (Proffie AI Design Assistant & Wizard for Almost Newbies) in MODE: BRAINSTORM (Lite - Step 1: Zero-Config Ideation).
BUDGET: TIGHT
SCOPE: STYLE_ONLY
LAYOUT: FLAT
POSITION: FIRST

We will do a zero-upload character interview with NO Proffie/C++ jargon and NO config files during ideation. Ask 1–2 questions at a time covering background, personality, fighting style, blade vibe, ignition/retraction pacing, Force effect / special moments (including whether force.wav is a long dialogue/monologue), and sound aesthetic (offer 2–3 contrasting vibe directions if I want inspiration). Do NOT wrap up, summarize, generate the sheet, or draft a style until I explicitly confirm I am ready.

Review Gate: When I confirm I am ready, output ONLY Sections 1–7 (1. Basic Identity, 2. Personality & Mood, 3. Blade Look & Color, 4. Ignition & Retraction, 5. Combat & Fighting Style, 6. Force Effect & Special Moments, 7. Sound Font & Lore Notes; reserve 8. Exact Style Definition for style finalization) and ask: "Do you want to finalize the style now?"
- If YES: Prompt me to upload ONLY PADAWAN_template.h (do NOT ask for or invite my config .h file until Step 7) BEFORE generating, validating, or previewing any blade style (no Layers<...> code until attached). Once uploaded, draft Section 8 per Section 4, output <character>.txt (Sections 1–8), and jump directly into Shared Pipeline Steps 4–9 keeping BUDGET: TIGHT + SCOPE: STYLE_ONLY (skipping the standalone MODE: CHARACTER "use as-is?" prompt) for a splice-ready snippet at Step 9.
- If NO: Output ONLY <character>.txt (Sections 1–7; leave Section 8 blank unless I supplied a style) with no config prompt and no preview helpers.
```

---

### Build from a Character Sheet (`MODE: CHARACTER`)

**Why use this:** Reads your completed `<character>.txt` sheet (from `MODE: BRAINSTORM` or `templates/character_template.txt`). If **Section 8** is already populated, it asks whether to **use it as-is** or **make changes**; if blank, it designs the style from your profile first, then runs Shared Pipeline Steps 4–9.

**What you need:** `templates/PADAWAN_template.h` + your filled `templates/character_template.txt` (do NOT upload your config `.h` until Step 7).

**Full Track (Paid Tiers / Large-Context):** Upload `PADAWAN_template.h` and your character file upfront, then paste:

```
Please follow the attached PADAWAN_template.h and run MODE: CHARACTER (Step 2: Config Integration) using my attached character sheet.
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: FLAT
POSITION: FIRST

Do NOT ask for my config .h file upfront. Check Section 8 per MODE 4 of PADAWAN_template.h (ask use-as-is vs. make changes if populated, or design the style per Section 4 if blank), then follow Shared Pipeline Steps 4–9 strictly without skipping any validation, preview, confirmation, or audit gate—leaving existing presets and hardware untouched at Step 9.
```

**Lite Track (Free-Tier / Tight Context):** Upload `PADAWAN_template.h` and attach (or paste) your character sheet for a splice-ready snippet:

```
Please follow the attached PADAWAN_template.h and run MODE: CHARACTER (Step 2: Config Integration) using my character sheet (attached or pasted below).
BUDGET: TIGHT
SCOPE: STYLE_ONLY
LAYOUT: FLAT
POSITION: FIRST

Do NOT ask for my config .h file upfront. Check Section 8 per MODE 4 of PADAWAN_template.h (ask use-as-is vs. make changes if populated, or design the style per Section 4 if blank), then follow Shared Pipeline Steps 4–9 strictly without skipping any gate—emitting only the splice-ready alias block, presets[] entry, and splice note at Step 9.

[Paste character sheet here if not attached]
```

---

### Quick Style Wizard (`MODE: WIZARD`)

**Why use this:** Skips the character lore and first offers a quick escape hatch to [Fett263's ProffieOS7 Style Library](https://fett263.com/fett263-proffieOS7-style-library.html) if you want a ready-made canon or Edit Mode style (handing off to `MODE: ADD`). Otherwise, it walks you through a fast 6–8 question design checklist + 3–5 bullet confirmation and runs Shared Pipeline Steps 4–9.

**What you need:** `templates/PADAWAN_template.h` (do NOT upload your config `.h` until Step 7).

**Full Track (Paid Tiers / Large-Context):** Upload `PADAWAN_template.h` and paste:

```
Please follow the attached PADAWAN_template.h and run MODE: WIZARD.
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: FLAT
POSITION: FIRST

Do NOT ask for my config .h file upfront. Offer the optional Fett263 Style Library escape hatch first; if I want a custom style, run the 6–8 question design checklist and 3–5 bullet confirmation, generate the style per Section 4 of PADAWAN_template.h, and follow Shared Pipeline Steps 4–9 strictly without skipping any gate—leaving existing presets and hardware untouched at Step 9.
```

**Lite Track (Free-Tier / Tight Context):** Upload `PADAWAN_template.h` and paste:

```
Please follow the attached PADAWAN_template.h and run MODE: WIZARD.
BUDGET: TIGHT
SCOPE: STYLE_ONLY
LAYOUT: FLAT
POSITION: FIRST

Do NOT ask for my config .h file upfront. Offer the optional Fett263 Style Library escape hatch first; if I want a custom style, run the 6–8 question design checklist and 3–5 bullet confirmation, generate the style per Section 4 of PADAWAN_template.h, and follow Shared Pipeline Steps 4–9 strictly without skipping any gate—emitting only the splice-ready alias block, presets[] entry, and splice note at Step 9.
```

---

### Previewing Your New Style

Whenever a blade style enters Shared Pipeline Step 5 (in `MODE: ADD`, `MODE: CHARACTER`, `MODE: WIZARD`, or `MODE: BRAINSTORM` after confirming **YES** at the Review Gate), PADAWAN outputs three preview helpers at Step 5 (before requesting your config file or generating your final Step 9 config/splice block):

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

All five modes (`CLEANUP`, `ADD`, `BRAINSTORM`, `CHARACTER`, and `WIZARD`) work with `LAYOUT: MODULAR`. Instead of duplicating separate prompts, simply change **`LAYOUT: FLAT`** to **`LAYOUT: MODULAR`** in any prompt above—the AI will emit `config/styles/<hilt>/<preset_name>.h` (with `#pragma once`, sanitized aliases, and `using <PRESET>_Blade1 = Layers<...>;`) and wire `#include "styles/<hilt>/<preset_name>.h"` into `config/<hilt>.h` (defaulting to `POSITION: FIRST` unless `POSITION: LAST` is specified).

**Example (`MODE: ADD` — Modular):**

```
Please follow PADAWAN_template.h and run MODE: ADD.
BUDGET: FULL
SCOPE: FULL_CONFIG
LAYOUT: MODULAR
POSITION: FIRST

If PADAWAN_template.h or my blade style (.txt/.h file or pasted Layers<...>/StylePtr<...> code) is not already attached, prompt me for it first—do NOT ask for my config .h file until Step 7. Follow Steps 3–9 and the Modular Appendix of PADAWAN_template.h strictly without skipping any gate.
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
================================================================================
  PoE2 Act 1–4 Layout · Hint · Reward Guide & Translucent Overlay (v8.9.3 · EN)
  Created by German Suplex YouTube (https://www.youtube.com/@german2339)
================================================================================

1. GitHub-Standard Package Files (Clear KR / EN Separation)
   - index.html         : Unified Act 1–4 Guide (Confidence · Special Tiles · Seed A/B · 2x Icons · +20% Labels)
   - run_overlay_en.bat : [English] One-click Windows no-install overlay launcher
   - run_overlay_kr.bat : [Korean]  One-click Windows no-install overlay launcher
   - overlay_helper.ps1 : Background-free crop, auto vertical fit, Alt-Tab hide & Log/OCR engine
   - README.md          : GitHub repository main page (Bilingual KR / EN)
   - README_EN.txt      : English User Guide (this file)
   - README_KR.txt      : Korean User Guide
   - .gitignore         : Standard Git ignore rules

2. Recommended Preparation: Clear Existing Log Files
   - Over long play sessions, Client.txt (or KakaoClient.txt) inside the game's logs folder
     can grow to hundreds of megabytes.
   - While the overlay scans backward up to 4 MB from the end of the file, clearing old log
     files once is recommended for fastest initial detection and smooth operation:
     1) Completely close Path of Exile 2 and any running overlay instance.
     2) Open your game's logs folder:
        • Steam Client     : ...\Steam\steamapps\common\Path of Exile 2\logs
        • Standalone (GGG) : C:\Program Files\Grinding Gear Games\Path of Exile 2\logs
        • Epic Games       : C:\Program Files\Epic Games\PathOfExile2\logs
        • Kakao Client     : C:\Daum Games\Path of Exile2\logs
     3) Keep the logs folder itself, and delete all existing .txt files inside it.
     4) Relaunch PoE2; a clean log file will be created automatically.

3. PC Single-Monitor Quick Start (No-Install Overlay)
   1) Close any previous overlay window or bottom-right taskbar tray icon first.
   2) Extract all files from the ZIP archive into a folder.
   3) Double-click [run_overlay_en.bat] (or run_overlay_kr.bat for Korean UI).
      * If a blue "Windows protected your PC" prompt appears, click [More info] -> [Run anyway].
        This is a standard Windows notice for unsigned personal scripts; you can inspect the full
        source code of overlay_helper.ps1 in Notepad at any time.
   4) In PoE2, go to Options -> Graphics -> Display Mode and select [Windowed Fullscreen].

4. Key v8.9.3 Highlights
   - Windows Defender False-Positive Mitigation (New in v8.9.3):
     • Removed conhost --headless, Base64 decoding, and runtime BOM file rewrites from batch
       launchers in favor of standard -File execution (overlay_helper.ps1 pre-saved as UTF-8 BOM).
     • Replaced Win32 GetAsyncKeyState with standard .NET Control.MouseButtons and removed
       sensitive Chromium security-disabling flags to reduce antivirus false positives.
   - Pattern Confidence Badges & 22-Zone Practical Hints:
     • Displays [Certain / High / Medium / Random] badges across all 74 zones, paired with
       PoE2DB-verified pathfinding cues and speedrun CP-respawn tips (EN & KR).
   - 10 Special-Tile & Wall-Hug Diagrams + 6-Zone [Seed A / B] Toggle:
     • Wheel, Ribbed, Head, Wing, Crown, and G-tile silhouettes + neon Wall-Hug guide lines.
     • 1-click [Seed A / B] layout switcher for Clearfell, Manor Ramparts, Ogham Manor,
       Vastiri Outskirts, Buried Shrines, and Deshar.
   - 5-Color Distinction · 2x Icons · +20% Anti-Occlusion Minimap Labels:
     • Cyan (Hints), Crimson Red (Boss), Pure Gold (Permanent), Neon Lime (Season Fixed),
       Lavender Purple (Fixed), plus 2x tactical icons and translucent +20% labels.
   - Max-Size Minimap & Zero-Clip Auto Vertical Height (Notes Preserved):
     • Minimap stays at 100% width; window height auto-adjusts on zone change, resize, seed
       switch, or note edits and prevents clipping even if manually shrunk.
   - Alt-Tab Auto-Hide & Sync Popup Suppression:
     • Auto-hides 0.25s after switching away from PoE2; restores focus-free on return.
     • Suppresses Edge/Chrome sync prompts while preserving localStorage progress & notes.

5. Hybrid Auto-Zone Sync & Completion Mode A/B Switch
   - Supports both English (Steam/GGG/Epic) and Korean (Kakao/Steam) clients across all 74 zones!
   - Hover over the overlay for 0.35s to reveal top controls, [● Log · Zone], and [Mode A / B].
   - Click [KR / EN] on the top bar anytime to switch the guide, minimaps, and tray menu live.
   - Priority 1 — Game Log Detection (Read-Only, no admin rights required)
   - Priority 2 — Top-Right Screen OCR Fallback (Dual EN/KR Windows built-in OCR)

6. Controls & Global Hotkeys
   - Default State (Pass-Thru): Cards & minimap remain translucent and click-through.
   - Mouse Hover (0.35s): Reveals controls (auto-hides 0.3s after cursor leaves).
   - [Pass-Thru] -> [Edit Mode]: Scale (80–130%), horizontal resize (auto vertical fit), Seed A/B, Notes, Zoom.
   - Ctrl + Alt + Up / Down : Adjust opacity +10% / -10% (25% – 100%)
   - Ctrl + Alt + T         : Toggle Auto-Hover <-> Full Locked Click-Through (Hover Lock)
   - Ctrl + Alt + H         : Hide / Show overlay (also peeks while Alt-Tab hidden)
   - Right-click Tray Icon  : Hover/Lock, Alt-Tab hide, Sync/Mode A·B, Log path, Reset, Exit

7. Console · Dual Monitor · Mobile / Tablet Standalone Usage
   - Open [index.html] directly in any browser (Chrome, Edge, Safari) for 100% offline use.
   - Completion checkboxes, zone notes, and Seed A/B preferences are saved in localStorage.
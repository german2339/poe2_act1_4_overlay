================================================================================
  PoE2 Act 1–4 Layout · Hint · Reward Guide & Translucent Overlay (v8.8 · EN)
================================================================================

1. GitHub-Standard Package Files (Clear KR / EN Separation)
   - index.html         : Unified Act 1–4 Guide (Built-in EN/KR 1-click toggle · Web/Mobile/Overlay)
   - run_overlay_en.bat : [English] One-click Windows no-install overlay launcher
   - run_overlay_kr.bat : [Korean]  One-click Windows no-install overlay launcher
   - overlay_helper.ps1 : Background-free crop, click-through & hybrid Log/OCR auto-sync engine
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

4. Hybrid Auto-Zone Sync & Completion Mode A/B Switch (v8.8)
   - Supports both English (Steam/GGG/Epic) and Korean (Kakao/Steam) clients across all 74 zones!
   - Hover over the overlay for 0.35s to reveal top controls. Directly below the opacity slider,
     you will see [● Log · Zone] (Auto-Sync) and [Mode A: Auto / Mode B: Manual].
   - Click [KR / EN] on the top bar anytime to switch the guide, minimaps, and tray menu live.
   - Priority 1 — Game Log Detection (No Admin Rights Required · Read-Only):
     • Parses PoE2 engine zone transitions ([SCENE] Set Source / [LOADING SCREEN] / You have entered)
       in real time and switches the active guide zone immediately.
     • Custom Install Folder: If auto-detection misses your folder, a quick [Path] button appears
       directly on the bar, or use [Pass-Thru] -> [Edit Mode] -> [Path] (or right-click tray icon).
   - Priority 2 — Top-Right Screen OCR Fallback (Dual EN/KR WinRT OCR):
     • When no log file is attached, built-in Windows 10/11 OCR reads the top-right zone name
       on screen and updates the overlay automatically.
   - Multi-Visit Zone Resolution (1st / 2nd Visit):
     • Zones visited multiple times (The Grelwood, Cemetery of the Eternals, Jungle Ruins) resolve
       automatically to the lowest-numbered uncompleted step.
   - Completion Mode A / B Switch (Click [Mode A / Mode B] or Right-Click Tray Icon):
     • Mode A (Default): Automatically checks off the previous zone when advancing forward to
       the next zone (ignores town returns and backtracking).
     • Mode B (Manual): Keeps completion checkboxes manual while still auto-switching zones and
       using intermediate zone visit history to resolve 1st vs. 2nd visits.

5. Controls & Global Hotkeys
   - Default State (Pass-Thru · Cursor Away):
     Title bar, buttons, and empty background are hidden; only cards & minimap remain translucent
     and click-through.
   - Mouse Hover (0.35s): Reveals top/bottom controls (auto-hides 0.3s after cursor leaves).
   - [Pass-Thru] -> [Edit Mode]:
     Scale (80–130%), Fit Height, Log Path, 4-edge resize drag, Notes, and Map Zoom.
   - Ctrl + Alt + Up / Down : Adjust opacity +10% / -10% (25% – 100%)
   - Ctrl + Alt + T         : Toggle Auto-Hover <-> Full Locked Click-Through (Hover Lock)
   - Ctrl + Alt + H         : Hide / Show overlay
   - Right-click Tray Icon  : Mode switch, Sync/Completion Mode A/B, Log path, Reset position, Exit

6. Console · Dual Monitor · Mobile / Tablet Standalone Usage
   - Open [index.html] directly in any browser (Chrome, Edge, Safari) for 100% offline use.
   - Add ?lang=en to the GitHub Pages URL or click [EN] in the top-right header for English mode.
   - Click [Save HTML] at the top right to export a standalone backup with your progress and notes.

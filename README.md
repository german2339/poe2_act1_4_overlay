# PoE2 Act 1–4 Guide & Background-Free Translucent Overlay (v8.9.3)
**Path of Exile 2 액트 1~4 레이아웃 · 힌트 · 보상 가이드 & 무배경 반투명 오버레이 (한/영 통합 글로벌판)**

* 📺 **YouTube (저먼스플랙스 / German Suplex):** [구독하기 / Subscribe](https://www.youtube.com/@german2339?sub_confirmation=1)
* 🌐 **Web Guide (Korean / 한국어):** `https://german2339.github.io/poe2_act1_4_overlay/`
* 🌐 **Web Guide (English):** `https://german2339.github.io/poe2_act1_4_overlay/?lang=en`
* ⬇️ **PC Overlay Download (Latest ZIP):** [Download Latest Release](../../releases/latest)

---

## 📦 Repository File Structure (GitHub Standard · All-ASCII Filenames)

| File | Language | Description |
| :--- | :---: | :--- |
| `index.html` | KR / EN | Unified Act 1–4 guide with 5-color blocks, confidence badges, special-tile & Seed A/B minimaps, 2x icons & `+20%` labels |
| `run_overlay_kr.bat` | KR | Windows PC no-install overlay launcher (Korean UI) |
| `run_overlay_en.bat` | EN | Windows PC no-install overlay launcher (English UI) |
| `overlay_helper.ps1` | KR / EN | Win32 background-free crop, auto vertical height fit, Alt-Tab auto-hide & hybrid Log/OCR engine |
| `README.md` | KR / EN | GitHub repository landing page (Bilingual) |
| `README_KR.txt` | KR | Notepad-friendly Korean user guide |
| `README_EN.txt` | EN | Notepad-friendly English user guide |
| `.gitignore` | — | Excludes temporary/local settings files |

---

## 🇰🇷 한국어 사용 안내 ([상세 텍스트: README_KR.txt](./README_KR.txt))

### 1. 권장 사전 준비: 기존 `logs` 폴더 비우기
PoE2를 오래 플레이하면 `logs` 폴더의 `KakaoClient.txt` / `Client.txt`가 수백 MB 이상으로 커질 수 있습니다. 대용량 파일에서도 끝에서 역방향 스캔(최대 4MB)으로 작동하지만, **초기 인식 속도와 쾌적한 구동을 위해 기존 로그 파일을 한 번 비워 두시는 것을 권장**합니다.

1. PoE2 게임 클라이언트와 실행 중인 오버레이를 모두 종료합니다.
2. `logs` 폴더(`C:\Daum Games\Path of Exile2\logs`, `...\Steam\steamapps\common\Path of Exile 2\logs` 등)로 이동합니다.
3. **`logs` 폴더 자체는 삭제하지 말고**, 내부의 기존 `.txt` 파일만 전체 삭제한 뒤 게임을 다시 실행합니다.

### 2. PC 싱글 모니터 실행 방법
1. [Releases](../../releases/latest)에서 최신 ZIP 파일을 받아 **압축을 모두 풉니다.**
2. **`run_overlay_kr.bat`**을 더블클릭합니다. *(영문 UI는 `run_overlay_en.bat`)*
   * 파란색 `Windows의 PC 보호` 창이 뜨면 **`[추가 정보] → [실행]`**을 클릭하세요. *(미서명 개인 스크립트 기본 안내이며, `overlay_helper.ps1`을 메모장으로 열어 전체 코드를 직접 확인할 수 있습니다.)*
3. PoE2 인게임 **설정 → 그래픽 → 디스플레이 모드**를 **`[창모드 전체화면]`**으로 설정합니다.

### 3. 주요 기능 (`v8.9.3`)
* **Windows Defender 오탐 방지 런처 정화 (`v8.9.3`):** 배치 파일의 `conhost --headless`·Base64·동적 BOM 덮어쓰기 로직을 제거하고, `overlay_helper.ps1`의 `GetAsyncKeyState`를 .NET 표준 API(`Control.MouseButtons`)로 교체 및 민감한 브라우저 플래그를 정리해 실행 파일 오탐·삭제 위험을 대폭 낮췄습니다.
* **지형 패턴 신뢰도 배지 & 22개 구역 실전 힌트·스피드런 팁:** 74개 전 구역에 **`확정 / 높음 / 보통 / 랜덤`** 신뢰도 배지를 표시하고, PoE2DB 공식 용어 기준 실전 길찾기 단서와 CP 부활 대사·노래 스킵 팁을 한/영 동시 제공합니다.
* **핵심 10구역 특수 타일 · 벽 타기 도식 & 6구역 `[시드 A / B]` 전환:** 바퀴·갈비뼈·머리·날개·왕관·G타일 실루엣과 네온 벽 타기(Wall-Hug) 가이드 선을 반영하고, 시드 반전이 잦은 6개 구역(`클리어펠`, `저택 성벽`, `오검 저택`, `바스티리 외곽`, `묻힌 성소`, `데샤르`)에 1클릭 **`[시드 A / B]`** 전환 토글을 제공합니다.
* **5색 전술 시각 구분 · 2배 아이콘 · 미니맵 폰트 `+20%` 가림 방지:** `시안(환경 힌트)` · `레드(보스 전용)` · `순금 골드(영구 보상)` · `네온 라임(시즌 고정 보상)` · `라벤더 퍼플(고정 보상)` 5색 체계와 2배 확대 아이콘, 반투명 가림 방지 `+20%` 라벨로 반투명 오버레이에서도 즉각 판독됩니다.
* **미니맵 최대 크기 출력 & 창 세로 길이 자동 조절:** 정보 블록이 많은 구역에서도 미니맵이 줄어들지 않고 가로 100% 최대 크기로 출력되며, 구역 전환·가로 폭 변경·시드 전환·메모 편집 시 창 세로 길이가 자동 조절됩니다. *(내용보다 창 높이를 줄이더라도 잘림 없이 전체 내용이 출력되도록 자동 보정)*
* **게임 알트탭(Alt+Tab) 자동 숨김 & 브라우저 동기화 팝업 차단:** PoE2 실행 중 다른 창으로 전환하면 0.25초 뒤 자동 숨김 / 복귀 시 무포커스 즉시 복원되며, Edge/Chrome 동기화 안내를 차단하면서 `localStorage` 체크·메모·시드 선택을 유지합니다.
* **한·영 클라이언트 74개 전 구역 자동 연동 & 완료 방식 A/B:** 1순위 엔진 로그(`[SCENE] Set Source` / `[LOADING SCREEN]`, 관리자 권한 불필요) + 2순위 Windows 내장 한·영 이중 OCR 자동 폴백.
* **1클릭 언어 전환 & 단축키:** 상단 **`[EN / KR]`** 전환 | `Ctrl+Alt+↑/↓` 투명도 | `Ctrl+Alt+T` 호버 잠금 | `Ctrl+Alt+H` 숨기기/보이기 | 트레이 우클릭: 설정 및 종료

---

## 🇺🇸 English Guide ([Detailed Text: README_EN.txt](./README_EN.txt))

### 1. Recommended Preparation: Clear Existing `logs` Files
Over long play sessions, `Client.txt` (or `KakaoClient.txt`) inside the game's `logs` folder can grow to hundreds of megabytes. While the overlay scans backward up to 4 MB from the end of the file, **clearing old `.txt` files inside `logs` once is recommended** for fastest initial sync:

1. Close Path of Exile 2 and any running overlay instance.
2. Open your `logs` folder (`...\Steam\steamapps\common\Path of Exile 2\logs`, `C:\Program Files\Grinding Gear Games\Path of Exile 2\logs`, or `C:\Program Files\Epic Games\PathOfExile2\logs`).
3. **Keep the `logs` folder itself** and delete all `.txt` files inside it, then relaunch PoE2.

### 2. PC Overlay Quick Start
1. Download the latest ZIP from [Releases](../../releases/latest) and **extract all files**.
2. Double-click **`run_overlay_en.bat`** *(or `run_overlay_kr.bat` for Korean UI)*.
   * If a blue **Windows protected your PC** prompt appears, click **`[More info] -> [Run anyway]`**. *(Standard notice for unsigned personal scripts; inspect `overlay_helper.ps1` in Notepad anytime.)*
3. Set PoE2 **Options -> Graphics -> Display Mode** to **`[Windowed Fullscreen]`**.

### 3. Key Features (`v8.9.3`)
* **Windows Defender False-Positive Mitigation (`v8.9.3`):** Removed `conhost --headless`, Base64 decoding, and self-modifying BOM rewrite from batch launchers; replaced Win32 `GetAsyncKeyState` with standard .NET `Control.MouseButtons` and trimmed sensitive Chromium flags in `overlay_helper.ps1`.
* **Pattern Confidence Badges & 22-Zone Practical Hints:** Displays **`Certain / High / Medium / Random`** layout confidence across all 74 zones, paired with PoE2DB-verified pathfinding cues and speedrun CP-respawn tips in both EN and KR.
* **10 Special-Tile & Wall-Hug Diagrams + 6-Zone `[Seed A / B]` Switcher:** Renders Wheel, Ribbed, Head, Wing, Crown, and G-tile silhouettes with neon Wall-Hug lines, plus 1-click **`[Seed A / B]`** layout toggles for 6 mirrored/rotated zones (`Clearfell`, `Manor Ramparts`, `Ogham Manor`, `Vastiri Outskirts`, `Buried Shrines`, `Deshar`).
* **5-Color Hierarchy · 2x Minimap Icons · `+20%` Anti-Occlusion Labels:** High-contrast colors for `Cyan (Hints)`, `Crimson Red (Boss)`, `Pure Gold (Permanent)`, `Neon Lime (Season Fixed)`, and `Lavender Purple (Fixed)`, with 2x icons and translucent `+20%` labels that never obscure terrain lines.
* **Max-Size Minimap & Zero-Clip Auto Vertical Fit:** Keeps the minimap at 100% width and automatically resizes window height on zone change, horizontal resize, seed switch, or note edits without content clipping.
* **Alt-Tab Auto-Hide & Sync Popup Suppression:** Hides 0.25s after switching away from PoE2, restores focus-free on return, and suppresses Edge/Chrome sync prompts while preserving `localStorage` progress & notes.
* **Full EN/KR Auto-Zone Sync (74 Zones) & Mode A/B:** Priority 1 read-only engine log parser + Priority 2 dual EN/KR Windows built-in OCR fallback.
* **Instant Language Switch & Hotkeys:** Top-bar **`[KR / EN]`** toggle | `Ctrl+Alt+Up/Down` Opacity | `Ctrl+Alt+T` Hover Lock | `Ctrl+Alt+H` Show/Hide | Right-click Tray Icon
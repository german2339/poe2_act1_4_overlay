# PoE2 Act 1–4 Guide & Background-Free Translucent Overlay (v8.8)
**Path of Exile 2 액트 1~4 레이아웃 · 힌트 · 보상 가이드 & 무배경 반투명 오버레이 (한/영 통합 글로벌판)**

* 🌐 **Web Guide (Korean / 한국어):** `https://german2339.github.io/poe2_act1_4_overlay/`
* 🌐 **Web Guide (English):** `https://german2339.github.io/poe2_act1_4_overlay/?lang=en`
* ⬇️ **PC Overlay Download (Latest ZIP):** [Download v8.8 Release](../../releases/latest)

---

## 📦 Repository File Structure (GitHub Standard · All-ASCII Filenames)

| File | Language | Description |
| :--- | :---: | :--- |
| `index.html` | KR / EN | Unified Act 1–4 guide with built-in `[KR / EN]` 1-click switcher (Web, Mobile & Overlay) |
| `run_overlay_kr.bat` | KR | Windows PC no-install overlay launcher (Korean UI) |
| `run_overlay_en.bat` | EN | Windows PC no-install overlay launcher (English UI) |
| `overlay_helper.ps1` | KR / EN | Win32 background-free crop, click-through & hybrid Log/Dual-OCR auto-sync engine |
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
1. [Releases](../../releases/latest)에서 `poe2_act1_4_overlay_v8_8.zip`을 받아 **압축을 모두 풉니다.**
2. **`run_overlay_kr.bat`**을 더블클릭합니다. *(영문 UI는 `run_overlay_en.bat`)*
   * 파란색 `Windows의 PC 보호` 창이 뜨면 **`[추가 정보] → [실행]`**을 클릭하세요. *(미서명 개인 스크립트 기본 안내이며, `overlay_helper.ps1`을 메모장으로 열어 전체 코드를 직접 확인할 수 있습니다.)*
3. PoE2 인게임 **설정 → 그래픽 → 디스플레이 모드**를 **`[창모드 전체화면]`**으로 설정합니다.

### 3. 주요 기능 (`v8.8`)
* **한·영 클라이언트 74개 전 구역 자동 연동:** 1순위 엔진 로그(`[SCENE] Set Source` / `[LOADING SCREEN]`, 관리자 권한 불필요) + 2순위 Windows 내장 한·영 이중 OCR 자동 폴백.
* **완료 처리 방식 A/B 스위칭:** 호버 시 투명도 바 아래에 **`[● 로그 · 현재지역]`**과 **`[완료: A 자동 / B 수동]`** 버튼이 바로 표시됩니다. *(방식 A: 다음 구역 진행 시 직전 구역 자동 완료 / 방식 B: 수동 체크 유지 + 경유 이력 보정)*
* **1클릭 언어 전환:** 상단 **`[EN / KR]`** 버튼으로 가이드·미니맵 도식·트레이 메뉴를 즉시 전환합니다.
* **단축키:** `Ctrl+Alt+↑/↓` 투명도 | `Ctrl+Alt+T` 호버 잠금 | `Ctrl+Alt+H` 숨기기/보이기 | 트레이 우클릭: 설정 및 종료

---

## 🇺🇸 English Guide ([Detailed Text: README_EN.txt](./README_EN.txt))

### 1. Recommended Preparation: Clear Existing `logs` Files
Over long play sessions, `Client.txt` (or `KakaoClient.txt`) inside the game's `logs` folder can grow to hundreds of megabytes. While the overlay scans backward up to 4 MB from the end of the file, **clearing old `.txt` files inside `logs` once is recommended** for fastest initial sync:

1. Close Path of Exile 2 and any running overlay instance.
2. Open your `logs` folder (`...\Steam\steamapps\common\Path of Exile 2\logs`, `C:\Program Files\Grinding Gear Games\Path of Exile 2\logs`, or `C:\Program Files\Epic Games\PathOfExile2\logs`).
3. **Keep the `logs` folder itself** and delete all `.txt` files inside it, then relaunch PoE2.

### 2. PC Overlay Quick Start
1. Download `poe2_act1_4_overlay_v8_8.zip` from [Releases](../../releases/latest) and **extract all files**.
2. Double-click **`run_overlay_en.bat`** *(or `run_overlay_kr.bat` for Korean UI)*.
   * If a blue **Windows protected your PC** prompt appears, click **`[More info] -> [Run anyway]`**. *(Standard notice for unsigned personal scripts; inspect `overlay_helper.ps1` in Notepad anytime.)*
3. Set PoE2 **Options -> Graphics -> Display Mode** to **`[Windowed Fullscreen]`**.

### 3. Key Features (`v8.8`)
* **Full English & Korean Client Auto-Sync (74 Zones):** Priority 1 read-only log parser (`[SCENE] Set Source` / `[LOADING SCREEN]` / `You have entered`, no admin required) + Priority 2 dual EN/KR Windows built-in OCR fallback.
* **Completion Mode A/B Switch:** Hover for 0.35s to reveal **`[● Log · Zone]`** and **`[Mode A: Auto / Mode B: Manual]`** right under the opacity slider. *(Mode A auto-completes previous zone on forward advance; Mode B keeps checkboxes manual with 1st/2nd visit history correction.)*
* **Instant Language Switch:** Click **`[KR / EN]`** on the top bar to live-switch all 74 zones, SVG minimap diagrams, and tray menus.
* **Hotkeys:** `Ctrl+Alt+Up/Down` Opacity | `Ctrl+Alt+T` Hover Lock | `Ctrl+Alt+H` Show/Hide | Right-click Tray Icon for Path & Reset

# PoE2 액트 1~4 가이드 & 무배경 오버레이 (v8.7)
**Path of Exile 2 Act 1–4 Layout · Hint · Reward Guide & Background-Free Translucent Overlay (v8.7)**

---

## 📦 저장소 파일 구성 (Repository Structure)

| 파일명 | 설명 |
| :--- | :--- |
| `index.html` | 액트 1~4 가이드 본체 (GitHub Pages 웹/모바일 단독 실행 + PC 오버레이 겸용) |
| `게임오버레이_실행.bat` | Windows PC 무설치 오버레이 원클릭 실행기 |
| `overlay_helper.ps1` | Win32 무배경 크롭 · 클릭 투과 · 로그/OCR 하이브리드 자동 구역 연동 엔진 |
| `README.md` / `README.txt` | 국·영문 통합 사용 설명서 |
| `.gitignore` | 임시 및 로컬 설정 파일 제외 규칙 |

---

## 🇰🇷 한국어 사용 안내

### 1. 권장 사전 준비: 기존 `logs` 폴더 비우기
PoE2를 오래 플레이하면 게임 폴더 내 `logs` 폴더의 `KakaoClient.txt` / `Client.txt` 파일이 수백 MB 이상으로 커질 수 있습니다. 오버레이가 파일 끝에서 역방향 스캔(최대 4MB)하여 대용량 파일에서도 작동하지만, **초기 인식 속도와 쾌적한 구동을 위해 기존 로그 파일을 한 번 비워 두시는 것을 권장**합니다.

1. PoE2 게임 클라이언트와 실행 중인 오버레이를 모두 종료합니다.
2. 게임 설치 경로의 `logs` 폴더로 이동합니다.
   * **카카오:** `C:\Daum Games\Path of Exile2\logs` *(또는 `KakaoGames\Path of Exile2\logs`)*
   * **스팀:** `...\Steam\steamapps\common\Path of Exile 2\logs`
3. `logs` **폴더 자체는 삭제하지 말고**, 폴더 내부의 기존 `.txt` 파일만 전체 삭제합니다.
4. 게임을 다시 실행하면 깨끗한 새 로그 파일이 자동 생성됩니다.

### 2. PC 싱글 모니터 오버레이 실행 방법
1. [Releases](../../releases/latest)에서 `poe2_act1_4_overlay_v8_7.zip`을 다운로드한 뒤 **압축을 모두 풀어 주세요.**
2. 폴더 안의 **`게임오버레이_실행.bat`**을 더블클릭합니다.
   * 파란색 **`Windows의 PC 보호`** 창이 뜨면 **`[추가 정보] → [실행]`**을 클릭하세요. *(미서명 개인 스크립트라 표시되는 기본 안내이며, `overlay_helper.ps1`을 메모장으로 열어 전체 코드를 직접 확인할 수 있습니다.)*
3. PoE2 인게임 **설정 → 그래픽 → 디스플레이 모드**를 **`[창모드 전체화면]`**으로 맞춥니다.

### 3. 자동 구역 연동 & 완료 처리 방식 A/B 스위칭 (`v8.7`)
* 오버레이 위에 마우스를 **0.35초** 올리면 투명도 바 바로 아래에 **`[● 로그 · 현재지역]`**과 **`[완료: A 자동 / B 수동]`** 버튼이 표시됩니다.
* **1순위 로그 자동 감지 (관리자 권한 불필요 · 읽기 전용):** PoE2 엔진 로그(`[SCENE] Set Source` / `[LOADING SCREEN]`)를 실시간으로 읽어 구역 이동 즉시 오버레이를 전환합니다. 설치 폴더가 다를 경우 **`[경로]`** 버튼(로그 미감지 시 즉시 표시, 평상시에는 `[본문조작]` 바 또는 트레이 우클릭)에서 직접 입력할 수 있습니다.
* **2순위 우측 상단 화면 OCR 자동 폴백:** 로그 파일이 없는 환경에서는 Windows 10/11 내장 OCR이 게임 우측 상단 지역명을 인식해 전환합니다.
* **1차 / 2차 구역 자동 구분:** `그렐우드`, `영원한 자의 공동묘지`, `밀림 유적` 등 재방문 지명은 **완료되지 않은 가장 낮은 순번**의 차수로 자동 전환됩니다.
* **완료 처리 방식 A / B 전환 (`[완료: A 자동 / B 수동]` 클릭):**
  * **방식 A (기본):** 진행 방향의 다음 구역으로 진입하면 직전 구역을 자동 완료 처리합니다. *(마을 귀환·역주행 제외)*
  * **방식 B (수동):** 완료 체크는 수동 유지하고 구역 화면만 자동 전환하며, 중간 구역 경유 이력을 바탕으로 1차→2차 지역을 자동 보정합니다.

### 4. 조작 및 전역 단축키
* **평상시 (본문투과):** 빈 배경 완전 투명 + 본문 항시 클릭 투과
* **마우스 오버 (0.35초):** 상·하단 메뉴 표시 *(이탈 시 0.3초 뒤 자동 숨김)*
* **`[본문투과] → [본문조작]`:** 배율(80~130%) · 높이 맞춤 · 경로 설정 · 4면 테두리 드래그 · 메모 · 도식 확대
* `Ctrl + Alt + ↑ / ↓` : 투명도 조절 (25% ~ 100%)
* `Ctrl + Alt + T` : 자동 호버 ↔ 완전 고정 투과(호버 잠금)
* `Ctrl + Alt + H` : 오버레이 숨기기 / 보이기
* **트레이 우클릭:** 모드 전환 · 연동/완료방식 A·B · 경로 설정 · 위치 초기화 · 종료

---

## 🇺🇸 English Guide

### 1. Recommended Preparation: Clear Existing `logs` Files
Over long play sessions, `KakaoClient.txt` or `Client.txt` inside the game's `logs` folder can grow to hundreds of megabytes. While the overlay scans backward up to 4 MB from the end of the file, **clearing old `.txt` files inside `logs` once is recommended** for optimal initial sync:

1. Close Path of Exile 2 and any running overlay instance.
2. Open your `logs` directory (`C:\Daum Games\Path of Exile2\logs` or `...\Path of Exile 2\logs`).
3. Keep the `logs` folder itself and delete all `.txt` files inside it.
4. Relaunch PoE2 to generate a fresh log file automatically.

### 2. PC Overlay Quick Start
1. Download `poe2_act1_4_overlay_v8_7.zip` from [Releases](../../releases/latest) and **extract all files**.
2. Double-click **`게임오버레이_실행.bat`**.
   * If a blue **Windows protected your PC** prompt appears, click **`[More info] -> [Run anyway]`**. *(Standard warning for unsigned personal scripts; inspect `overlay_helper.ps1` in Notepad anytime.)*
3. Set PoE2 **Options -> Graphics -> Display Mode** to **`[Windowed Fullscreen]`**.

### 3. Hybrid Auto-Zone Sync & Completion Mode A/B (`v8.7`)
* Hover over the overlay for **0.35s** to reveal **`[● 로그 / OCR]`** (Auto-Sync) and **`[완료: A 자동 / B 수동]`** (Completion Mode) directly below the opacity slider.
* **Priority 1 (Game Log):** Parses PoE2 engine zone transitions (`[SCENE] Set Source` / `[LOADING SCREEN]`) in read-only mode without admin privileges. Use **`[경로]`** (shown automatically when missing, or inside `[본문조작]` / tray menu) to configure a custom game/log folder.
* **Priority 2 (Screen OCR):** Falls back to built-in Windows 10/11 OCR reading the top-right zone name when no log file is present.
* **Mode A (Default) vs. Mode B (Manual):** Mode A auto-completes the previous zone when advancing forward (ignoring town returns/backtracking); Mode B keeps checkboxes manual while still auto-switching zones and resolving 1st vs. 2nd visits via intermediate zone history.

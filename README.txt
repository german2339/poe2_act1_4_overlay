================================================================================
  PoE2 액트 1~4 레이아웃 · 힌트 · 보상 가이드 & 무배경 오버레이 (v8.7)
  PoE2 Act 1–4 Layout · Hint · Reward Guide & Background-Free Overlay (v8.7)
================================================================================

[한국어 안내]

1. 패키지 및 GitHub 저장소 파일 구성
   - index.html             : 액트 1~4 가이드 본체 (GitHub Pages 웹/모바일 + PC 오버레이 겸용)
   - 게임오버레이_실행.bat  : Windows PC 무설치 오버레이 원클릭 실행 파일
   - overlay_helper.ps1     : 무배경 크롭 · 클릭 투과 · 로그/OCR 하이브리드 자동 구역 연동 엔진
   - README.md / README.txt : 국·영문 통합 사용 설명서
   - .gitignore             : 임시/설정 파일 제외 규칙

2. 권장 사전 준비: 기존 logs 폴더 비우기 (강력 권장)
   - PoE2를 오래 플레이하면 게임 폴더 내 logs 폴더의 KakaoClient.txt / Client.txt 파일이
     수백 MB 이상으로 커질 수 있습니다.
   - 오버레이가 파일 끝에서 역방향 스캔(최대 4MB)하여 대용량 파일에서도 작동하지만,
     초기 인식 속도와 쾌적한 연동을 위해 기존 로그 파일을 한 번 비워 두시는 것을 권장합니다.
   - 정리 순서:
     1) PoE2 게임 클라이언트와 실행 중인 오버레이를 모두 종료합니다.
     2) 게임 설치 경로의 logs 폴더로 이동합니다.
        • 카카오 클라이언트: C:\Daum Games\Path of Exile2\logs (또는 KakaoGames\Path of Exile2\logs)
        • 스팀 클라이언트  : ...\Steam\steamapps\common\Path of Exile 2\logs
     3) logs 폴더 자체는 지우지 말고, 폴더 내부의 기존 텍스트(.txt) 파일만 전체 삭제합니다.
     4) 게임을 다시 실행하면 깨끗한 새 로그 파일이 자동으로 생성됩니다.

3. PC 싱글 모니터 실행 방법 (무설치 오버레이)
   1) 기존 버전 오버레이 창이나 우측 하단 트레이 아이콘이 실행 중이라면 먼저 종료합니다.
   2) ZIP 파일의 압축을 원하는 폴더에 모두 풉니다. (압축 내부에서 바로 실행 불가)
   3) [게임오버레이_실행.bat] 파일을 더블클릭합니다.
      ※ 파란색 'Windows의 PC 보호' 창이 뜨면 [추가 정보] → [실행]을 클릭하세요.
         미서명 개인 스크립트라 표시되는 기본 안내이며, overlay_helper.ps1을 메모장으로 열어
         전체 코드를 직접 확인하실 수 있습니다.
   4) PoE2 인게임 설정 → 그래픽 → 디스플레이 모드를 [창모드 전체화면]으로 설정합니다.

4. 하이브리드 자동 구역 연동 & 완료 처리 방식 A/B 스위칭 (v8.7)
   - 마우스를 오버레이 위에 0.35초 올리면 상단 메뉴가 열리며, 투명도 바 바로 아래에
     [● 로그 · 현재지역] 버튼과 [완료: A 자동 / B 수동] 버튼이 표시됩니다.
   - 1순위: PoE2 엔진 로그 자동 감지 (관리자 권한 불필요 · 읽기 전용)
     • [SCENE] Set Source / [LOADING SCREEN] 로그를 실시간 감지해 구역 이동 즉시 전환합니다.
     • 설치 폴더가 다른 경우: 자동 감지 실패 시 [경로] 버튼이 바로 표시되며, 언제든
       [본문투과] → [본문조작] → [경로] 버튼 또는 트레이 우클릭 메뉴에서 직접 입력할 수 있습니다.
   - 2순위: 우측 상단 화면 OCR 자동 폴백
     • 로그 파일이 연결되지 않은 환경에서는 Windows 10/11 기본 내장 OCR이
       게임 우측 상단 지역명을 인식해 구역을 자동 전환합니다.
   - 1차 / 2차 재방문 구역 자동 구분
     • 그렐우드, 영원한 자의 공동묘지, 밀림 유적 등 다회 방문 구역은 완료 체크가 안 된
       가장 낮은 순번의 차수로 자동 전환됩니다.
   - 지역 완료 처리 방식 A / B 스위칭 ([완료: A 자동 / B 수동] 버튼 클릭 또는 트레이 우클릭)
     • 방식 A (기본): 진행 방향의 다음 구역으로 진입하면 직전 구역을 자동 완료 처리합니다.
       (마을 귀환이나 이전 구역 역주행 시에는 자동 완료하지 않음)
     • 방식 B (수동): 완료 체크는 직접 누를 때만 반영하고 구역 화면만 자동 전환하며,
       중간 구역 경유 이력을 바탕으로 1차→2차 지역을 자동 보정합니다.

5. 기본 조작 및 전역 단축키
   - 평상시 (본문투과 · 커서 이탈):
     제목줄·버튼·빈 배경이 모두 제거되고 카드와 미니맵만 반투명 + 항시 클릭 투과 상태
   - 마우스 오버 (0.35초): 상·하단 메뉴 표시 (커서를 치우면 0.3초 뒤 자동 숨김)
   - [본문투과] → [본문조작]: 배율(80~130%) · 높이 맞춤 · 경로 설정 · 4면 테두리 드래그 · 메모 · 도식 확대
   - Ctrl + Alt + ↑ / ↓ : 투명도 +10% / -10% 조절 (25% ~ 100%)
   - Ctrl + Alt + T     : 자동 호버 ↔ 완전 고정 투과(호버 잠금) 전환
   - Ctrl + Alt + H     : 오버레이 숨기기 / 보이기
   - 트레이 아이콘 우클릭: 모드 전환 · 자동연동/완료방식 A·B · 경로 설정 · 위치 초기화 · 종료

6. 콘솔 · 듀얼 모니터 · 모바일/태블릿 단독 사용
   - [index.html] 파일만 브라우저(Chrome/Edge/Safari)로 열면 100% 오프라인 작동합니다.
   - 창 너비를 540px 이하로 줄이거나 모바일에서 열면 자동으로 1구역 축소 보기로 전환됩니다.
   - 우측 상단 [HTML 저장]을 누르면 현재 완료 체크와 메모가 담긴 단일 HTML 파일을 백업할 수 있습니다.


================================================================================
[English Guide]

1. Package & GitHub Repository Structure
   - index.html             : Main Act 1–4 guide (works standalone on Web/Mobile & as PC Overlay)
   - 게임오버레이_실행.bat  : One-click Windows no-install overlay launcher
   - overlay_helper.ps1     : Background-free crop, click-through & hybrid Log/OCR auto-sync engine
   - README.md / README.txt : Bilingual (Korean / English) documentation
   - .gitignore             : Excludes temporary/local settings files

2. Recommended Preparation: Clear Existing Log Files
   - Over long play sessions, KakaoClient.txt or Client.txt inside the game's logs folder can
     grow to hundreds of megabytes.
   - While the overlay scans backward up to 4 MB from the end of the file, clearing old log
     files once is recommended for fastest initial detection and smooth operation:
     1) Completely close Path of Exile 2 and any running overlay instance.
     2) Open your game's logs folder:
        • Kakao Client : C:\Daum Games\Path of Exile2\logs (or KakaoGames\Path of Exile2\logs)
        • Steam Client : ...\Steam\steamapps\common\Path of Exile 2\logs
     3) Keep the logs folder itself, and delete all existing .txt files inside it.
     4) Relaunch PoE2; a clean log file will be created automatically.

3. PC Single-Monitor Quick Start (No-Install Overlay)
   1) Close any previous overlay window or bottom-right taskbar tray icon first.
   2) Extract all files from the ZIP archive into a folder.
   3) Double-click [게임오버레이_실행.bat].
      * If a blue "Windows protected your PC" prompt appears, click [More info] -> [Run anyway].
        This is a standard Windows notice for unsigned personal scripts; you can inspect the full
        source code of overlay_helper.ps1 in Notepad at any time.
   4) In PoE2, go to Options -> Graphics -> Display Mode and select [Windowed Fullscreen].

4. Hybrid Auto-Zone Sync & Completion Mode A/B Switch (v8.7)
   - Hover over the overlay for 0.35s to reveal the top controls. Directly below the opacity slider,
     you will see [● 로그 / OCR] (Auto-Sync) and [완료: A 자동 / B 수동] (Completion Mode).
   - Priority 1 — Game Log Detection (No Admin Rights Required · Read-Only):
     • Parses PoE2 engine zone transitions ([SCENE] Set Source / [LOADING SCREEN]) in real time
       and switches the active guide zone immediately.
     • Custom Install Folder: If auto-detection misses your folder, a quick [경로] button appears
       directly on the bar, or use [본문투과] -> [본문조작] -> [경로] (or right-click tray icon).
   - Priority 2 — Top-Right Screen OCR Fallback:
     • When no log file is attached, built-in Windows 10/11 OCR reads the top-right zone name
       on screen and updates the overlay automatically.
   - Multi-Visit Zone Resolution (1st / 2nd Visit):
     • Zones visited multiple times (Grelwood, Cemetery of the Eternals, Jungle Ruins) resolve
       automatically to the lowest-numbered uncompleted step.
   - Completion Mode A / B Switch (Click [완료: A 자동 / B 수동] or Right-Click Tray Icon):
     • Mode A (Default): Automatically checks off the previous zone when advancing forward to
       the next zone (ignores town returns and backtracking).
     • Mode B (Manual): Keeps completion checkboxes manual while still auto-switching zones and
       using intermediate zone visit history to resolve 1st vs. 2nd visits.

5. Controls & Global Hotkeys
   - Default State (Click-Through · Cursor Away):
     Title bar, buttons, and empty background are hidden; only cards & minimap remain translucent
     and click-through.
   - Mouse Hover (0.35s): Reveals top/bottom controls (auto-hides 0.3s after cursor leaves).
   - [본문투과] -> [본문조작] (Edit Mode):
     Scale (80–130%), Fit Height, Log Path, 4-edge resize drag, Notes, and Map Zoom.
   - Ctrl + Alt + Up / Down : Adjust opacity +10% / -10% (25% – 100%)
   - Ctrl + Alt + T         : Toggle Auto-Hover <-> Full Locked Click-Through (Hover Lock)
   - Ctrl + Alt + H         : Hide / Show overlay
   - Right-click Tray Icon  : Mode switch, Sync/Completion Mode A/B, Log path, Reset position, Exit

6. Console · Dual Monitor · Mobile / Tablet Standalone Usage
   - Open [index.html] directly in any browser (Chrome, Edge, Safari) for 100% offline use.
   - Narrowing the window below 540px (or opening on mobile) activates 1-zone focus view.
   - Click [HTML 저장] (Save HTML) at the top right to export a standalone backup with your
     progress and notes embedded.

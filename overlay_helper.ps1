# PoE2 액트 1~4 무배경 반투명 자동 호버 오버레이 런처 (v8.9 · 무설치)
# - 첫 실행 즉시 주 모니터 우측에 자동 표시 (최소화·화면 밖 방지)
# - --disable-gpu + DWM 프레임 비활성화 + SetWindowRgn + 크로마키(#010203) 결합으로
#   제목줄/버튼 숨김 시 남던 어두운 배경판과 빈 하단 여백을 완전히 제거
# - 알트탭 자동 숨김: PoE2 실행 중 다른 창으로 전환 시 자동 숨김 / 게임 복귀 시 무포커스 즉시 복원
# - 동기화 팝업 차단: 매 실행 Preferences 동기화 차단 패치 + 억제 플래그 + 동일 프로세스 팝업 감시 (localStorage 유지)
# - B방식 자동 호버: 본문에 0.35초 머무르면 제목·버튼 표시 / 벗어나면 0.3초 뒤 숨김
# - 보조 단축키:
#     Ctrl + Alt + ↑ / ↓ : 투명도 +10% / -10%
#     Ctrl + Alt + T     : 자동 호버 ↔ 완전 고정 투과(호버 잠금)
#     Ctrl + Alt + H     : 오버레이 숨기기 / 보이기

param(
    [ValidateSet('kr', 'ko', 'en')]
    [string]$Lang = 'kr'
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:uiLang = if ($Lang -eq 'en') { 'en' } else { 'kr' }
$script:lastTitleLG = ''

$script:UI_STRINGS = @{
    kr = @{
        appTitle        = 'PoE2 액트 1~4 오버레이 (v8.9)'
        alreadyRunning  = "PoE2 오버레이가 이미 실행 중입니다.`r`n작업 표시줄 우측 하단 트레이 아이콘을 확인해 주세요."
        missingHtml     = "같은 폴더에 index.html (또는 가이드 HTML) 파일이 없습니다.`r`nZIP 파일의 압축을 모두 푼 뒤 실행해 주세요."
        missingBrowser  = 'Microsoft Edge 또는 Chrome 브라우저를 찾을 수 없습니다.'
        winNotFound     = "오버레이 창을 찾지 못했습니다.`r`nEdge 또는 Chrome 창이 차단되지 않았는지 확인 후 다시 실행해 주세요."
        runtimeErr      = '오버레이 실행 중 오류가 발생했습니다.'
        lineLabel       = '줄 번호'
        modeLocked      = '완전 투과'
        modeAuto        = '자동 호버'
        syncOff         = '연동OFF'
        syncLog         = '로그'
        trayPrefix      = 'PoE2 오버레이'
        miHeader        = 'PoE2 액트 1~4 무배경 오버레이 (v8.9)'
        miAuto          = '자동 호버 모드 (기본)'
        miLocked        = '완전 고정 투과 — 호버 잠금 (Ctrl+Alt+T)'
        miAltTab        = '게임 알트탭 시 자동 숨김 (기본)'
        miAutoSync      = '자동 구역 연동 (로그 1순위 · OCR 2순위)'
        miModeA         = '완료 방식 A — 다음 구역 자동 완료 (기본)'
        miModeB         = '완료 방식 B — 수동 체크 + 경유 보정'
        miLogPath       = '게임 로그 경로 설정 (KakaoClient / Client.txt)...'
        miResetPos      = '오버레이 위치 · 크기 기본값 초기화'
        miHide          = '오버레이 보이기 / 숨기기 (Ctrl+Alt+H)'
        miExit          = '오버레이 컨트롤러 종료'
        tipAutoTitle    = '자동 호버 모드 (기본)'
        tipAutoBody     = '0.35초 머무르면 제목·버튼 표시 / 본문은 항시 클릭 투과'
        tipLockTitle    = '완전 고정 투과 모드'
        tipLockBody     = '호버해도 버튼이 열리지 않습니다. 해제: Ctrl+Alt+T'
        tipRunTitle     = 'PoE2 무배경 오버레이 실행됨 (v8.9)'
        tipRunLog       = '자동 연동 활성: {0} (완료 방식 {1})'
        tipRunOcr       = '로그 미감지 — 2순위 OCR 대기 (트레이 또는 [경로]에서 직접 설정)'
        dlgTitle        = 'PoE2 게임 로그 경로 설정 (KakaoClient / Client.txt)'
        dlgDescInit     = "기본 경로에서 PoE2 로그(KakaoClient.txt / Client.txt)를 찾지 못했습니다.`r`n설치 폴더나 logs 파일 경로를 직접 입력하거나, 건너뛰면 2순위 화면 OCR로 자동 연동됩니다."
        dlgDescEdit     = "PoE2 설치 폴더, logs 폴더, 또는 KakaoClient.txt / Client.txt 경로를 직접 입력하거나`r`n아래 버튼으로 선택해 주세요. (폴더만 입력해도 로그 파일을 자동 탐색합니다)"
        dlgExample      = '예) C:\Daum Games\Path of Exile2\logs\KakaoClient.txt  |  ...\Path of Exile 2\logs\Client.txt'
        dlgDefaultPath  = 'C:\Daum Games\Path of Exile2\logs\KakaoClient.txt'
        dlgStatusOk     = '현재 연결됨: '
        dlgStatusMiss   = '현재 상태: 로그 미연결 (2순위 화면 OCR 대기 중)'
        dlgBtnFile      = '파일 찾기...'
        dlgBtnFolder    = '폴더 찾기...'
        dlgBtnAuto      = '자동 탐색'
        dlgBtnSave      = '저장 및 적용'
        dlgBtnSkip      = '건너뛰기 (OCR)'
        dlgBtnClose     = '닫기'
        ofdTitle        = 'KakaoClient.txt 또는 Client.txt 선택'
        fbdDesc         = 'Path of Exile 2 설치 폴더 또는 logs 폴더를 선택해 주세요.'
        dlgFoundFolder  = '로그 파일 확인됨: '
        dlgMissFolder   = '선택한 폴더에서 KakaoClient.txt 또는 Client.txt를 찾지 못했습니다.'
        dlgAutoOk       = '자동 탐색 성공: '
        dlgAutoMiss     = '기본 경로에서 찾지 못했습니다. 위 칸에 직접 입력하거나 찾아보기를 이용해 주세요.'
        dlgInvalid      = '유효한 KakaoClient.txt 또는 Client.txt 파일을 찾을 수 없습니다.'
    }
    en = @{
        appTitle        = 'PoE2 Act 1-4 Overlay (v8.9)'
        alreadyRunning  = "PoE2 Overlay is already running.`r`nCheck the system tray icon in the bottom-right taskbar."
        missingHtml     = "index.html (or guide HTML) was not found in this folder.`r`nPlease extract all files from the ZIP archive before running."
        missingBrowser  = 'Microsoft Edge or Google Chrome could not be found.'
        winNotFound     = "Could not locate the overlay window.`r`nCheck that Edge/Chrome is not blocked and try again."
        runtimeErr      = 'An error occurred while running the overlay.'
        lineLabel       = 'Line'
        modeLocked      = 'Locked'
        modeAuto        = 'Hover'
        syncOff         = 'OFF'
        syncLog         = 'Log'
        trayPrefix      = 'PoE2 Overlay'
        miHeader        = 'PoE2 Act 1-4 Translucent Overlay (v8.9)'
        miAuto          = 'Auto-Hover Mode (Default)'
        miLocked        = 'Full Click-Through — Hover Lock (Ctrl+Alt+T)'
        miAltTab        = 'Auto-Hide on Game Alt-Tab (Default)'
        miAutoSync      = 'Auto-Zone Sync (P1 Log · P2 Screen OCR)'
        miModeA         = 'Mode A — Auto-Complete Previous Zone (Default)'
        miModeB         = 'Mode B — Manual Checkboxes + Visit History'
        miLogPath       = 'Set Game Log Path (Client.txt / KakaoClient.txt)...'
        miResetPos      = 'Reset Overlay Position & Size'
        miHide          = 'Show / Hide Overlay (Ctrl+Alt+H)'
        miExit          = 'Exit Overlay Controller'
        tipAutoTitle    = 'Auto-Hover Mode (Default)'
        tipAutoBody     = 'Hover 0.35s to show controls / Body remains click-through'
        tipLockTitle    = 'Hover Lock Mode'
        tipLockBody     = 'Hovering will not reveal controls. Press Ctrl+Alt+T to unlock.'
        tipRunTitle     = 'PoE2 Translucent Overlay Running (v8.9)'
        tipRunLog       = 'Auto-Sync Active: {0} (Completion Mode {1})'
        tipRunOcr       = 'Log not found — P2 Screen OCR Standby (set folder via [Path] or tray)'
        dlgTitle        = 'PoE2 Game Log Path Settings (Client.txt / KakaoClient.txt)'
        dlgDescInit     = "Could not auto-detect PoE2 Client.txt / KakaoClient.txt in default folders.`r`nEnter your game or logs folder below, or Skip to use Priority 2 Screen OCR."
        dlgDescEdit     = "Enter your Path of Exile 2 install folder, logs folder, or Client.txt file path`r`n(selecting the game root folder will auto-locate Client.txt)."
        dlgExample      = 'e.g. C:\Program Files (x86)\Steam\steamapps\common\Path of Exile 2\logs\Client.txt'
        dlgDefaultPath  = 'C:\Program Files (x86)\Steam\steamapps\common\Path of Exile 2\logs\Client.txt'
        dlgStatusOk     = 'Connected: '
        dlgStatusMiss   = 'Status: No log file attached (Priority 2 Screen OCR standby)'
        dlgBtnFile      = 'Browse File...'
        dlgBtnFolder    = 'Browse Folder...'
        dlgBtnAuto      = 'Auto-Detect'
        dlgBtnSave      = 'Save & Apply'
        dlgBtnSkip      = 'Skip (Use OCR)'
        dlgBtnClose     = 'Close'
        ofdTitle        = 'Select Client.txt or KakaoClient.txt'
        fbdDesc         = 'Select your Path of Exile 2 install folder or logs folder.'
        dlgFoundFolder  = 'Log file found: '
        dlgMissFolder   = 'Could not find Client.txt or KakaoClient.txt in the selected folder.'
        dlgAutoOk       = 'Auto-detected: '
        dlgAutoMiss     = 'Not found in default folders. Enter the path above or browse manually.'
        dlgInvalid      = 'Could not find a valid Client.txt or KakaoClient.txt file at that path.'
    }
}

function S([string]$key) {
    $tbl = $script:UI_STRINGS[$script:uiLang]
    if ($tbl -and $tbl.ContainsKey($key)) { return $tbl[$key] }
    return $script:UI_STRINGS['kr'][$key]
}

try {

# 중복 실행 방지
$mutexCreated = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\PoE2Act14OverlayCtrl', [ref]$mutexCreated)
if (-not $mutexCreated) {
    [System.Windows.Forms.MessageBox]::Show(
        (S 'alreadyRunning'),
        (S 'appTitle'),
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    ) | Out-Null
    exit 0
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$htmlPath = ''
foreach ($candName in @('index.html', 'poe2_act1_4_guide_v8_9.html', 'poe2_act1_4_guide_v8_8.html', 'poe2_act1_4_guide.html')) {
    $candPath = Join-Path $scriptDir $candName
    if (Test-Path -LiteralPath $candPath -PathType Leaf) {
        $htmlPath = $candPath
        break
    }
}
if (-not $htmlPath) {
    $fallbackHtml = Get-ChildItem -LiteralPath $scriptDir -Filter 'poe2_act1_4_guide*.html' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($fallbackHtml) { $htmlPath = $fallbackHtml.FullName }
}
if (-not $htmlPath) {
    [System.Windows.Forms.MessageBox]::Show(
        (S 'missingHtml'),
        (S 'appTitle'),
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    ) | Out-Null
    $mutex.ReleaseMutex()
    $mutex.Dispose()
    exit 1
}

# Win32 API & Hotkey NativeWindow (Strict C# 5.0 syntax for Windows PowerShell 5.1)
$csharpCode = @"
using System;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Windows.Forms;

[StructLayout(LayoutKind.Sequential)]
public struct Win32Rect {
    public int Left;
    public int Top;
    public int Right;
    public int Bottom;
}

[StructLayout(LayoutKind.Sequential)]
public struct Win32Point {
    public int X;
    public int Y;
}

public static class Poe2OverlayWin32 {
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool SetProcessDpiAwarenessContext(IntPtr dpiContext);

    [DllImport("user32.dll")]
    public static extern bool SetProcessDPIAware();

    [DllImport("user32.dll")]
    public static extern uint GetDpiForWindow(IntPtr hwnd);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowTextLength(IntPtr hWnd);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetClassName(IntPtr hWnd, StringBuilder lpClassName, int nMaxCount);

    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);

    [DllImport("user32.dll")]
    public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool IsWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool IsZoomed(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out Win32Rect lpRect);

    [DllImport("user32.dll")]
    public static extern bool GetClientRect(IntPtr hWnd, out Win32Rect lpRect);

    [DllImport("user32.dll")]
    public static extern bool ClientToScreen(IntPtr hWnd, ref Win32Point lpPoint);

    [DllImport("dwmapi.dll")]
    public static extern int DwmGetWindowAttribute(IntPtr hwnd, int dwAttribute, out Win32Rect pvAttribute, int cbAttribute);

    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int dwAttribute, ref int pvAttribute, int cbAttribute);

    [DllImport("user32.dll")]
    public static extern bool GetCursorPos(out Win32Point lpPoint);

    [DllImport("user32.dll")]
    public static extern short GetAsyncKeyState(int vKey);

    [DllImport("user32.dll")]
    public static extern int GetWindowLong(IntPtr hWnd, int nIndex);

    [DllImport("user32.dll")]
    public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);

    [DllImport("user32.dll")]
    public static extern bool SetLayeredWindowAttributes(IntPtr hwnd, uint crKey, byte bAlpha, uint dwFlags);

    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("gdi32.dll")]
    public static extern IntPtr CreateRectRgn(int nLeftRect, int nTopRect, int nRightRect, int nBottomRect);

    [DllImport("gdi32.dll")]
    public static extern bool DeleteObject(IntPtr hObject);

    [DllImport("user32.dll")]
    public static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);

    [DllImport("user32.dll")]
    public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

    [DllImport("user32.dll")]
    public static extern bool UnregisterHotKey(IntPtr hWnd, int id);

    public const uint WM_CLOSE = 0x0010;

    public const int DWMWA_NCRENDERING_POLICY = 2;
    public const int DWMWA_EXTENDED_FRAME_BOUNDS = 9;
    public const int DWMWA_WINDOW_CORNER_PREFERENCE = 33;
    public const int DWMWA_BORDER_COLOR = 34;

    public const int DWMNCRP_USEWINDOWSTYLE = 0;
    public const int DWMNCRP_DISABLED = 1;
    public const int DWMWCP_DEFAULT = 0;
    public const int DWMWCP_DONOTROUND = 1;
    public const int DWMWA_COLOR_NONE = unchecked((int)0xFFFFFFFE);
    public const int DWMWA_COLOR_DEFAULT = unchecked((int)0xFFFFFFFF);

    public const int GWL_EXSTYLE = -20;
    public const int WS_EX_TRANSPARENT = 0x00000020;
    public const int WS_EX_LAYERED = 0x00080000;

    public const uint LWA_COLORKEY = 0x00000001;
    public const uint LWA_ALPHA = 0x00000002;
    // Chroma key RGB(1, 2, 3) = CSS #010203 -> Win32 COLORREF 0x00BBGGRR
    public const uint CHROMA_KEY_REF = (uint)(1 | (2 << 8) | (3 << 16));

    public static readonly IntPtr HWND_TOPMOST = new IntPtr(-1);
    public static readonly IntPtr HWND_NOTOPMOST = new IntPtr(-2);
    public const uint SWP_NOSIZE = 0x0001;
    public const uint SWP_NOMOVE = 0x0002;
    public const uint SWP_NOACTIVATE = 0x0010;
    public const uint SWP_FRAMECHANGED = 0x0020;
    public const uint SWP_SHOWWINDOW = 0x0040;

    public const int SW_HIDE = 0;
    public const int SW_SHOW = 5;
    public const int SW_SHOWNA = 8;
    public const int SW_RESTORE = 9;

    public const int VK_LBUTTON = 0x01;
    public const int VK_RBUTTON = 0x02;

    // 35ms 루프에서 반복적인 프로세스 조회 부하를 방지하기 위한 캐시
    private static IntPtr _cachedFgHwnd = IntPtr.Zero;
    private static uint _cachedFgPid = 0;
    private static bool _cachedFgIsPoe2 = false;

    public static double GetWindowDpiScale(IntPtr hWnd, double fallbackScale) {
        try {
            if (hWnd != IntPtr.Zero) {
                uint d = GetDpiForWindow(hWnd);
                if (d >= 72 && d <= 480) return d / 96.0;
            }
        } catch {}
        return fallbackScale > 0 ? fallbackScale : 1.0;
    }

    public static void EnablePerMonitorDpi() {
        try {
            if (!SetProcessDpiAwarenessContext(new IntPtr(-4))) {
                SetProcessDPIAware();
            }
        } catch {
            try { SetProcessDPIAware(); } catch {}
        }
    }

    public static bool IsMouseButtonDown() {
        return ((GetAsyncKeyState(VK_LBUTTON) & 0x8000) != 0) || ((GetAsyncKeyState(VK_RBUTTON) & 0x8000) != 0);
    }

    public static bool IsLeftButtonDown() {
        return (GetAsyncKeyState(VK_LBUTTON) & 0x8000) != 0;
    }

    public static string ReadTitle(IntPtr hWnd) {
        int len = GetWindowTextLength(hWnd);
        if (len <= 0) return "";
        StringBuilder sb = new StringBuilder(len + 1);
        GetWindowText(hWnd, sb, sb.Capacity);
        return sb.ToString();
    }

    public static string ReadClassName(IntPtr hWnd) {
        StringBuilder sb = new StringBuilder(128);
        int len = GetClassName(hWnd, sb, sb.Capacity);
        if (len <= 0) return "";
        return sb.ToString();
    }

    public static uint GetProcessId(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return 0;
        uint pid = 0;
        GetWindowThreadProcessId(hWnd, out pid);
        return pid;
    }

    public static bool IsSameProcess(IntPtr hWndA, IntPtr hWndB) {
        uint pidA = GetProcessId(hWndA);
        uint pidB = GetProcessId(hWndB);
        return pidA != 0 && pidA == pidB;
    }

    private static bool IsPoE2Process(uint pid) {
        if (pid == 0) return false;
        Process proc = null;
        try {
            proc = Process.GetProcessById((int)pid);
            if (proc != null && !string.IsNullOrEmpty(proc.ProcessName)) {
                return proc.ProcessName.StartsWith("PathOfExile", StringComparison.OrdinalIgnoreCase);
            }
        } catch {
        } finally {
            if (proc != null) {
                try { proc.Dispose(); } catch {}
            }
        }
        return false;
    }

    // 창 클래스(POEWindowClass) 또는 프로세스명(PathOfExile*) 검증으로 탐색기 폴더 오탐 방지
    public static bool IsPoE2Window(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return false;
        uint pid = GetProcessId(hWnd);
        if (hWnd == _cachedFgHwnd && pid != 0 && pid == _cachedFgPid) {
            return _cachedFgIsPoe2;
        }
        bool matched = false;
        string cls = ReadClassName(hWnd);
        if (string.Equals(cls, "POEWindowClass", StringComparison.OrdinalIgnoreCase)) {
            matched = true;
        } else {
            string t = ReadTitle(hWnd);
            if (string.Equals(t, "Path of Exile 2", StringComparison.OrdinalIgnoreCase) && IsPoE2Process(pid)) {
                matched = true;
            }
        }
        _cachedFgHwnd = hWnd;
        _cachedFgPid = pid;
        _cachedFgIsPoe2 = matched;
        return matched;
    }

    // 동일 격리 브라우저 프로세스(overlayPid)에서 뜬 동기화·로그인·환영 팝업 창만 안전하게 닫음
    private static readonly string[] SyncPopupKeywords = new string[] {
        "동기화", "sync", "로그인", "sign in", "프로필", "profile",
        "계정", "account", "환영", "welcome",
        "시작하기", "get started", "가져오기", "import", "microsoft edge",
        "게스트", "guest", "새 탭", "new tab"
    };

    public static void DismissBrowserSyncPopups(IntPtr overlayHwnd) {
        if (overlayHwnd == IntPtr.Zero || !IsWindow(overlayHwnd)) return;
        uint overlayPid = GetProcessId(overlayHwnd);
        if (overlayPid == 0) return;

        EnumWindows(delegate(IntPtr hWnd, IntPtr lParam) {
            if (hWnd == overlayHwnd || !IsWindowVisible(hWnd)) return true;
            if (GetProcessId(hWnd) != overlayPid) return true;

            string cls = ReadClassName(hWnd);
            if (!cls.StartsWith("Chrome_WidgetWin", StringComparison.OrdinalIgnoreCase)) return true;

            string t = ReadTitle(hWnd);
            if (string.IsNullOrEmpty(t)) return true;
            if (t.IndexOf("PoE2", StringComparison.OrdinalIgnoreCase) >= 0) return true;
            if (t.IndexOf("[OP:", StringComparison.OrdinalIgnoreCase) >= 0) return true;

            for (int i = 0; i < SyncPopupKeywords.Length; i++) {
                if (t.IndexOf(SyncPopupKeywords[i], StringComparison.OrdinalIgnoreCase) >= 0) {
                    PostMessage(hWnd, WM_CLOSE, IntPtr.Zero, IntPtr.Zero);
                    break;
                }
            }
            return true;
        }, IntPtr.Zero);
    }

    // 숨겨지거나 최소화된 브라우저 오버레이 창도 놓치지 않고 탐색
    public static IntPtr FindOverlayWindow(string marker) {
        IntPtr foundVisible = IntPtr.Zero;
        IntPtr foundAny = IntPtr.Zero;
        EnumWindows(delegate(IntPtr hWnd, IntPtr lParam) {
            string t = ReadTitle(hWnd);
            if (string.IsNullOrEmpty(t) || t.IndexOf(marker, StringComparison.OrdinalIgnoreCase) < 0) {
                return true;
            }
            string cls = ReadClassName(hWnd);
            bool isChromium = cls.StartsWith("Chrome_WidgetWin", StringComparison.OrdinalIgnoreCase);
            bool hasTag = t.IndexOf("[OP:", StringComparison.OrdinalIgnoreCase) >= 0;
            if (!isChromium || !hasTag) {
                return true;
            }
            if (IsWindowVisible(hWnd)) {
                foundVisible = hWnd;
                return false;
            }
            if (foundAny == IntPtr.Zero) {
                foundAny = hWnd;
            }
            return true;
        }, IntPtr.Zero);
        return foundVisible != IntPtr.Zero ? foundVisible : foundAny;
    }

    // 첫 실행 시 최소화/숨김/화면밖 상태를 강제 복원해 주 모니터 우측에 즉시 표시
    public static void ForceShowAndPosition(IntPtr hWnd, int x, int y, int w, int h) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return;
        if (IsIconic(hWnd) || IsZoomed(hWnd)) {
            ShowWindow(hWnd, SW_RESTORE);
        }
        ShowWindow(hWnd, SW_SHOW);
        SetWindowPos(hWnd, HWND_TOPMOST, x, y, w, h, SWP_SHOWWINDOW | SWP_FRAMECHANGED);
    }

    public static Win32Rect GetVisibleBounds(IntPtr hWnd, Win32Rect fallbackWinRect) {
        Win32Rect ext;
        int hr = DwmGetWindowAttribute(hWnd, DWMWA_EXTENDED_FRAME_BOUNDS, out ext, Marshal.SizeOf(typeof(Win32Rect)));
        if (hr == 0 && (ext.Right - ext.Left) > 50 && (ext.Bottom - ext.Top) > 30) {
            return ext;
        }
        return fallbackWinRect;
    }

    public static Win32Rect GetClientScreenRect(IntPtr hWnd, Win32Rect fallbackRect) {
        Win32Rect cr;
        if (!GetClientRect(hWnd, out cr)) return fallbackRect;
        Win32Point tl = new Win32Point();
        tl.X = cr.Left;
        tl.Y = cr.Top;
        Win32Point br = new Win32Point();
        br.X = cr.Right;
        br.Y = cr.Bottom;
        if (!ClientToScreen(hWnd, ref tl) || !ClientToScreen(hWnd, ref br)) return fallbackRect;
        if ((br.X - tl.X) < 50 || (br.Y - tl.Y) < 30) return fallbackRect;
        Win32Rect res = new Win32Rect();
        res.Left = tl.X;
        res.Top = tl.Y;
        res.Right = br.X;
        res.Bottom = br.Y;
        return res;
    }

    public static void SetDwmFrameDisabled(IntPtr hWnd, bool disableFrame) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return;
        try {
            int policy = disableFrame ? DWMNCRP_DISABLED : DWMNCRP_USEWINDOWSTYLE;
            DwmSetWindowAttribute(hWnd, DWMWA_NCRENDERING_POLICY, ref policy, sizeof(int));

            int corner = disableFrame ? DWMWCP_DONOTROUND : DWMWCP_DEFAULT;
            DwmSetWindowAttribute(hWnd, DWMWA_WINDOW_CORNER_PREFERENCE, ref corner, sizeof(int));

            int border = disableFrame ? DWMWA_COLOR_NONE : DWMWA_COLOR_DEFAULT;
            DwmSetWindowAttribute(hWnd, DWMWA_BORDER_COLOR, ref border, sizeof(int));
        } catch {}
    }

    public static void ApplyWindowStyle(IntPtr hWnd, int opacityPercent, bool clickThrough, bool topmost, bool useColorKey) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return;
        if (opacityPercent < 25) opacityPercent = 25;
        if (opacityPercent > 100) opacityPercent = 100;

        int ex = GetWindowLong(hWnd, GWL_EXSTYLE);
        int nextEx = ex | WS_EX_LAYERED;
        if (clickThrough) {
            nextEx = nextEx | WS_EX_TRANSPARENT;
        } else {
            nextEx = nextEx & (~WS_EX_TRANSPARENT);
        }
        if (nextEx != ex) {
            SetWindowLong(hWnd, GWL_EXSTYLE, nextEx);
        }

        byte alpha = (byte)Math.Round((opacityPercent / 100.0) * 255.0);
        uint flags = useColorKey ? (LWA_COLORKEY | LWA_ALPHA) : LWA_ALPHA;
        uint key = useColorKey ? CHROMA_KEY_REF : 0;
        SetLayeredWindowAttributes(hWnd, key, alpha, flags);

        IntPtr zOrder = topmost ? HWND_TOPMOST : HWND_NOTOPMOST;
        SetWindowPos(hWnd, zOrder, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    }

    public static void ApplyClipRect(IntPtr hWnd, int left, int top, int right, int bottom) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return;
        if (right <= left + 20 || bottom <= top + 20) {
            SetWindowRgn(hWnd, IntPtr.Zero, true);
            return;
        }
        IntPtr rgn = CreateRectRgn(left, top, right, bottom);
        if (rgn != IntPtr.Zero) {
            int res = SetWindowRgn(hWnd, rgn, true);
            if (res == 0) {
                DeleteObject(rgn);
            }
        }
    }

    public static void ClearClip(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero || !IsWindow(hWnd)) return;
        SetWindowRgn(hWnd, IntPtr.Zero, true);
    }

    // PoE2 게임 창 탐색 (최소화 상태 포함 여부 선택 가능 · 프로세스 검증)
    public static IntPtr FindGameWindow(bool includeMinimized) {
        IntPtr found = IntPtr.Zero;
        EnumWindows(delegate(IntPtr hWnd, IntPtr lParam) {
            if (!IsWindowVisible(hWnd)) return true;
            if (!includeMinimized && IsIconic(hWnd)) return true;
            string cls = ReadClassName(hWnd);
            if (string.Equals(cls, "POEWindowClass", StringComparison.OrdinalIgnoreCase)) {
                found = hWnd;
                return false;
            }
            string t = ReadTitle(hWnd);
            if (string.Equals(t, "Path of Exile 2", StringComparison.OrdinalIgnoreCase)) {
                uint pid = GetProcessId(hWnd);
                if (IsPoE2Process(pid)) {
                    found = hWnd;
                    return false;
                }
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    public static byte[] CaptureTopRightOcrPng(IntPtr gameHwnd, IntPtr overlayHwnd) {
        if (gameHwnd == IntPtr.Zero || !IsWindow(gameHwnd) || !IsWindowVisible(gameHwnd) || IsIconic(gameHwnd)) {
            return null;
        }
        Win32Rect gr;
        if (!GetWindowRect(gameHwnd, out gr)) return null;
        int gw = gr.Right - gr.Left;
        int gh = gr.Bottom - gr.Top;
        if (gw < 640 || gh < 360) return null;

        int cropW = Math.Min((int)(gw * 0.28), (int)(gh * 0.44));
        if (cropW < 180) cropW = 180;
        if (cropW > gw) cropW = gw;
        int cropH = Math.Max(42, (int)(gh * 0.085));
        if (cropH > 130) cropH = 130;
        int cropX = gr.Right - cropW;
        int cropY = gr.Top + (int)(gh * 0.012);

        // Skip if our own visible overlay window covers the top-right zone text area
        if (overlayHwnd != IntPtr.Zero && IsWindow(overlayHwnd) && IsWindowVisible(overlayHwnd) && !IsIconic(overlayHwnd)) {
            Win32Rect orct;
            if (GetWindowRect(overlayHwnd, out orct)) {
                Win32Rect oext = GetVisibleBounds(overlayHwnd, orct);
                bool overlap = (oext.Left < gr.Right) && (oext.Right > cropX) && (oext.Top < (cropY + cropH)) && (oext.Bottom > cropY);
                if (overlap) return null;
            }
        }

        Bitmap rawBmp = null;
        Bitmap scaledBmp = null;
        MemoryStream ms = null;
        try {
            rawBmp = new Bitmap(cropW, cropH, PixelFormat.Format32bppArgb);
            using (Graphics g = Graphics.FromImage(rawBmp)) {
                g.CopyFromScreen(cropX, cropY, 0, 0, new Size(cropW, cropH), CopyPixelOperation.SourceCopy);
            }

            int sw = cropW * 2;
            int sh = cropH * 2;
            scaledBmp = new Bitmap(sw, sh, PixelFormat.Format32bppArgb);
            using (Graphics g2 = Graphics.FromImage(scaledBmp)) {
                g2.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g2.DrawImage(rawBmp, 0, 0, sw, sh);
            }

            // Enhance dark-gold PoE2 zone text into crisp black-on-white for Windows OCR
            Rectangle lockRect = new Rectangle(0, 0, sw, sh);
            BitmapData bd = scaledBmp.LockBits(lockRect, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            try {
                int byteCount = Math.Abs(bd.Stride) * sh;
                byte[] buf = new byte[byteCount];
                Marshal.Copy(bd.Scan0, buf, 0, byteCount);
                for (int i = 0; i < byteCount; i += 4) {
                    int b = buf[i];
                    int g = buf[i + 1];
                    int r = buf[i + 2];
                    int lum = (r * 45 + g * 40 + b * 15) / 100;
                    int inv;
                    if (lum >= 115) {
                        inv = 0;
                    } else if (lum <= 68) {
                        inv = 255;
                    } else {
                        inv = 255 - ((lum - 68) * 255 / 47);
                    }
                    byte v = (byte)inv;
                    buf[i] = v;
                    buf[i + 1] = v;
                    buf[i + 2] = v;
                    buf[i + 3] = 255;
                }
                Marshal.Copy(buf, 0, bd.Scan0, byteCount);
            } finally {
                scaledBmp.UnlockBits(bd);
            }

            ms = new MemoryStream();
            scaledBmp.Save(ms, ImageFormat.Png);
            return ms.ToArray();
        } catch {
            return null;
        } finally {
            if (ms != null) ms.Dispose();
            if (scaledBmp != null) scaledBmp.Dispose();
            if (rawBmp != null) rawBmp.Dispose();
        }
    }
}

public class Poe2HotkeySink : NativeWindow {
    public const int WM_HOTKEY = 0x0312;
    public event Action<int> HotkeyPressed;

    public Poe2HotkeySink() {
        CreateParams cp = new CreateParams();
        this.CreateHandle(cp);
    }

    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_HOTKEY) {
            Action<int> handler = HotkeyPressed;
            if (handler != null) {
                handler(m.WParam.ToInt32());
            }
        }
        base.WndProc(ref m);
    }
}
"@

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies System.Windows.Forms, System.Drawing

# Per-Monitor DPI v2 활성화
[Poe2OverlayWin32]::EnablePerMonitorDpi()

$script:selfPid = [uint32]([System.Diagnostics.Process]::GetCurrentProcess().Id)
$script:utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Utf8Atomic([string]$path, [string]$content) {
    $tmpPath = "$path.tmp"
    [System.IO.File]::WriteAllText($tmpPath, $content, $script:utf8NoBom)
    [System.IO.File]::Copy($tmpPath, $path, $true)
    Remove-Item -LiteralPath $tmpPath -Force -ErrorAction SilentlyContinue
}

# Edge / Chrome / Whale 탐색
function Find-ChromiumBrowser {
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
        (Join-Path $env:LocalAppData 'Microsoft\Edge\Application\msedge.exe'),
        (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
        (Join-Path $env:LocalAppData 'Google\Chrome\Application\chrome.exe'),
        (Join-Path $env:ProgramFiles 'Naver\Naver Whale\Application\whale.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Naver\Naver Whale\Application\whale.exe')
    )
    foreach ($p in $candidates) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }
    return $null
}

$browserExe = Find-ChromiumBrowser
if (-not $browserExe) {
    [System.Windows.Forms.MessageBox]::Show(
        (S 'missingBrowser'),
        (S 'appTitle'),
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    $mutex.ReleaseMutex()
    $mutex.Dispose()
    exit 1
}

# v8.9 전용 프로필:
# - Default\Local Storage\leveldb(체크·메모·UI 설정)는 100% 보존
# - Default\Preferences는 PS 5.1 JSON DateTime 변환 오류 없이 매 실행 깨끗한 동기화 차단 JSON으로 갱신
# - Local State는 os_crypt 보존을 위해 미존재 시에만 초기 생성
$profileDir = Join-Path $env:LocalAppData 'PoE2ActGuideOverlayV74'
$defaultProfileDir = Join-Path $profileDir 'Default'
if (-not (Test-Path -LiteralPath $defaultProfileDir)) {
    New-Item -ItemType Directory -Path $defaultProfileDir -Force | Out-Null
}

function Patch-BrowserProfile {
    try {
        $firstRunFile = Join-Path $profileDir 'First Run'
        if (-not (Test-Path -LiteralPath $firstRunFile)) {
            [System.IO.File]::WriteAllText($firstRunFile, '', $script:utf8NoBom)
        }

        $prefsFile = Join-Path $defaultProfileDir 'Preferences'
        $prefsJson = '{"browser":{"has_seen_welcome_page":true,"show_hub_apps_tower":false},"fre":{"has_user_completed_fre":true},"signin":{"allowed":false,"allowed_on_next_startup":false,"implicit_signin_allowed":false},"sync":{"suppress_start":true,"requested":false},"sync_promo":{"show_on_first_run_allowed":false,"user_skipped":true,"view_count":99},"edge":{"first_run_completed":true,"implicit_signin_enabled":false,"show_signin_promo":false,"sync_consent_shown":true,"auto_import_at_first_run_completed":true,"import_from_other_browser_prompt_shown":true},"profile":{"exit_type":"Normal","exited_cleanly":true},"first_run_tabs":[]}'
        Write-Utf8Atomic $prefsFile $prefsJson

        $localStateFile = Join-Path $profileDir 'Local State'
        if (-not (Test-Path -LiteralPath $localStateFile)) {
            $localStateJson = '{"browser":{"has_seen_welcome_page":true},"fre":{"has_user_completed_fre":true},"edge":{"first_run_completed":true,"fre":{"has_user_completed_fre":true}}}'
            Write-Utf8Atomic $localStateFile $localStateJson
        }
    } catch {}
}

Patch-BrowserProfile

# 주 모니터 우측 배치 좌표 계산 (물리 픽셀 & Chromium DIP 동시 준비)
$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$dpiScale = 1.0
try {
    $gDpi = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero)
    if ($gDpi.DpiX -gt 0) { $dpiScale = $gDpi.DpiX / 96.0 }
    $gDpi.Dispose()
} catch {}

$winDipW = 380
$winDipH = 650
$defaultPhysW = [int]([Math]::Round($winDipW * $dpiScale))
$defaultPhysH = [int]([Math]::Round($winDipH * $dpiScale))
$marginPx = [int]([Math]::Round(24 * $dpiScale))
$defaultPhysX = [Math]::Max($wa.Left, $wa.Right - $defaultPhysW - $marginPx)
$defaultPhysY = [Math]::Max($wa.Top, $wa.Top + [int](($wa.Height - $defaultPhysH) / 2))

$physX = $defaultPhysX
$physY = $defaultPhysY
$physW = $defaultPhysW
$physH = $defaultPhysH

# 마지막으로 조절한 창 위치·크기 자동 복원 (연결된 모니터 작업 영역 내에 있을 때만)
$boundsFile = Join-Path $profileDir 'window_bounds.json'
function Test-BoundsOnScreen([int]$bx, [int]$by, [int]$bw, [int]$bh) {
    if ($bw -lt 260 -or $bh -lt 280 -or $bw -gt 1600 -or $bh -gt 1800) { return $false }
    $midX = $bx + [int]($bw / 2)
    $midY = $by + [int]([Math]::Min($bh / 2, 120))
    foreach ($scr in [System.Windows.Forms.Screen]::AllScreens) {
        $r = $scr.WorkingArea
        if ($midX -ge $r.Left -and $midX -le $r.Right -and $midY -ge $r.Top -and $midY -le $r.Bottom) {
            return $true
        }
    }
    return $false
}

function Save-WindowBounds([int]$bx, [int]$by, [int]$bw, [int]$bh) {
    try {
        if (-not (Test-BoundsOnScreen $bx $by $bw $bh)) { return }
        $json = '{"x":' + $bx + ',"y":' + $by + ',"w":' + $bw + ',"h":' + $bh + '}'
        Write-Utf8Atomic $boundsFile $json
    } catch {}
}

if (Test-Path -LiteralPath $boundsFile) {
    try {
        $rawBounds = [System.IO.File]::ReadAllText($boundsFile)
        $bObj = $rawBounds | ConvertFrom-Json
        if ($bObj -and (Test-BoundsOnScreen ([int]$bObj.x) ([int]$bObj.y) ([int]$bObj.w) ([int]$bObj.h))) {
            $physX = [int]$bObj.x
            $physY = [int]$bObj.y
            $physW = [int]$bObj.w
            $physH = [int]$bObj.h
        }
    } catch {}
}

$dipX = [int]([Math]::Round($physX / $dpiScale))
$dipY = [int]([Math]::Round($physY / $dpiScale))
$winDipW = [int]([Math]::Round($physW / $dpiScale))
$winDipH = [int]([Math]::Round($physH / $dpiScale))

$syncConfigFile = Join-Path $profileDir 'sync_config.json'

$script:tcpListener = $null
$script:syncPort = 0
try {
    $script:tcpListener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
    $script:tcpListener.Start()
    $script:syncPort = ([System.Net.IPEndPoint]$script:tcpListener.LocalEndpoint).Port
} catch {
    $script:syncPort = 0
}

$langQuery = if ($script:uiLang -eq 'en') { '&lang=en' } else { '&lang=ko' }
$portQuery = if ($script:syncPort -gt 0) { "&port=$($script:syncPort)" } else { '' }
$fileUri = (New-Object System.Uri($htmlPath)).AbsoluteUri + '?overlay=1' + $langQuery + $portQuery + '#overlay'

# Default 프로필 고정(localStorage 유지) + 동기화/로그인/FRE 억제 플래그
$browserArgs = @(
    "--app=$fileUri",
    "--user-data-dir=`"$profileDir`"",
    "--profile-directory=Default",
    "--window-size=$winDipW,$winDipH",
    "--window-position=$dipX,$dipY",
    "--disable-gpu",
    "--disable-direct-composition",
    "--disable-background-mode",
    "--disable-sync",
    "--disable-sync-preferences",
    "--disable-signin-promo",
    "--disable-extensions",
    "--disable-default-apps",
    "--disable-component-update",
    "--disable-search-engine-choice-screen",
    "--disable-client-side-phishing-detection",
    "--deny-permission-prompts",
    "--no-first-run",
    "--no-default-browser-check",
    "--noerrdialogs",
    "--disable-features=Translate,msImplicitSignIn,msImplicitSignInWithAccountManager,msEdgeAccountConsistency,msEdgeOnRamp,msProfileSync,msEdgeFRE,msEdgeFirstRun,msEdgeSignInPromo,msEdgeSignInOnFirstRun,msEdgeAutoImport,msTokenBroker,msEdgeProfileSignIn,msEdgeFreWelcome,msEdgeSync,msEdgeSignInModal,msEdgeWebAccountManager,OptimizationGuideModelDownloading"
)

# =============================================================================
# 상태 변수 (B방식: 350ms 호버 표시 / 300ms 이탈 숨김 + 알트탭 자동 숨김)
# =============================================================================
$HOVER_REVEAL_MS    = 350
$LEAVE_HIDE_MS      = 300
$ALTTAB_DEBOUNCE_MS = 250

$script:sw              = [System.Diagnostics.Stopwatch]::StartNew()
$script:targetHwnd      = [IntPtr]::Zero
$script:everFound       = $false
$script:lostTicks       = 0
$script:startTime       = Get-Date
$script:startupFixUntil = [int64]0
$script:syncGuardUntil  = [int64]0
$script:lastPopupChk    = [int64]0

$script:currentOpacity  = 80
$script:lastTitleOp     = -1
$script:lastTitleAS     = -1
$script:lastTitleCM     = ''
$script:isHidden        = $false
$script:chromaEnabled   = $true

# 알트탭 자동 숨김 상태 (게임 창 핸들 캐시로 35ms 루프 부하 최소화)
$script:altTabHideEnabled  = $true
$script:autoHiddenByAltTab = $false
$script:altTabManualPeek   = $false
$script:altTabAwaySince    = [int64]0
$script:pendingShowNA      = $false
$script:cachedGameHwnd     = [IntPtr]::Zero
$script:lastGameScanTick   = [int64]0

# POE2_STEP3_CLEANUP: 동작 모드: 'auto' (B방식 기본), 'locked' (완전 고정 투과)
$script:behaviorMode    = 'auto'

$script:uiRevealed      = $true
$script:introGraceUntil = $script:sw.ElapsedMilliseconds + 2200
$script:hoverStartTick  = [int64]0
$script:leaveStartTick  = [int64]0
$script:wasBtnDownOut   = $false
$script:wasInteracting  = $false

$script:lastStyleKey    = ''
$script:lastRgnKey      = ''
$script:lastDwmKey      = ''
$script:lastTitleStr    = ''

# 파싱된 HTML 메타데이터
$script:metaIW = 0
$script:metaIH = 0
$script:metaBT = 0
$script:metaCT = 0
$script:metaBB = 0
$script:metaCB = 0
$script:metaM  = 'A'
$script:metaBU = 0
$script:metaLK = 0
$script:metaCH = 0
$script:metaMT = 0
$script:metaMB = 0
$script:lastFitNonce = 0
$script:pendingFitW = 0
$script:pendingFitCH = 0
$script:pendingFitNonce = 0
$script:savedBoundsKey = "$physX,$physY,$physW,$physH"
$script:lastSeenBoundsKey = ''
$script:boundsStableSince = [int64]0

# =============================================================================
# 하이브리드 자동 구역 연동 (1순위: KakaoClient.txt / Client.txt | 2순위: 우측 상단 OCR)
# =============================================================================
$script:autoSyncEnabled   = $true
$script:completeMode      = 'A'   # A: 진행 방향 자동 완료 (기본) / B: 수동 체크 + 경유 보정
$script:customLogPath     = ''
$script:promptedMissing   = $false
$script:activeLogPath     = ''
$script:logActive         = $false
$script:logOffset         = [int64]0
$script:logCarry          = ''
$script:syncSeq           = 0
$script:lastDetectedZone  = ''
$script:lastDetectedSrc   = 'log'
$script:trayCmdSeq        = 0
$script:lastLpNonce       = 0
$script:pendingLpNonce    = 0
$script:dialogOpen        = $false
$script:lastLogPollTick   = [int64]0
$script:lastOcrPollTick   = [int64]0
$script:lastRedetectTick  = [int64]0
$script:lastOcrZone       = ''
$script:ocrEngineKo       = $null
$script:ocrEngineEn       = $null
$script:ocrEngineFallback = $null
$script:ocrInitAttempted  = $false
$script:ocrAvailable      = $false

function Escape-JsString([string]$s) {
    if (-not $s) { return '' }
    return $s.Replace('\', '\\').Replace('"', '\"').Replace("`r", '').Replace("`n", ' ')
}

function Load-SyncConfig {
    if (-not (Test-Path -LiteralPath $syncConfigFile)) { return }
    try {
        $raw = [System.IO.File]::ReadAllText($syncConfigFile)
        $cfg = $raw | ConvertFrom-Json
        if ($null -ne $cfg.autoSync) { $script:autoSyncEnabled = [bool]$cfg.autoSync }
        if ($cfg.completeMode -eq 'B' -or $cfg.completeMode -eq 'A') { $script:completeMode = [string]$cfg.completeMode }
        if ($cfg.customLogPath) { $script:customLogPath = [string]$cfg.customLogPath }
        if ($null -ne $cfg.promptedMissing) { $script:promptedMissing = [bool]$cfg.promptedMissing }
        if ($null -ne $cfg.altTabHide) { $script:altTabHideEnabled = [bool]$cfg.altTabHide }
    } catch {}
}

function Save-SyncConfig {
    try {
        $asVal = if ($script:autoSyncEnabled) { 'true' } else { 'false' }
        $pmVal = if ($script:promptedMissing) { 'true' } else { 'false' }
        $atVal = if ($script:altTabHideEnabled) { 'true' } else { 'false' }
        $cmVal = if ($script:completeMode -eq 'B') { 'B' } else { 'A' }
        $lpEsc = Escape-JsString $script:customLogPath
        $json = '{"autoSync":' + $asVal + ',"completeMode":"' + $cmVal + '","customLogPath":"' + $lpEsc + '","promptedMissing":' + $pmVal + ',"altTabHide":' + $atVal + '}'
        Write-Utf8Atomic $syncConfigFile $json
    } catch {}
}

function Build-SyncJson {
    $lStatus = if ($script:logActive) { 'ok' } else { 'missing' }
    $aSrc = if (-not $script:autoSyncEnabled) { 'off' } elseif ($script:logActive) { 'log' } else { 'ocr' }
    $lFile = if ($script:activeLogPath) { [System.IO.Path]::GetFileName($script:activeLogPath) } else { '' }
    $tAS = if ($script:autoSyncEnabled) { 1 } else { 0 }
    $tCM = if ($script:completeMode -eq 'B') { 'B' } else { 'A' }
    return '{' +
        '"seq":' + $script:syncSeq + ',' +
        '"zone":"' + (Escape-JsString $script:lastDetectedZone) + '",' +
        '"source":"' + (Escape-JsString $script:lastDetectedSrc) + '",' +
        '"logStatus":"' + $lStatus + '",' +
        '"activeSource":"' + $aSrc + '",' +
        '"logFile":"' + (Escape-JsString $lFile) + '",' +
        '"logPath":"' + (Escape-JsString $script:activeLogPath) + '",' +
        '"cmdSeq":' + $script:trayCmdSeq + ',' +
        '"trayAS":' + $tAS + ',' +
        '"trayCM":"' + $tCM + '"' +
        '}'
}

function Send-HttpResponse($stream, [string]$statusLine, [string]$contentType, [string]$bodyText) {
    $bodyBytes = if ($bodyText) { [System.Text.Encoding]::UTF8.GetBytes($bodyText) } else { New-Object byte[] 0 }
    $header = "HTTP/1.1 $statusLine`r`n" +
        "Access-Control-Allow-Origin: *`r`n" +
        "Access-Control-Allow-Methods: GET, OPTIONS`r`n" +
        "Access-Control-Allow-Headers: *`r`n" +
        "Access-Control-Allow-Private-Network: true`r`n" +
        "Cache-Control: no-store, no-cache, must-revalidate`r`n"
    if ($contentType) {
        $header += "Content-Type: $contentType`r`n"
    }
    $header += "Content-Length: $($bodyBytes.Length)`r`nConnection: close`r`n`r`n"
    $hdrBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
    $stream.Write($hdrBytes, 0, $hdrBytes.Length)
    if ($bodyBytes.Length -gt 0) {
        $stream.Write($bodyBytes, 0, $bodyBytes.Length)
    }
    $stream.Flush()
}

function Service-SyncTcpRequests {
    if (-not $script:tcpListener) { return }
    $handled = 0
    try {
        while ($script:tcpListener.Pending() -and $handled -lt 8) {
            $handled++
            $client = $null
            $stream = $null
            try {
                $client = $script:tcpListener.AcceptTcpClient()
                $client.ReceiveTimeout = 40
                $client.SendTimeout = 100
                $stream = $client.GetStream()
                $reqLine = ''
                $inBuf = New-Object byte[] 2048
                $totalRead = 0
                $waitLoops = 0
                while (-not $stream.DataAvailable -and $waitLoops -lt 6) {
                    Start-Sleep -Milliseconds 1
                    $waitLoops++
                }
                while ($stream.DataAvailable -and $totalRead -lt 2048) {
                    $r = $stream.Read($inBuf, $totalRead, (2048 - $totalRead))
                    if ($r -le 0) { break }
                    $totalRead += $r
                    $soFar = [System.Text.Encoding]::ASCII.GetString($inBuf, 0, $totalRead)
                    if ($soFar.IndexOf("`r`n`r`n") -ge 0) { break }
                }
                if ($totalRead -gt 0) {
                    $reqTxt = [System.Text.Encoding]::ASCII.GetString($inBuf, 0, $totalRead)
                    $nlIdx = $reqTxt.IndexOf("`r`n")
                    $reqLine = if ($nlIdx -gt 0) { $reqTxt.Substring(0, $nlIdx) } else { $reqTxt }
                }

                if ($reqLine.StartsWith('OPTIONS ')) {
                    Send-HttpResponse $stream '204 No Content' '' ''
                } elseif ($reqLine -match '^GET\s+/sync\.js') {
                    $bodyJs = 'window.__POE2_SYNC__=' + (Build-SyncJson) + ';'
                    Send-HttpResponse $stream '200 OK' 'application/javascript; charset=utf-8' $bodyJs
                } else {
                    $bodyJson = Build-SyncJson
                    Send-HttpResponse $stream '200 OK' 'application/json; charset=utf-8' $bodyJson
                }
            } catch {
            } finally {
                if ($stream) { try { $stream.Dispose() } catch {} }
                if ($client) { try { $client.Close() } catch {} }
            }
        }
    } catch {}
}

function Resolve-PoE2LogPath([string]$inputPath) {
    if (-not $inputPath) { return '' }
    $p = $inputPath.Trim().Trim('"').Trim("'")
    if (-not $p) { return '' }
    if (Test-Path -LiteralPath $p -PathType Leaf) {
        return $p
    }
    if (Test-Path -LiteralPath $p -PathType Container) {
        $candidates = @(
            (Join-Path $p 'KakaoClient.txt'),
            (Join-Path $p 'Client.txt'),
            (Join-Path $p 'logs\KakaoClient.txt'),
            (Join-Path $p 'logs\Client.txt')
        )
        $existing = @()
        foreach ($c in $candidates) {
            if (Test-Path -LiteralPath $c -PathType Leaf) {
                $existing += (Get-Item -LiteralPath $c)
            }
        }
        if ($existing.Count -gt 0) {
            $best = $existing | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
            return $best.FullName
        }
    }
    return ''
}

function Find-PoE2LogFile {
    # 1) 사용자 지정 경로 우선
    if ($script:customLogPath) {
        $resolved = Resolve-PoE2LogPath $script:customLogPath
        if ($resolved) { return $resolved }
    }

    $found = @()

    # 2) 실행 중인 PoE2 프로세스 폴더 탐색 (관리자 권한 실행 시 예외 무시)
    try {
        $procs = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^PathOfExile' }
        foreach ($pr in $procs) {
            try {
                $exe = $pr.MainModule.FileName
                if ($exe) {
                    $dir = Split-Path -Parent $exe
                    foreach ($lf in @('logs\KakaoClient.txt', 'logs\Client.txt')) {
                        $cand = Join-Path $dir $lf
                        if (Test-Path -LiteralPath $cand -PathType Leaf) {
                            $found += (Get-Item -LiteralPath $cand)
                        }
                    }
                }
            } catch {}
        }
    } catch {}

    # 3) 모든 로컬 드라이브의 카카오(Daum Games) / Steam / GGG 기본 경로 탐색
    $relPaths = @(
        'Daum Games\Path of Exile2\logs\KakaoClient.txt',
        'Daum Games\Path of Exile 2\logs\KakaoClient.txt',
        'Daum Games\Path of Exile2\logs\Client.txt',
        'KakaoGames\Path of Exile2\logs\KakaoClient.txt',
        'KakaoGames\Path of Exile 2\logs\KakaoClient.txt',
        'KakaoGames\Path of Exile2\logs\Client.txt',
        'Program Files (x86)\Steam\steamapps\common\Path of Exile 2\logs\Client.txt',
        'Program Files (x86)\Steam\steamapps\common\Path of Exile 2\logs\KakaoClient.txt',
        'SteamLibrary\steamapps\common\Path of Exile 2\logs\Client.txt',
        'SteamLibrary\steamapps\common\Path of Exile 2\logs\KakaoClient.txt',
        'Program Files (x86)\Grinding Gear Games\Path of Exile 2\logs\Client.txt',
        'Program Files\Grinding Gear Games\Path of Exile 2\logs\Client.txt',
        'Program Files\Epic Games\PathOfExile2\logs\Client.txt',
        'Program Files\Epic Games\Path of Exile 2\logs\Client.txt',
        'Epic Games\PathOfExile2\logs\Client.txt',
        'Epic Games\Path of Exile 2\logs\Client.txt',
        'Games\Path of Exile2\logs\KakaoClient.txt',
        'Games\Path of Exile 2\logs\KakaoClient.txt',
        'Games\Path of Exile 2\logs\Client.txt'
    )
    try {
        $drives = [System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady }
        foreach ($d in $drives) {
            $root = $d.RootDirectory.FullName
            foreach ($rel in $relPaths) {
                $cand = Join-Path $root $rel
                if (Test-Path -LiteralPath $cand -PathType Leaf) {
                    $found += (Get-Item -LiteralPath $cand)
                }
            }
        }
    } catch {}

    # 4) Steam 설치 경로 (HKCU 레지스트리 포함) & libraryfolders.vdf 추가 라이브러리 탐색
    try {
        $steamRoots = @('C:\Program Files (x86)\Steam')
        try {
            $regSteam = (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -Name 'SteamPath' -ErrorAction SilentlyContinue).SteamPath
            if ($regSteam) {
                $normSteam = $regSteam.Replace('/', '\')
                if ($steamRoots -notcontains $normSteam) { $steamRoots += $normSteam }
            }
        } catch {}
        foreach ($sr in $steamRoots) {
            foreach ($lf in @('steamapps\common\Path of Exile 2\logs\Client.txt', 'steamapps\common\Path of Exile 2\logs\KakaoClient.txt')) {
                $candDirect = Join-Path $sr $lf
                if (Test-Path -LiteralPath $candDirect -PathType Leaf) {
                    $found += (Get-Item -LiteralPath $candDirect)
                }
            }
            $vdf = Join-Path $sr 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $vdf) {
                $vdfTxt = [System.IO.File]::ReadAllText($vdf)
                $ms = [regex]::Matches($vdfTxt, '"path"\s+"([^"]+)"')
                foreach ($m in $ms) {
                    $libRoot = $m.Groups[1].Value.Replace('\\', '\')
                    foreach ($lf in @('steamapps\common\Path of Exile 2\logs\Client.txt', 'steamapps\common\Path of Exile 2\logs\KakaoClient.txt')) {
                        $cand = Join-Path $libRoot $lf
                        if (Test-Path -LiteralPath $cand -PathType Leaf) {
                            $found += (Get-Item -LiteralPath $cand)
                        }
                    }
                }
            }
        }
    } catch {}

    if ($found.Count -gt 0) {
        $best = $found | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
        return $best.FullName
    }
    return ''
}

function Extract-ZoneFromLogLine([string]$line) {
    if (-not $line) { return '' }
    # 1) PoE2 실제 엔진 로그 최우선: [SCENE] Set Source [클리어펠] / [Clearfell]
    if ($line -match '\[SCENE\]\s+Set Source\s+\[([^\]]+)\]') {
        $z = $Matches[1].Trim()
        if ($z -and $z -notmatch '^(?:\(null\)|null|login|title|character\s*select|로그인|캐릭터\s*선택)$') {
            return $z
        }
        return ''
    }
    # 2) PoE2 로딩 완료 로그: [LOADING SCREEN] (클리어펠) Duration = ...
    if ($line -match '\[LOADING SCREEN\]\s+\(([^)]+)\)') {
        $z = $Matches[1].Trim()
        if ($z -and $z -notmatch '^(?:\(null\)|null|login|title|character\s*select|로그인|캐릭터\s*선택)$') {
            return $z
        }
        return ''
    }
    # 3) 구형/채팅형 진입 로그 호환 (한국어 / 영문)
    if ($line -match ':\s*([^:\r\n]+?)(?:\(으\)로|으로|로|에)\s*(?:진입|입장|이동)했습니다\.?\s*$') {
        $z = $Matches[1].Trim()
        $z = $z -replace '\s*지역$', ''
        return $z.Trim()
    }
    if ($line -match ':\s*You have entered\s+([^\r\n]+?)\.?\s*$') {
        return $Matches[1].Trim()
    }
    return ''
}

$script:lastEmitTick = [int64]0
function Emit-DetectedZone([string]$zoneName, [string]$src) {
    if (-not $zoneName) { return }
    $nowEmit = $script:sw.ElapsedMilliseconds
    if ($zoneName -eq $script:lastDetectedZone -and ($nowEmit - $script:lastEmitTick) -lt 5000) {
        return
    }
    $script:lastEmitTick = $nowEmit
    $script:syncSeq++
    $script:lastDetectedZone = $zoneName
    $script:lastDetectedSrc = $src
    Service-SyncTcpRequests
}

function Attach-PoE2LogFile([string]$path, [bool]$scanRecentOnAttach) {
    if (-not $path -or (-not (Test-Path -LiteralPath $path -PathType Leaf))) {
        $script:activeLogPath = ''
        $script:logActive = $false
        $script:logOffset = 0
        $script:logCarry = ''
        Service-SyncTcpRequests
        return
    }
    $script:activeLogPath = $path
    $script:logActive = $true
    $script:logCarry = ''
    try {
        $fi = New-Object System.IO.FileInfo($path)
        $len = $fi.Length
        $script:logOffset = $len

        # 300MB+ 대용량 로그에서도 끝에서 256KB씩 역방향 스캔(최대 4MB · 시간 제한 없음)해 현재 지역 즉시 동기화
        if ($scanRecentOnAttach -and $len -gt 0) {
            $fs = New-Object System.IO.FileStream($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
            try {
                $chunkSize = 262144
                $maxScan = 4194304
                $scanned = [int64]0
                $pos = $len
                $foundInitialZone = ''
                while ($pos -gt 0 -and $scanned -lt $maxScan -and (-not $foundInitialZone)) {
                    $readLen = [int][Math]::Min($chunkSize, $pos)
                    $pos -= $readLen
                    $scanned += $readLen
                    $fs.Seek($pos, [System.IO.SeekOrigin]::Begin) | Out-Null
                    $buf = New-Object byte[] $readLen
                    $got = $fs.Read($buf, 0, $readLen)
                    if ($got -le 0) { break }
                    $chunk = [System.Text.Encoding]::UTF8.GetString($buf, 0, $got)
                    $lines = $chunk -split "`r?`n"
                    $startIdx = if ($pos -gt 0) { 1 } else { 0 }
                    for ($i = $lines.Length - 1; $i -ge $startIdx; $i--) {
                        $z = Extract-ZoneFromLogLine $lines[$i]
                        if ($z) {
                            $foundInitialZone = $z
                            break
                        }
                    }
                }
                if ($foundInitialZone) {
                    Emit-DetectedZone $foundInitialZone 'log'
                }
            } finally {
                $fs.Dispose()
            }
        }
    } catch {
        $script:logActive = $false
    }
    Service-SyncTcpRequests
}

function Poll-PoE2Log {
    if (-not $script:logActive -or (-not $script:activeLogPath)) { return }
    if (-not (Test-Path -LiteralPath $script:activeLogPath -PathType Leaf)) {
        $script:logActive = $false
        Service-SyncTcpRequests
        return
    }
    try {
        $fs = New-Object System.IO.FileStream($script:activeLogPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            $len = $fs.Length
            if ($len -lt $script:logOffset) {
                $script:logOffset = 0
                $script:logCarry = ''
            }
            if ($len -le $script:logOffset) { return }
            $toRead = [int][Math]::Min(524288, ($len - $script:logOffset))
            $fs.Seek($script:logOffset, [System.IO.SeekOrigin]::Begin) | Out-Null
            $buf = New-Object byte[] $toRead
            $got = $fs.Read($buf, 0, $toRead)
            if ($got -le 0) { return }
            $script:logOffset += $got
            $text = $script:logCarry + [System.Text.Encoding]::UTF8.GetString($buf, 0, $got)
            $endsWithNl = $text.EndsWith("`n")
            $parts = $text -split "`r?`n"
            if (-not $endsWithNl -and $parts.Length -gt 0) {
                $script:logCarry = $parts[$parts.Length - 1]
                $limit = $parts.Length - 1
            } else {
                $script:logCarry = ''
                $limit = $parts.Length
            }
            $lastZoneFound = ''
            for ($i = 0; $i -lt $limit; $i++) {
                $z = Extract-ZoneFromLogLine $parts[$i]
                if ($z) { $lastZoneFound = $z }
            }
            if ($lastZoneFound) {
                Emit-DetectedZone $lastZoneFound 'log'
            }
        } finally {
            $fs.Dispose()
        }
    } catch {}
}

# 2순위 보조 수단: Windows 10/11 기본 내장 WinRT OCR (무설치 · PS 5.1 AsTask 브리지)
$script:winRtAsTaskOpMethod = $null
$script:winRtAsTaskActionMethod = $null

function Wait-WinRtAsync($asyncOp, [Type]$resultType, [int]$timeoutMs = 800) {
    if (-not $asyncOp) { return $null }
    try {
        if ($null -eq $resultType) {
            if ($script:winRtAsTaskActionMethod) {
                $task = $script:winRtAsTaskActionMethod.Invoke($null, @($asyncOp))
                [void]$task.Wait($timeoutMs)
                return $task.IsCompleted
            }
        } elseif ($script:winRtAsTaskOpMethod) {
            $genMethod = $script:winRtAsTaskOpMethod.MakeGenericMethod(@($resultType))
            $task = $genMethod.Invoke($null, @($asyncOp))
            if ($task.Wait($timeoutMs)) {
                return $task.Result
            }
        }
    } catch {}
    return $null
}

function Init-WinRtOcr {
    if ($script:ocrInitAttempted) { return $script:ocrAvailable }
    $script:ocrInitAttempted = $true
    try {
        Add-Type -AssemblyName System.Runtime.WindowsRuntime
        $extMethods = [System.WindowsRuntimeSystemExtensions].GetMethods()
        foreach ($m in $extMethods) {
            if ($m.Name -eq 'AsTask' -and $m.GetParameters().Count -eq 1) {
                $pTypeName = $m.GetParameters()[0].ParameterType.Name
                if ($m.IsGenericMethodDefinition -and $m.GetGenericArguments().Count -eq 1 -and $pTypeName -like 'IAsyncOperation*') {
                    $script:winRtAsTaskOpMethod = $m
                } elseif ((-not $m.IsGenericMethodDefinition) -and $pTypeName -eq 'IAsyncAction') {
                    $script:winRtAsTaskActionMethod = $m
                }
            }
        }
        [void][Windows.Media.Ocr.OcrEngine, Windows.Media.Ocr, ContentType=WindowsRuntime]
        [void][Windows.Media.Ocr.OcrResult, Windows.Media.Ocr, ContentType=WindowsRuntime]
        [void][Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
        [void][Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
        [void][Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType=WindowsRuntime]
        [void][Windows.Storage.Streams.DataWriter, Windows.Storage.Streams, ContentType=WindowsRuntime]
        [void][Windows.Globalization.Language, Windows.Globalization, ContentType=WindowsRuntime]

        try {
            $koLang = New-Object Windows.Globalization.Language('ko')
            $script:ocrEngineKo = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($koLang)
        } catch {}
        try {
            $enLang = New-Object Windows.Globalization.Language('en-US')
            $script:ocrEngineEn = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($enLang)
            if (-not $script:ocrEngineEn) {
                $enLang2 = New-Object Windows.Globalization.Language('en')
                $script:ocrEngineEn = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($enLang2)
            }
        } catch {}
        try {
            $script:ocrEngineFallback = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
        } catch {}
        if ($script:ocrEngineKo -or $script:ocrEngineEn -or $script:ocrEngineFallback) {
            $script:ocrAvailable = $true
        }
    } catch {
        $script:ocrAvailable = $false
    }
    return $script:ocrAvailable
}

function Poll-TopRightOcr([IntPtr]$overlayHwnd) {
    if (-not $script:autoSyncEnabled -or $script:logActive -or $script:autoHiddenByAltTab) { return }
    # PoE2가 포그라운드가 아닐 때 다른 창 화면을 오탐 캡처하지 않도록 차단
    $fgForOcr = [Poe2OverlayWin32]::GetForegroundWindow()
    if (-not [Poe2OverlayWin32]::IsPoE2Window($fgForOcr)) { return }
    if (-not (Init-WinRtOcr)) { return }
    $gameHwnd = [Poe2OverlayWin32]::FindGameWindow($false)
    if ($gameHwnd -eq [IntPtr]::Zero) { return }
    $pngBytes = [Poe2OverlayWin32]::CaptureTopRightOcrPng($gameHwnd, $overlayHwnd)
    if (-not $pngBytes -or $pngBytes.Length -lt 64) { return }

    $stream = $null
    $writer = $null
    try {
        $stream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
        $writer = New-Object Windows.Storage.Streams.DataWriter($stream)
        $writer.WriteBytes($pngBytes)
        [void](Wait-WinRtAsync ($writer.StoreAsync()) ([uint32]) 400)
        [void](Wait-WinRtAsync ($writer.FlushAsync()) ([bool]) 400)
        $writer.DetachStream() | Out-Null
        $stream.Seek(0)

        $decoder = Wait-WinRtAsync ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder]) 500
        if (-not $decoder) { return }
        $softBmp = Wait-WinRtAsync ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap]) 500
        if (-not $softBmp) { return }
        $primaryEng = if ($script:uiLang -eq 'en') {
            if ($script:ocrEngineEn) { $script:ocrEngineEn } elseif ($script:ocrEngineFallback) { $script:ocrEngineFallback } else { $script:ocrEngineKo }
        } else {
            if ($script:ocrEngineKo) { $script:ocrEngineKo } elseif ($script:ocrEngineFallback) { $script:ocrEngineFallback } else { $script:ocrEngineEn }
        }
        $secondaryEng = if ($script:uiLang -eq 'en') { $script:ocrEngineKo } else { $script:ocrEngineEn }

        $cleanLine = ''
        if ($primaryEng) {
            $ocrRes = Wait-WinRtAsync ($primaryEng.RecognizeAsync($softBmp)) ([Windows.Media.Ocr.OcrResult]) 700
            if ($ocrRes -and $ocrRes.Lines -and $ocrRes.Lines.Count -gt 0) {
                $cleanLine = ([string]$ocrRes.Lines[0].Text).Trim()
            }
        }
        # 한글 Windows에서 영문 클라이언트를 실행 중인 경우(한글 미포함) 영문 OCR로 정밀 재인식
        if ($secondaryEng -and ($secondaryEng -ne $primaryEng)) {
            $needRetry = (-not $cleanLine) -or ($cleanLine.Length -lt 3) -or ($script:uiLang -ne 'en' -and $cleanLine -notmatch '[가-힣]') -or ($script:uiLang -eq 'en' -and $cleanLine -notmatch '[A-Za-z]')
            if ($needRetry) {
                $ocrRes2 = Wait-WinRtAsync ($secondaryEng.RecognizeAsync($softBmp)) ([Windows.Media.Ocr.OcrResult]) 700
                if ($ocrRes2 -and $ocrRes2.Lines -and $ocrRes2.Lines.Count -gt 0) {
                    $altLine = ([string]$ocrRes2.Lines[0].Text).Trim()
                    if ($altLine.Length -ge 2) { $cleanLine = $altLine }
                }
            }
        }
        try { $softBmp.Dispose() } catch {}
        if ($cleanLine.Length -ge 2 -and $cleanLine -ne $script:lastOcrZone) {
            $script:lastOcrZone = $cleanLine
            Emit-DetectedZone $cleanLine 'ocr'
        }
    } catch {
    } finally {
        if ($writer) { try { $writer.Dispose() } catch {} }
        if ($stream) { try { $stream.Dispose() } catch {} }
    }
}

function Show-LogPathDialog([bool]$isInitialPrompt) {
    if ($script:dialogOpen) { return }
    $script:dialogOpen = $true
    try {
        $form = New-Object System.Windows.Forms.Form
        $form.Text = (S 'dlgTitle')
        $form.Size = New-Object System.Drawing.Size(570, 260)
        $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
        $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
        $form.MaximizeBox = $false
        $form.MinimizeBox = $false
        $form.TopMost = $true
        $form.BackColor = [System.Drawing.Color]::FromArgb(18, 22, 31)
        $form.ForeColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
        $fontName = if ($script:uiLang -eq 'en') { 'Segoe UI' } else { 'Malgun Gothic' }
        $form.Font = New-Object System.Drawing.Font($fontName, 9.2)

        $lblDesc = New-Object System.Windows.Forms.Label
        $lblDesc.Location = New-Object System.Drawing.Point(16, 14)
        $lblDesc.Size = New-Object System.Drawing.Size(524, 44)
        $lblDesc.ForeColor = [System.Drawing.Color]::FromArgb(203, 213, 225)
        $lblDesc.Text = if ($isInitialPrompt) { (S 'dlgDescInit') } else { (S 'dlgDescEdit') }
        $form.Controls.Add($lblDesc)

        $lblEx = New-Object System.Windows.Forms.Label
        $lblEx.Location = New-Object System.Drawing.Point(16, 62)
        $lblEx.Size = New-Object System.Drawing.Size(524, 20)
        $lblEx.ForeColor = [System.Drawing.Color]::FromArgb(245, 196, 81)
        $lblEx.Text = (S 'dlgExample')
        $form.Controls.Add($lblEx)

        $txtPath = New-Object System.Windows.Forms.TextBox
        $txtPath.Location = New-Object System.Drawing.Point(16, 86)
        $txtPath.Size = New-Object System.Drawing.Size(522, 26)
        $txtPath.BackColor = [System.Drawing.Color]::FromArgb(12, 15, 22)
        $txtPath.ForeColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
        $txtPath.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
        $txtPath.Text = if ($script:activeLogPath) { $script:activeLogPath } elseif ($script:customLogPath) { $script:customLogPath } else { (S 'dlgDefaultPath') }
        $form.Controls.Add($txtPath)

        $lblStatus = New-Object System.Windows.Forms.Label
        $lblStatus.Location = New-Object System.Drawing.Point(16, 152)
        $lblStatus.Size = New-Object System.Drawing.Size(524, 20)
        $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(148, 163, 184)
        $lblStatus.Text = if ($script:logActive) { (S 'dlgStatusOk') + $script:activeLogPath } else { (S 'dlgStatusMiss') }
        $form.Controls.Add($lblStatus)

        $btnFile = New-Object System.Windows.Forms.Button
        $btnFile.Text = (S 'dlgBtnFile')
        $btnFile.Location = New-Object System.Drawing.Point(16, 118)
        $btnFile.Size = New-Object System.Drawing.Size(108, 27)
        $btnFile.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btnFile.BackColor = [System.Drawing.Color]::FromArgb(28, 36, 52)
        $btnFile.ForeColor = [System.Drawing.Color]::White
        $btnFile.Add_Click({
            $ofd = New-Object System.Windows.Forms.OpenFileDialog
            $ofd.Title = (S 'ofdTitle')
            $ofd.Filter = 'PoE2 Log (Client.txt;KakaoClient.txt)|Client.txt;KakaoClient.txt|Text (*.txt)|*.txt|All (*.*)|*.*'
            try {
                $curDir = Split-Path -Parent $txtPath.Text
                if ($curDir -and (Test-Path -LiteralPath $curDir)) { $ofd.InitialDirectory = $curDir }
            } catch {}
            if ($ofd.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
                $txtPath.Text = $ofd.FileName
            }
            $ofd.Dispose()
        })
        $form.Controls.Add($btnFile)

        $btnFolder = New-Object System.Windows.Forms.Button
        $btnFolder.Text = (S 'dlgBtnFolder')
        $btnFolder.Location = New-Object System.Drawing.Point(130, 118)
        $btnFolder.Size = New-Object System.Drawing.Size(112, 27)
        $btnFolder.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btnFolder.BackColor = [System.Drawing.Color]::FromArgb(28, 36, 52)
        $btnFolder.ForeColor = [System.Drawing.Color]::White
        $btnFolder.Add_Click({
            $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
            $fbd.Description = (S 'fbdDesc')
            if ($fbd.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
                $res = Resolve-PoE2LogPath $fbd.SelectedPath
                if ($res) {
                    $txtPath.Text = $res
                    $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(52, 211, 153)
                    $lblStatus.Text = (S 'dlgFoundFolder') + $res
                } else {
                    $txtPath.Text = $fbd.SelectedPath
                    $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(248, 113, 113)
                    $lblStatus.Text = (S 'dlgMissFolder')
                }
            }
            $fbd.Dispose()
        })
        $form.Controls.Add($btnFolder)

        $btnAuto = New-Object System.Windows.Forms.Button
        $btnAuto.Text = (S 'dlgBtnAuto')
        $btnAuto.Location = New-Object System.Drawing.Point(248, 118)
        $btnAuto.Size = New-Object System.Drawing.Size(98, 27)
        $btnAuto.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btnAuto.BackColor = [System.Drawing.Color]::FromArgb(28, 36, 52)
        $btnAuto.ForeColor = [System.Drawing.Color]::FromArgb(186, 230, 253)
        $btnAuto.Add_Click({
            $oldCustom = $script:customLogPath
            $script:customLogPath = ''
            $foundAuto = Find-PoE2LogFile
            $script:customLogPath = $oldCustom
            if ($foundAuto) {
                $txtPath.Text = $foundAuto
                $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(52, 211, 153)
                $lblStatus.Text = (S 'dlgAutoOk') + $foundAuto
            } else {
                $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(251, 191, 36)
                $lblStatus.Text = (S 'dlgAutoMiss')
            }
        })
        $form.Controls.Add($btnAuto)

        $btnSave = New-Object System.Windows.Forms.Button
        $btnSave.Text = (S 'dlgBtnSave')
        $btnSave.Location = New-Object System.Drawing.Point(282, 180)
        $btnSave.Size = New-Object System.Drawing.Size(124, 30)
        $btnSave.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btnSave.BackColor = [System.Drawing.Color]::FromArgb(20, 72, 54)
        $btnSave.ForeColor = [System.Drawing.Color]::FromArgb(209, 250, 229)
        $btnSave.Add_Click({
            $res = Resolve-PoE2LogPath $txtPath.Text
            if (-not $res) {
                $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(248, 113, 113)
                $lblStatus.Text = (S 'dlgInvalid')
                return
            }
            $script:customLogPath = $res
            $script:promptedMissing = $true
            Save-SyncConfig
            Attach-PoE2LogFile $res $true
            Update-TrayText
            $form.DialogResult = [System.Windows.Forms.DialogResult]::OK
            $form.Close()
        })
        $form.Controls.Add($btnSave)

        $btnCancel = New-Object System.Windows.Forms.Button
        $btnCancel.Text = if ($isInitialPrompt) { (S 'dlgBtnSkip') } else { (S 'dlgBtnClose') }
        $btnCancel.Location = New-Object System.Drawing.Point(404, 180)
        $btnCancel.Size = New-Object System.Drawing.Size(124, 30)
        $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btnCancel.BackColor = [System.Drawing.Color]::FromArgb(35, 42, 56)
        $btnCancel.ForeColor = [System.Drawing.Color]::FromArgb(203, 213, 225)
        $btnCancel.Add_Click({
            if ($isInitialPrompt) {
                $script:promptedMissing = $true
                Save-SyncConfig
            }
            $form.Close()
        })
        $form.Controls.Add($btnCancel)

        $form.AcceptButton = $btnSave
        $form.CancelButton = $btnCancel
        [void]$form.ShowDialog()
        $form.Dispose()
    } finally {
        $script:dialogOpen = $false
    }
}

# 초기 설정 로드 및 1순위 로그 파일 자동 탐색·연결 후 브라우저 실행
Load-SyncConfig
$initialLog = Find-PoE2LogFile
if ($initialLog) {
    Attach-PoE2LogFile $initialLog $true
}
$script:startTime = Get-Date
Start-Process -FilePath $browserExe -ArgumentList $browserArgs -WindowStyle Normal | Out-Null

# 트레이 아이콘 생성
$bmp = New-Object System.Drawing.Bitmap(16, 16)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::Transparent)
$brushBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 21, 26, 36))
$penGold = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 251, 191, 36), 2)
$brushCore = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 251, 191, 36))
$g.FillEllipse($brushBg, 1, 1, 14, 14)
$g.DrawEllipse($penGold, 1.5, 1.5, 13, 13)
$g.FillEllipse($brushCore, 5, 5, 6, 6)
$g.Dispose()
$brushBg.Dispose(); $penGold.Dispose(); $brushCore.Dispose()
$trayIconObj = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())

$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Icon = $trayIconObj
$tray.Visible = $true

function Apply-TrayLanguage {
    if ($script:miHeader)   { $script:miHeader.Text   = (S 'miHeader') }
    if ($script:miAuto)     { $script:miAuto.Text     = (S 'miAuto') }
    if ($script:miLocked)   { $script:miLocked.Text   = (S 'miLocked') }
    if ($script:miAltTab)   { $script:miAltTab.Text   = (S 'miAltTab') }
    if ($script:miAutoSync) { $script:miAutoSync.Text = (S 'miAutoSync') }
    if ($script:miModeA)    { $script:miModeA.Text    = (S 'miModeA') }
    if ($script:miModeB)    { $script:miModeB.Text    = (S 'miModeB') }
    if ($script:miLogPath)  { $script:miLogPath.Text  = (S 'miLogPath') }
    if ($script:miResetPos) { $script:miResetPos.Text = (S 'miResetPos') }
    if ($script:miHide)     { $script:miHide.Text     = (S 'miHide') }
    if ($script:miExit)     { $script:miExit.Text     = (S 'miExit') }
    Update-TrayText
}

function Update-TrayText {
    $modeLabel = if ($script:behaviorMode -eq 'locked') { (S 'modeLocked') } else { (S 'modeAuto') }
    $syncLabel = if (-not $script:autoSyncEnabled) { (S 'syncOff') } elseif ($script:logActive) { "$(S 'syncLog')($($script:completeMode))" } else { "OCR($($script:completeMode))" }
    $tt = "$(S 'trayPrefix') ($($script:currentOpacity)% · $modeLabel · $syncLabel)"
    if ($tt.Length -gt 63) { $tt = $tt.Substring(0, 63) }
    $tray.Text = $tt
    if ($script:miAuto)     { $script:miAuto.Checked     = ($script:behaviorMode -ne 'locked') }
    if ($script:miLocked)   { $script:miLocked.Checked   = ($script:behaviorMode -eq 'locked') }
    if ($script:miAltTab)   { $script:miAltTab.Checked   = $script:altTabHideEnabled }
    if ($script:miAutoSync) { $script:miAutoSync.Checked = $script:autoSyncEnabled }
    if ($script:miModeA)    { $script:miModeA.Checked    = ($script:completeMode -eq 'A') }
    if ($script:miModeB)    { $script:miModeB.Checked    = ($script:completeMode -eq 'B') }
}

function Apply-StyleCached([IntPtr]$hwnd, [int]$op, [bool]$ct, [bool]$top, [bool]$ck) {
    $key = "$hwnd|$op|$ct|$top|$ck"
    if ($key -ne $script:lastStyleKey) {
        $script:lastStyleKey = $key
        [Poe2OverlayWin32]::ApplyWindowStyle($hwnd, $op, $ct, $top, $ck)
    }
}

function Apply-DwmCached([IntPtr]$hwnd, [bool]$disableFrame) {
    $key = "$hwnd|$disableFrame"
    if ($key -ne $script:lastDwmKey) {
        $script:lastDwmKey = $key
        [Poe2OverlayWin32]::SetDwmFrameDisabled($hwnd, $disableFrame)
    }
}

function Apply-ClipCached([IntPtr]$hwnd, [bool]$clipped, [int]$l, [int]$t, [int]$r, [int]$b) {
    $key = if ($clipped) { "$hwnd|C|$l,$t,$r,$b" } else { "$hwnd|F" }
    if ($key -ne $script:lastRgnKey) {
        $script:lastRgnKey = $key
        if ($clipped) {
            [Poe2OverlayWin32]::ApplyClipRect($hwnd, $l, $t, $r, $b)
        } else {
            [Poe2OverlayWin32]::ClearClip($hwnd)
        }
    }
}

function Flush-PendingShow([IntPtr]$hwnd, [bool]$keepTopmost) {
    if ($script:pendingShowNA) {
        $script:pendingShowNA = $false
        if ($hwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($hwnd)) {
            [Poe2OverlayWin32]::ShowWindow($hwnd, [Poe2OverlayWin32]::SW_SHOWNA) | Out-Null
            if ($keepTopmost) {
                [Poe2OverlayWin32]::SetWindowPos($hwnd, [Poe2OverlayWin32]::HWND_TOPMOST, 0, 0, 0, 0, [Poe2OverlayWin32]::SWP_NOMOVE -bor [Poe2OverlayWin32]::SWP_NOSIZE -bor [Poe2OverlayWin32]::SWP_NOACTIVATE) | Out-Null
            }
        }
    }
}

function Set-BehaviorMode([string]$newMode, [bool]$notify) {
    $script:behaviorMode = $newMode
    $script:hoverStartTick = 0
    $script:leaveStartTick = 0
    if ($newMode -eq 'locked') {
        $script:uiRevealed = $false
    }
    Update-TrayText
    if ($notify) {
        switch ($newMode) {
            'auto'   { $tray.ShowBalloonTip(1600, (S 'tipAutoTitle'), (S 'tipAutoBody'), [System.Windows.Forms.ToolTipIcon]::Info) }
            'locked' { $tray.ShowBalloonTip(1600, (S 'tipLockTitle'), (S 'tipLockBody'), [System.Windows.Forms.ToolTipIcon]::Info) }
        }
    }
}

function Toggle-Visibility {
    if ($script:targetHwnd -eq [IntPtr]::Zero -or -not [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) { return }

    # 알트탭 자동 숨김 상태에서 수동으로 열면 잠깐 열람 유지 (PoE2 복귀 시 자동 해제)
    if ($script:autoHiddenByAltTab) {
        $script:autoHiddenByAltTab = $false
        $script:altTabManualPeek = $true
        $script:altTabAwaySince = 0
        $script:isHidden = $false
        $script:pendingShowNA = $false
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
        [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_SHOWNA) | Out-Null
        return
    }

    # 알트탭 수동 열람 중 다시 Ctrl+Alt+H로 닫으면 자동 숨김 대기 상태로 복귀 (PoE2 복귀 시 자동 표시)
    if ($script:altTabManualPeek -and $script:altTabHideEnabled) {
        $fgNow = [Poe2OverlayWin32]::GetForegroundWindow()
        $gameNow = [Poe2OverlayWin32]::FindGameWindow($true)
        if ($gameNow -ne [IntPtr]::Zero -and (-not [Poe2OverlayWin32]::IsPoE2Window($fgNow))) {
            $script:altTabManualPeek = $false
            $script:autoHiddenByAltTab = $true
            $script:altTabAwaySince = 0
            $script:pendingShowNA = $false
            [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_HIDE) | Out-Null
            return
        }
    }

    $script:isHidden = -not $script:isHidden
    if ($script:isHidden) {
        $script:altTabManualPeek = $false
        $script:pendingShowNA = $false
        [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_HIDE) | Out-Null
    } else {
        $script:pendingShowNA = $false
        [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_SHOWNA) | Out-Null
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
    }
}

# 트레이 우클릭 메뉴
$menu = New-Object System.Windows.Forms.ContextMenuStrip

$script:miHeader = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miHeader'))
$script:miHeader.Enabled = $false
$menu.Items.Add($script:miHeader) | Out-Null
$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$script:miAuto = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miAuto'))
$script:miAuto.Add_Click({ Set-BehaviorMode 'auto' $false })
$menu.Items.Add($script:miAuto) | Out-Null

$script:miLocked = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miLocked'))
$script:miLocked.Add_Click({ Set-BehaviorMode 'locked' $false })
$menu.Items.Add($script:miLocked) | Out-Null


$script:miAltTab = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miAltTab'))
$script:miAltTab.Add_Click({
    $script:altTabHideEnabled = -not $script:altTabHideEnabled
    $script:altTabAwaySince = 0
    $script:altTabManualPeek = $false
    if ((-not $script:altTabHideEnabled) -and $script:autoHiddenByAltTab) {
        $script:autoHiddenByAltTab = $false
        $script:pendingShowNA = $true
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
        if ($script:targetHwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($script:targetHwnd) -and (-not $script:isHidden)) {
            [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_SHOWNA) | Out-Null
            $script:pendingShowNA = $false
        }
    }
    Save-SyncConfig
    Update-TrayText
})
$menu.Items.Add($script:miAltTab) | Out-Null

$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$script:miAutoSync = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miAutoSync'))
$script:miAutoSync.Add_Click({
    $script:autoSyncEnabled = -not $script:autoSyncEnabled
    $script:trayCmdSeq++
    Save-SyncConfig
    Service-SyncTcpRequests
    Update-TrayText
})
$menu.Items.Add($script:miAutoSync) | Out-Null

$script:miModeA = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miModeA'))
$script:miModeA.Add_Click({
    $script:completeMode = 'A'
    $script:trayCmdSeq++
    Save-SyncConfig
    Service-SyncTcpRequests
    Update-TrayText
})
$menu.Items.Add($script:miModeA) | Out-Null

$script:miModeB = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miModeB'))
$script:miModeB.Add_Click({
    $script:completeMode = 'B'
    $script:trayCmdSeq++
    Save-SyncConfig
    Service-SyncTcpRequests
    Update-TrayText
})
$menu.Items.Add($script:miModeB) | Out-Null

$script:miLogPath = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miLogPath'))
$script:miLogPath.Add_Click({
    Show-LogPathDialog $false
})
$menu.Items.Add($script:miLogPath) | Out-Null

$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$script:miResetPos = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miResetPos'))
$script:miResetPos.Add_Click({
    if ($script:targetHwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
        $script:isHidden = $false
        $script:autoHiddenByAltTab = $false
        $script:altTabManualPeek = $false
        $script:altTabAwaySince = 0
        $script:pendingShowNA = $false
        [Poe2OverlayWin32]::ForceShowAndPosition($script:targetHwnd, $defaultPhysX, $defaultPhysY, $defaultPhysW, $defaultPhysH)
        Save-WindowBounds $defaultPhysX $defaultPhysY $defaultPhysW $defaultPhysH
        $script:savedBoundsKey = "$defaultPhysX,$defaultPhysY,$defaultPhysW,$defaultPhysH"
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
    }
})
$menu.Items.Add($script:miResetPos) | Out-Null

$script:miHide = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miHide'))
$script:miHide.Add_Click({ Toggle-Visibility })
$menu.Items.Add($script:miHide) | Out-Null

$script:miExit = New-Object System.Windows.Forms.ToolStripMenuItem((S 'miExit'))
$script:miExit.Add_Click({ [System.Windows.Forms.Application]::ExitThread() })
$menu.Items.Add($script:miExit) | Out-Null

$tray.ContextMenuStrip = $menu
$tray.Add_DoubleClick({ Toggle-Visibility })
Apply-TrayLanguage

# 전역 단축키 등록 (Ctrl + Alt + ↑ / ↓ / T / H)
$hotkeySink = New-Object Poe2HotkeySink
$MOD_CTRL_ALT = [uint32](0x0001 -bor 0x0002 -bor 0x4000) # ALT | CTRL | NOREPEAT
[Poe2OverlayWin32]::RegisterHotKey($hotkeySink.Handle, 1, $MOD_CTRL_ALT, 0x26) | Out-Null # Up
[Poe2OverlayWin32]::RegisterHotKey($hotkeySink.Handle, 2, $MOD_CTRL_ALT, 0x28) | Out-Null # Down
[Poe2OverlayWin32]::RegisterHotKey($hotkeySink.Handle, 3, $MOD_CTRL_ALT, 0x54) | Out-Null # T
[Poe2OverlayWin32]::RegisterHotKey($hotkeySink.Handle, 4, $MOD_CTRL_ALT, 0x48) | Out-Null # H

$hotkeySink.add_HotkeyPressed({
    param($id)
    switch ($id) {
        1 {
            $script:currentOpacity = [Math]::Min(100, $script:currentOpacity + 10)
            Update-TrayText
        }
        2 {
            $script:currentOpacity = [Math]::Max(25, $script:currentOpacity - 10)
            Update-TrayText
        }
        3 {
            if ($script:behaviorMode -eq 'locked') {
                Set-BehaviorMode 'auto' $true
            } else {
                Set-BehaviorMode 'locked' $true
            }
        }
        4 { Toggle-Visibility }
    }
})

function Parse-TitleMeta([string]$title) {
    if ($title -eq $script:lastTitleStr) { return }
    $script:lastTitleStr = $title

    if ($title -match '\[OP:(\d+)\]') {
        $parsedOp = [int]$Matches[1]
        if ($parsedOp -ne $script:lastTitleOp) {
            $script:lastTitleOp = $parsedOp
            $script:currentOpacity = [Math]::Max(25, [Math]::Min(100, $parsedOp))
            Update-TrayText
        }
    }
    if ($title -match '\[IW:(\d+)\]') { $script:metaIW = [int]$Matches[1] }
    if ($title -match '\[IH:(\d+)\]') { $script:metaIH = [int]$Matches[1] }
    if ($title -match '\[BT:(\d+)\]') { $script:metaBT = [int]$Matches[1] }
    if ($title -match '\[CT:(\d+)\]') { $script:metaCT = [int]$Matches[1] }
    if ($title -match '\[BB:(\d+)\]') { $script:metaBB = [int]$Matches[1] }
    if ($title -match '\[CB:(\d+)\]') { $script:metaCB = [int]$Matches[1] }
    if ($title -match '\[M:([A-Z])\]') { $script:metaM = $Matches[1] }
    if ($title -match '\[BU:(\d)\]') { $script:metaBU = [int]$Matches[1] }
    if ($title -match '\[LK:(\d)\]') { $script:metaLK = [int]$Matches[1] }
    if ($title -match '\[CH:(\d+)\]') { $script:metaCH = [int]$Matches[1] } else { $script:metaCH = 0 }
    if ($title -match '\[MR:(\d+),(\d+)\]') { $script:metaMT = [int]$Matches[1]; $script:metaMB = [int]$Matches[2] } else { $script:metaMT = 0; $script:metaMB = 0 }
    if ($title -match '\[FIT:(\d+),(\d+),(\d+)\]') {
        $script:pendingFitW = [int]$Matches[1]
        $script:pendingFitCH = [int]$Matches[2]
        $script:pendingFitNonce = [int]$Matches[3]
    }
    if ($title -match '\[AS:(\d)\]') {
        $parsedASInt = [int]$Matches[1]
        if ($parsedASInt -ne $script:lastTitleAS) {
            $script:lastTitleAS = $parsedASInt
            $parsedAS = ($parsedASInt -eq 1)
            if ($parsedAS -ne $script:autoSyncEnabled) {
                $script:autoSyncEnabled = $parsedAS
                Save-SyncConfig
                Service-SyncTcpRequests
                Update-TrayText
            }
        }
    }
    if ($title -match '\[CM:([AB])\]') {
        $parsedCM = $Matches[1]
        if ($parsedCM -ne $script:lastTitleCM) {
            $script:lastTitleCM = $parsedCM
            if ($parsedCM -ne $script:completeMode) {
                $script:completeMode = $parsedCM
                Save-SyncConfig
                Service-SyncTcpRequests
                Update-TrayText
            }
        }
    }
    if ($title -match '\[LP:(\d+)\]') {
        $script:pendingLpNonce = [int]$Matches[1]
    }
    if ($title -match '\[LG:([KE])\]') {
        $parsedLG = $Matches[1]
        if ($parsedLG -ne $script:lastTitleLG) {
            $script:lastTitleLG = $parsedLG
            $nextUiLang = if ($parsedLG -eq 'E') { 'en' } else { 'kr' }
            if ($nextUiLang -ne $script:uiLang) {
                $script:uiLang = $nextUiLang
                Apply-TrayLanguage
            }
        }
    }
}

# =============================================================================
# 35ms 메인 루프: 첫 실행 즉시 표시 -> 동기화 팝업 차단 -> 알트탭 자동 숨김 -> B방식 호버 & 클리핑
# =============================================================================
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 35
$timer.Add_Tick({
    Service-SyncTcpRequests
    if ($script:isHidden) {
        if ($script:targetHwnd -ne [IntPtr]::Zero -and -not [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
            [System.Windows.Forms.Application]::ExitThread()
        }
        return
    }

    # POE2_FIX_NO_HIJACK: Never re-search or hijack normal browser windows after overlay closes
    $hwnd = $script:targetHwnd
    if ($hwnd -eq [IntPtr]::Zero -or -not [Poe2OverlayWin32]::IsWindow($hwnd)) {
        if ($script:everFound) {
            [System.Windows.Forms.Application]::ExitThread()
            return
        }
        if ($script:syncPort -gt 0) {
            $hwnd = [Poe2OverlayWin32]::FindOverlayWindow("[PT:$($script:syncPort)]")
        }
        if ($hwnd -eq [IntPtr]::Zero -and $script:syncPort -eq 0) {
            $hwnd = [Poe2OverlayWin32]::FindOverlayWindow('[OP:')
        }
    }

    if ($hwnd -eq [IntPtr]::Zero) {
        if ($script:everFound) {
            $script:lostTicks++
            if ($script:lostTicks -ge 40) {
                [System.Windows.Forms.Application]::ExitThread()
            }
        } elseif (((Get-Date) - $script:startTime).TotalSeconds -gt 35) {
            [System.Windows.Forms.MessageBox]::Show(
                (S 'winNotFound'),
                (S 'appTitle'),
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
            [System.Windows.Forms.Application]::ExitThread()
        }
        return
    }

    $nowTick = $script:sw.ElapsedMilliseconds
    $isNew = ($hwnd -ne $script:targetHwnd)
    $script:targetHwnd = $hwnd
    $script:everFound = $true
    $script:lostTicks = 0

    if ($isNew) {
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
        $script:uiRevealed = $true
        $script:introGraceUntil = $nowTick + 2200
        $script:startupFixUntil = $nowTick + 1000
        $script:syncGuardUntil  = $nowTick + 15000
        # 실행 직후 최소화/숨김/화면밖 상태를 강제 복원하여 주 모니터 우측에 즉시 표시
        [Poe2OverlayWin32]::ForceShowAndPosition($hwnd, $physX, $physY, $physW, $physH)
        $syncTip = if ($script:logActive) {
            (S 'tipRunLog') -f ([System.IO.Path]::GetFileName($script:activeLogPath)), $script:completeMode
        } else {
            (S 'tipRunOcr')
        }
        $tray.ShowBalloonTip(
            2600,
            (S 'tipRunTitle'),
            $syncTip,
            [System.Windows.Forms.ToolTipIcon]::Info
        )
    } elseif ($nowTick -lt $script:startupFixUntil) {
        # Chromium이 로드 직후 자체 저장 위치/최소화 상태를 덮어쓰려 하면 1초 내 재교정
        if ([Poe2OverlayWin32]::IsIconic($hwnd) -or ((-not $script:autoHiddenByAltTab) -and (-not [Poe2OverlayWin32]::IsWindowVisible($hwnd)))) {
            [Poe2OverlayWin32]::ForceShowAndPosition($hwnd, $physX, $physY, $physW, $physH)
        }
    }

    # 실행 초기 15초간 동일 격리 프로세스에서 뜨는 동기화·로그인 팝업 자동 정리
    if ($nowTick -lt $script:syncGuardUntil -and ($nowTick - $script:lastPopupChk) -ge 250) {
        $script:lastPopupChk = $nowTick
        [Poe2OverlayWin32]::DismissBrowserSyncPopups($hwnd)
    }

    if ([Poe2OverlayWin32]::IsIconic($hwnd)) { return }
    if ((-not $script:autoHiddenByAltTab) -and (-not $script:pendingShowNA) -and (-not [Poe2OverlayWin32]::IsWindowVisible($hwnd))) { return }

    if ($script:dialogOpen) { return }

    $title = [Poe2OverlayWin32]::ReadTitle($hwnd)
    Parse-TitleMeta $title

    # HTML [본문조작] -> [로그경로] 버튼 클릭 시 경로 입력 창 열기
    if ($script:pendingLpNonce -gt $script:lastLpNonce) {
        $script:lastLpNonce = $script:pendingLpNonce
        Show-LogPathDialog $false
        return
    }

    # 첫 실행 시 로그 파일을 자동 감지하지 못한 경우 1회 경로 입력 창 안내
    if ((-not $script:logActive) -and (-not $script:promptedMissing) -and $nowTick -ge ($script:startupFixUntil + 800)) {
        $script:promptedMissing = $true
        Save-SyncConfig
        Show-LogPathDialog $true
        return
    }

    # 하이브리드 자동 구역 연동: 1순위 로그(350ms · 알트탭 중에도 유지) / 2순위 우측 상단 OCR(2000ms · PoE2 활성 시만)
    if ($script:autoSyncEnabled) {
        if ($script:logActive) {
            if (($nowTick - $script:lastLogPollTick) -ge 350) {
                $script:lastLogPollTick = $nowTick
                Poll-PoE2Log
            }
        } else {
            # 10초마다 로그 파일 재탐색 (나중에 게임을 켰을 때 자동 연결)
            if (($nowTick - $script:lastRedetectTick) -ge 10000) {
                $script:lastRedetectTick = $nowTick
                $reFound = Find-PoE2LogFile
                if ($reFound) {
                    Attach-PoE2LogFile $reFound $true
                    Update-TrayText
                }
            }
            if ((-not $script:logActive) -and (-not $script:autoHiddenByAltTab) -and ($nowTick - $script:lastOcrPollTick) -ge 2000) {
                $script:lastOcrPollTick = $nowTick
                Poll-TopRightOcr $hwnd
            }
        }
    }

    # =========================================================================
    # 알트탭 자동 숨김 / 무포커스 복원 (PoE2가 실행 중일 때만 동작 · 캐시 최적화)
    # =========================================================================
    if ($script:altTabHideEnabled) {
        $fgHwnd = [Poe2OverlayWin32]::GetForegroundWindow()
        $isGameFg = [Poe2OverlayWin32]::IsPoE2Window($fgHwnd)
        if ($isGameFg) {
            $script:cachedGameHwnd = $fgHwnd
        } elseif ($script:cachedGameHwnd -ne [IntPtr]::Zero -and (-not [Poe2OverlayWin32]::IsWindow($script:cachedGameHwnd))) {
            $script:cachedGameHwnd = [IntPtr]::Zero
        }
        if ($script:cachedGameHwnd -eq [IntPtr]::Zero -and ($nowTick - $script:lastGameScanTick) -ge 500) {
            $script:lastGameScanTick = $nowTick
            $script:cachedGameHwnd = [Poe2OverlayWin32]::FindGameWindow($true)
        }
        $gameRunning = ($script:cachedGameHwnd -ne [IntPtr]::Zero)

        if (-not $gameRunning) {
            # PoE2 미실행(실행 전 준비 또는 게임 종료) 시 오버레이 유지·복원
            $script:altTabAwaySince = 0
            $script:altTabManualPeek = $false
            if ($script:autoHiddenByAltTab) {
                $script:autoHiddenByAltTab = $false
                $script:lastStyleKey = ''
                $script:lastRgnKey = ''
                $script:lastDwmKey = ''
                $script:pendingShowNA = $true
            }
        } else {
            $isSelfFg = [Poe2OverlayWin32]::IsSameProcess($fgHwnd, $hwnd) -or ([Poe2OverlayWin32]::GetProcessId($fgHwnd) -eq $script:selfPid)
            $inLaunchGrace = ($nowTick -lt $script:introGraceUntil)
            $skipAltTabHide = ($script:metaM -eq 'F') -or $script:dialogOpen -or $menu.Visible -or $script:altTabManualPeek -or $inLaunchGrace

            if ($isGameFg) {
                $script:altTabAwaySince = 0
                $script:altTabManualPeek = $false
                if ($script:autoHiddenByAltTab) {
                    $script:autoHiddenByAltTab = $false
                    $script:uiRevealed = $false
                    $script:hoverStartTick = 0
                    $script:leaveStartTick = 0
                    $script:lastStyleKey = ''
                    $script:lastRgnKey = ''
                    $script:lastDwmKey = ''
                    # DWM·클리핑·스타일을 먼저 적용한 뒤 SW_SHOWNA로 표시해 1프레임 깜빡임 제거
                    $script:pendingShowNA = $true
                }
            } elseif ($isSelfFg -or $skipAltTabHide) {
                $script:altTabAwaySince = 0
            } else {
                if (-not $script:autoHiddenByAltTab) {
                    if ($script:altTabAwaySince -eq 0) {
                        $script:altTabAwaySince = $nowTick
                    } elseif (($nowTick - $script:altTabAwaySince) -ge $ALTTAB_DEBOUNCE_MS) {
                        $script:autoHiddenByAltTab = $true
                        $script:altTabAwaySince = 0
                        $script:pendingShowNA = $false
                        $script:hoverStartTick = 0
                        $script:leaveStartTick = 0
                        $script:wasInteracting = $false
                        [Poe2OverlayWin32]::ShowWindow($hwnd, [Poe2OverlayWin32]::SW_HIDE) | Out-Null
                        return
                    }
                } else {
                    return
                }
            }
        }
    } elseif ($script:autoHiddenByAltTab) {
        $script:autoHiddenByAltTab = $false
        $script:altTabManualPeek = $false
        $script:altTabAwaySince = 0
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
        $script:pendingShowNA = $true
    }

    # 1) 전체 보기 모드(M:F): 일반 창 복원
    if ($script:metaM -eq 'F') {
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        Apply-StyleCached $hwnd 100 $false $false $false
        Flush-PendingShow $hwnd $false
        return
    }

    # 2) 접기 미니 바 모드(M:C): 클릭 즉시 펼칠 수 있도록 유지
    if ($script:metaM -eq 'C') {
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        Apply-StyleCached $hwnd $script:currentOpacity $false $true $false
        Flush-PendingShow $hwnd $true
        return
    }

    # 3) 일반 오버레이 모드(M:A): 물리 픽셀 좌표 계산 (좌/우 클래식 테두리 완전 제외)
    $winRect = New-Object Win32Rect
    if (-not [Poe2OverlayWin32]::GetWindowRect($hwnd, [ref]$winRect)) {
        Flush-PendingShow $hwnd $true
        return
    }
    $winW = $winRect.Right - $winRect.Left
    $winH = $winRect.Bottom - $winRect.Top
    if ($winW -lt 80 -or $winH -lt 80) {
        Flush-PendingShow $hwnd $true
        return
    }

    $winDpiScale = [Poe2OverlayWin32]::GetWindowDpiScale($hwnd, $dpiScale)
    $extRect = [Poe2OverlayWin32]::GetVisibleBounds($hwnd, $winRect)
    $cliRect = [Poe2OverlayWin32]::GetClientScreenRect($hwnd, $extRect)

    # 배율 연동 너비 조절 및 1클릭 높이 자동 맞춤([FIT:wCss,clientHCss,nonce]) 처리
    # POE2_STEP2_HELPER_AUTOFIT / POE2_STEP2_5_NO_CLIP_FIT: Exact viewport overhead + zero-clip auto height
    if ((-not $script:pendingShowNA) -and (-not [Poe2OverlayWin32]::IsLeftButtonDown())) {
        $maxOverhead = [int][Math]::Round(140 * $winDpiScale)
        $overheadH = if ($script:metaIH -gt 40 -and $winH -gt $script:metaIH -and ($winH - $script:metaIH) -le $maxOverhead) {
            $winH - $script:metaIH
        } else {
            [int][Math]::Round(42 * $winDpiScale)
        }

        $hasExplicitFit = ($script:pendingFitNonce -gt $script:lastFitNonce -and $script:pendingFitCH -ge 200)
        $needFloorExpand = $false
        if ((-not $hasExplicitFit) -and $script:metaCH -ge 200 -and (-not [Poe2OverlayWin32]::IsZoomed($hwnd))) {
            $curScrChk = [System.Windows.Forms.Screen]::FromHandle($hwnd).WorkingArea
            $minHChk = [int][Math]::Round(240 * $winDpiScale)
            $maxHChk = [Math]::Max($minHChk, $curScrChk.Height - [int][Math]::Round(16 * $winDpiScale))
            $floorNeedH = [Math]::Max($minHChk, [Math]::Min($maxHChk, [int][Math]::Ceiling($script:metaCH * $winDpiScale) + $overheadH))
            if ($winH -lt ($floorNeedH - 2)) {
                $needFloorExpand = $true
            }
        }

        if ($hasExplicitFit -or $needFloorExpand) {
            $curScr = [System.Windows.Forms.Screen]::FromHandle($hwnd).WorkingArea
            $targetW = $winW
            $reqClientCss = $script:metaCH

            if ($hasExplicitFit) {
                $script:lastFitNonce = $script:pendingFitNonce
                $reqClientCss = [Math]::Max($script:pendingFitCH, $script:metaCH)
                if ($script:pendingFitW -gt 0) {
                    $minW = [int][Math]::Round(300 * $winDpiScale)
                    $maxW = [int][Math]::Round(640 * $winDpiScale)
                    $targetW = [Math]::Max($minW, [Math]::Min($maxW, [int][Math]::Round($script:pendingFitW * $winDpiScale)))
                }
            }

            $minH = [int][Math]::Round(240 * $winDpiScale)
            $maxH = [Math]::Max($minH, $curScr.Height - [int][Math]::Round(16 * $winDpiScale))
            $desiredH = [int][Math]::Ceiling($reqClientCss * $winDpiScale) + $overheadH
            $targetH = [Math]::Max($minH, [Math]::Min($maxH, $desiredH))

            $centerX = $winRect.Left + [int]($winW / 2)
            if ($centerX -gt ($curScr.Left + [int]($curScr.Width / 2))) {
                $newX = $winRect.Right - $targetW
            } else {
                $newX = $winRect.Left
            }
            $newY = $winRect.Top
            $newX = [Math]::Max($curScr.Left, [Math]::Min($curScr.Right - $targetW, $newX))
            $newY = [Math]::Max($curScr.Top, [Math]::Min($curScr.Bottom - $targetH, $newY))

            if ([Math]::Abs($winW - $targetW) -gt 2 -or [Math]::Abs($winH - $targetH) -gt 2 -or $newX -ne $winRect.Left -or $newY -ne $winRect.Top) {
                [Poe2OverlayWin32]::SetWindowPos($hwnd, [Poe2OverlayWin32]::HWND_TOPMOST, $newX, $newY, $targetW, $targetH, [Poe2OverlayWin32]::SWP_NOACTIVATE -bor [Poe2OverlayWin32]::SWP_FRAMECHANGED) | Out-Null
                $script:lastRgnKey = ''
                Flush-PendingShow $hwnd $true
                return
            }
        }
    }

    $cliLeftRel   = [Math]::Max(0, $cliRect.Left - $winRect.Left)
    $cliTopRel    = [Math]::Max(0, $cliRect.Top - $winRect.Top)
    $cliRightRel  = [Math]::Min($winW, $cliRect.Right - $winRect.Left)
    $cliBottomRel = [Math]::Min($winH, $cliRect.Bottom - $winRect.Top)

    # 좌/우 비클라이언트 테두리(WS_THICKFRAME, ~6~8px) 정확히 계산해 완전히 잘라냄
    $sideInset = 0
    if ($script:metaIW -gt 50 -and $script:metaIW -lt $winW) {
        $sideInset = [int][Math]::Ceiling(($winW - $script:metaIW) / 2.0)
    }
    $minFrameInset = [int][Math]::Ceiling(8 * $dpiScale)
    $effectiveInset = [Math]::Max($cliLeftRel, $sideInset)
    if ($effectiveInset -lt 4) {
        $effectiveInset = $minFrameInset
    }

    # .cv-body 좌/우 6px 빈 여백(#010203) 안쪽으로 2px 여유 절단 -> 흰 테두리 0px 보장
    $visLeft   = $effectiveInset + 2
    $visRight  = [Math]::Max($visLeft + 40, [Math]::Min($cliRightRel, ($winW - $effectiveInset)) - 2)
    $visTop    = [Math]::Max(0, $extRect.Top - $winRect.Top)
    $visBottom = $cliBottomRel
    if ($visBottom -le ($visTop + 40)) {
        $visBottom = [Math]::Max($visTop + 40, $extRect.Bottom - $winRect.Top)
    }

    $vpTopRel = $visTop + 32
    if ($script:metaIH -gt 40 -and $script:metaIH -lt $visBottom) {
        $vpTopRel = $visBottom - $script:metaIH
    }

    $topBarH = if ($script:metaBT -gt 0) { $script:metaBT } else { 72 }
    $botBarH = if ($script:metaBB -gt 0) { $script:metaBB } else { 48 }

    $bodyTopRel = $vpTopRel + $topBarH
    $bodyBotRel = $visBottom - $botBarH

    # 상단 클리핑 시작선: .cv-opacity-bar 하단 경계 아래의 투명 여백(#010203) 안쪽으로 정확히 절단 -> 상단 검은 막대 0px 보장
    $minTopMargin = [int][Math]::Ceiling(7 * $dpiScale)
    if ($script:metaCT -gt $topBarH) {
        $clipTopRel = [Math]::Max($bodyTopRel + $minTopMargin, $vpTopRel + $script:metaCT)
    } else {
        $clipTopRel = $bodyTopRel + $minTopMargin
    }

    # 실제 본문 콘텐츠 하단까지 타이트하게 클리핑 (짧은 구역 하단 빈 공간까지 제거)
    $effectiveBotRel = $bodyBotRel - 2
    if ($script:metaCB -gt ($topBarH + 40)) {
        $contentBotRel = $vpTopRel + $script:metaCB
        if ($contentBotRel -lt $effectiveBotRel) {
            $effectiveBotRel = $contentBotRel
        }
    }

    $hasValidMeta = ($script:metaIW -gt 50 -and $script:metaIH -gt 40 -and $script:metaBT -gt 0)
    $canClip = $hasValidMeta -and (($effectiveBotRel - $clipTopRel) -ge 60)

    $fullL = $extRect.Left
    $fullT = $extRect.Top
    $fullR = $extRect.Right
    $fullB = $extRect.Bottom

    # Windows 11 외곽 리사이즈 테두리(보이지 않는 8~10px 그랩 영역) 포함
    $grabPad = [int][Math]::Ceiling(10 * $winDpiScale)
    $grabL = [Math]::Min($winRect.Left, $fullL - $grabPad)
    $grabT = [Math]::Min($winRect.Top,  $fullT - $grabPad)
    $grabR = [Math]::Max($winRect.Right, $fullR + $grabPad)
    $grabB = [Math]::Max($winRect.Bottom, $fullB + $grabPad)

    $bodyScrL = $winRect.Left + $visLeft
    $bodyScrT = $winRect.Top + $bodyTopRel
    $clipScrT = $winRect.Top + $clipTopRel
    $bodyScrR = $winRect.Left + $visRight
    $bodyScrB = $winRect.Top + $bodyBotRel
    $effScrB  = $winRect.Top + $effectiveBotRel

    $pt = New-Object Win32Point
    [Poe2OverlayWin32]::GetCursorPos([ref]$pt) | Out-Null
    $cx = $pt.X
    $cy = $pt.Y

    $inVisibleContent = ($cx -ge $bodyScrL -and $cx -le $bodyScrR -and $cy -ge $clipScrT -and $cy -le $effScrB)
    $inBodyRect       = ($cx -ge $bodyScrL -and $cx -le $bodyScrR -and $cy -ge $bodyScrT -and $cy -le $bodyScrB)
    $inGrabRect       = ($cx -ge $grabL -and $cx -le $grabR -and $cy -ge $grabT -and $cy -le $grabB)
    $inTopUI          = ($cx -ge $grabL -and $cx -le $grabR -and $cy -ge $grabT -and $cy -lt $bodyScrT)
    $inBotUI          = ($cx -ge $grabL -and $cx -le $grabR -and $cy -gt $bodyScrB -and $cy -le $grabB)
    # POE2_MEMO_DRAG_HELPER: Allow text drag/copy on saved memo box when overlay is hovered
    $inMemoRect = $false
    if ($script:metaMB -gt ($script:metaMT + 6)) {
        $memoScrT = $winRect.Top + $vpTopRel + $script:metaMT
        $memoScrB = $winRect.Top + $vpTopRel + $script:metaMB
        $inMemoRect = ($cx -ge $bodyScrL -and $cx -le $bodyScrR -and $cy -ge $memoScrT -and $cy -le $memoScrB)
    }
    $inResizeBorder   = $inGrabRect -and (
        $cx -lt ($bodyScrL + 4) -or
        $cx -gt ($bodyScrR - 4) -or
        $cy -lt ($fullT + $grabPad) -or
        $cy -gt ($fullB - $grabPad)
    )

    $anyMouseDown = [Poe2OverlayWin32]::IsMouseButtonDown()
    $leftDown = [Poe2OverlayWin32]::IsLeftButtonDown()
    $isEditMode = ($script:metaBU -eq 1)
    $isLockedUI = ($script:metaLK -eq 1) -or $isEditMode
    # 본문조작 상태에서는 크로마키를 일시 해제해 창 외곽선과 리사이즈 영역을 명확하고 끊김 없이 잡을 수 있게 함
    $useCK = $script:chromaEnabled -and (-not $isEditMode)

    # 사용자가 창 이동/크기 조절 후 마우스를 놓으면 0.4초 뒤 위치·크기 자동 저장
    if ($nowTick -ge $script:startupFixUntil -and (-not $leftDown) -and (-not [Poe2OverlayWin32]::IsZoomed($hwnd))) {
        $curBKey = "$($winRect.Left),$($winRect.Top),$winW,$winH"
        if ($curBKey -ne $script:savedBoundsKey) {
            if ($curBKey -ne $script:lastSeenBoundsKey) {
                $script:lastSeenBoundsKey = $curBKey
                $script:boundsStableSince = $nowTick
            } elseif (($nowTick - $script:boundsStableSince) -ge 400) {
                Save-WindowBounds $winRect.Left $winRect.Top $winW $winH
                $script:savedBoundsKey = $curBKey
            }
        }
    }

    # 완전 고정 투과 모드 (본문조작/모달/드롭다운이 열려 있지 않을 때만)
    if ($script:behaviorMode -eq 'locked' -and (-not $isLockedUI)) {
        $script:uiRevealed = $false
        $script:hoverStartTick = 0
        $script:leaveStartTick = 0
        $script:wasInteracting = $false
        if ($canClip) {
            Apply-DwmCached $hwnd $true
            Apply-ClipCached $hwnd $true $visLeft $clipTopRel $visRight $effectiveBotRel
        } else {
            Apply-DwmCached $hwnd $false
            Apply-ClipCached $hwnd $false 0 0 0 0
        }
        Apply-StyleCached $hwnd $script:currentOpacity $true $true $useCK
        Flush-PendingShow $hwnd $true
        return
    }


    # 자동 호버 모드 (B방식: 본문조작 시 크롭 영구 해제 / 평소 0.35초 호버 표시 · 0.3초 이탈 숨김)
    $inIntroGrace = ($nowTick -lt $script:introGraceUntil)

    if ($isLockedUI) {
        $script:uiRevealed = $true
        $script:leaveStartTick = 0
        $script:hoverStartTick = 0
    } elseif (-not $script:uiRevealed) {
        $script:wasInteracting = $false
        if ($inVisibleContent) {
            if ($anyMouseDown) {
                $script:wasBtnDownOut = $true
                $script:hoverStartTick = 0
            } else {
                if ($script:wasBtnDownOut) {
                    $script:wasBtnDownOut = $false
                    $script:hoverStartTick = $nowTick
                } elseif ($script:hoverStartTick -eq 0) {
                    $script:hoverStartTick = $nowTick
                } elseif (($nowTick - $script:hoverStartTick) -ge $HOVER_REVEAL_MS) {
                    $script:uiRevealed = $true
                    $script:hoverStartTick = 0
                    $script:leaveStartTick = 0
                }
            }
        } else {
            $script:hoverStartTick = 0
            $script:wasBtnDownOut = $anyMouseDown
        }
    } else {
        $holdingInteractive = ($script:wasInteracting -and $leftDown)
        if ($inGrabRect -or $holdingInteractive -or $inIntroGrace) {
            $script:leaveStartTick = 0
        } else {
            if ($script:leaveStartTick -eq 0) {
                $script:leaveStartTick = $nowTick
            } elseif (($nowTick - $script:leaveStartTick) -ge $LEAVE_HIDE_MS) {
                $script:uiRevealed = $false
                $script:leaveStartTick = 0
                $script:hoverStartTick = 0
                $script:wasInteracting = $false
            }
        }
    }

    # 최종 DWM 프레임 + 클리핑 + 크로마키/투명도/클릭투과 적용
    if ($script:uiRevealed -or (-not $canClip)) {
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        $wantClick = $isLockedUI -or $inTopUI -or $inBotUI -or $inResizeBorder -or $inMemoRect -or ($script:wasInteracting -and $leftDown)
        $script:wasInteracting = ($wantClick -and $leftDown)
        Apply-StyleCached $hwnd $script:currentOpacity (-not $wantClick) $true $useCK
    } else {
        Apply-DwmCached $hwnd $true
        Apply-ClipCached $hwnd $true $visLeft $clipTopRel $visRight $effectiveBotRel
        Apply-StyleCached $hwnd $script:currentOpacity $true $true $useCK
    }
    Flush-PendingShow $hwnd $true
})
$timer.Start()

try {
    [System.Windows.Forms.Application]::Run()
} finally {
    $timer.Stop()
    $timer.Dispose()
    if ($script:tcpListener) { try { $script:tcpListener.Stop() } catch {} }
    if ($script:targetHwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
        if ($script:autoHiddenByAltTab -or $script:isHidden -or $script:pendingShowNA) {
            [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_SHOW) | Out-Null
        }
        [Poe2OverlayWin32]::SetDwmFrameDisabled($script:targetHwnd, $false)
        [Poe2OverlayWin32]::ClearClip($script:targetHwnd)
        [Poe2OverlayWin32]::ApplyWindowStyle($script:targetHwnd, 100, $false, $false, $false)
    }
    [Poe2OverlayWin32]::UnregisterHotKey($hotkeySink.Handle, 1) | Out-Null
    [Poe2OverlayWin32]::UnregisterHotKey($hotkeySink.Handle, 2) | Out-Null
    [Poe2OverlayWin32]::UnregisterHotKey($hotkeySink.Handle, 3) | Out-Null
    [Poe2OverlayWin32]::UnregisterHotKey($hotkeySink.Handle, 4) | Out-Null
    $hotkeySink.DestroyHandle()
    $tray.Visible = $false
    $tray.Dispose()
    $bmp.Dispose()
    try { $mutex.ReleaseMutex() } catch {}
    $mutex.Dispose()
}

} catch {
    try {
        [System.Windows.Forms.MessageBox]::Show(
            (S 'runtimeErr') + "`r`n`r`n" + $_.Exception.Message + "`r`n(" + (S 'lineLabel') + ": " + $_.InvocationInfo.ScriptLineNumber + ")",
            (S 'appTitle'),
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    } catch {}
    exit 1
}

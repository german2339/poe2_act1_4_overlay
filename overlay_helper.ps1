# PoE2 액트 1~4 무배경 반투명 자동 호버 오버레이 런처 (v8.3 · 무설치)
# - 첫 실행 즉시 주 모니터 우측에 자동 표시 (최소화·화면 밖 방지)
# - --disable-gpu + DWM 프레임 비활성화 + SetWindowRgn + 크로마키(#010203) 결합으로
#   제목줄/버튼 숨김 시 남던 어두운 배경판과 빈 하단 여백을 완전히 제거
# - B방식 자동 호버: 본문에 0.35초 머무르면 제목·버튼 표시 / 벗어나면 0.3초 뒤 숨김
# - 보조 단축키:
#     Ctrl + Alt + ↑ / ↓ : 투명도 +10% / -10%
#     Ctrl + Alt + T     : 자동 호버 ↔ 완전 고정 투과(호버 잠금)
#     Ctrl + Alt + H     : 오버레이 숨기기 / 보이기

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

try {

# 중복 실행 방지
$mutexCreated = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\PoE2Act14TranslucentOverlayV83', [ref]$mutexCreated)
if (-not $mutexCreated) {
    [System.Windows.Forms.MessageBox]::Show(
        "PoE2 오버레이가 이미 실행 중입니다.`r`n작업 표시줄 우측 하단 트레이 아이콘을 확인해 주세요.",
        "PoE2 액트 1~4 오버레이 (v8.3)",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    ) | Out-Null
    exit 0
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$htmlPath = Join-Path $scriptDir 'poe2_act1_4_guide_v8_3.html'
if (-not (Test-Path -LiteralPath $htmlPath)) {
    [System.Windows.Forms.MessageBox]::Show(
        "같은 폴더에 poe2_act1_4_guide_v8_3.html 파일이 없습니다.`r`nZIP 파일의 압축을 모두 푼 뒤 실행해 주세요.",
        "PoE2 액트 1~4 오버레이 (v8.3)",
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
            if (!isChromium && !hasTag) {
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

Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies System.Windows.Forms

# Per-Monitor DPI v2 활성화
[Poe2OverlayWin32]::EnablePerMonitorDpi()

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
        "Microsoft Edge 또는 Chrome 브라우저를 찾을 수 없습니다.",
        "PoE2 액트 1~4 오버레이 (v8.3)",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    $mutex.ReleaseMutex()
    $mutex.Dispose()
    exit 1
}

# v8.3 전용 프로필 (첫 실행 동기화·로그인 팝업 방지용 초기 설정 사전 생성)
$profileDir = Join-Path $env:LocalAppData 'PoE2ActGuideOverlayV74'
$defaultProfileDir = Join-Path $profileDir 'Default'
if (-not (Test-Path -LiteralPath $defaultProfileDir)) {
    New-Item -ItemType Directory -Path $defaultProfileDir -Force | Out-Null
}
try {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $firstRunFile = Join-Path $profileDir 'First Run'
    if (-not (Test-Path -LiteralPath $firstRunFile)) {
        [System.IO.File]::WriteAllText($firstRunFile, '', $utf8NoBom)
    }
    $prefsFile = Join-Path $defaultProfileDir 'Preferences'
    if (-not (Test-Path -LiteralPath $prefsFile)) {
        $prefsJson = '{"browser":{"has_seen_welcome_page":true,"show_hub_apps_tower":false},"fre":{"has_user_completed_fre":true},"signin":{"allowed":false,"allowed_on_next_startup":false},"sync":{"suppress_start":true},"sync_promo":{"show_on_first_run_allowed":false},"first_run_tabs":[]}'
        [System.IO.File]::WriteAllText($prefsFile, $prefsJson, $utf8NoBom)
    }
} catch {}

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
        $enc = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($boundsFile, $json, $enc)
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

$fileUri = (New-Object System.Uri($htmlPath)).AbsoluteUri + '?overlay=1#overlay'
$browserArgs = @(
    "--app=$fileUri",
    "--user-data-dir=`"$profileDir`"",
    "--window-size=$winDipW,$winDipH",
    "--window-position=$dipX,$dipY",
    "--disable-gpu",
    "--disable-direct-composition",
    "--disable-background-mode",
    "--disable-sync",
    "--disable-signin-promo",
    "--deny-permission-prompts",
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-features=Translate,msImplicitSignIn,msEdgeAccountConsistency,msEdgeOnRamp,msProfileSync,msEdgeFRE"
)

Start-Process -FilePath $browserExe -ArgumentList $browserArgs -WindowStyle Normal | Out-Null

# =============================================================================
# 상태 변수 (B방식: 350ms 호버 표시 / 300ms 이탈 숨김)
# =============================================================================
$HOVER_REVEAL_MS = 350
$LEAVE_HIDE_MS   = 300

$script:sw              = [System.Diagnostics.Stopwatch]::StartNew()
$script:targetHwnd      = [IntPtr]::Zero
$script:everFound       = $false
$script:lostTicks       = 0
$script:startTime       = Get-Date
$script:startupFixUntil = [int64]0

$script:currentOpacity  = 80
$script:lastTitleOp     = -1
$script:isHidden        = $false
$script:chromaEnabled   = $true

# 동작 모드: 'auto' (B방식 기본), 'locked' (완전 고정 투과), 'always' (버튼 항상 표시)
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
$script:lastFitNonce = 0
$script:pendingFitW = 0
$script:pendingFitCH = 0
$script:pendingFitNonce = 0
$script:savedBoundsKey = "$physX,$physY,$physW,$physH"
$script:lastSeenBoundsKey = ''
$script:boundsStableSince = [int64]0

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

function Update-TrayText {
    $modeLabel = if ($script:behaviorMode -eq 'locked') { '완전 투과' } else { '자동 호버' }
    $tray.Text = "PoE2 오버레이 ($($script:currentOpacity)% · $modeLabel)"
    if ($script:miAuto)   { $script:miAuto.Checked   = ($script:behaviorMode -ne 'locked') }
    if ($script:miLocked) { $script:miLocked.Checked = ($script:behaviorMode -eq 'locked') }
    if ($script:miChroma) { $script:miChroma.Checked = $script:chromaEnabled }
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

function Set-BehaviorMode([string]$newMode, [bool]$notify) {
    $script:behaviorMode = $newMode
    $script:hoverStartTick = 0
    $script:leaveStartTick = 0
    if ($newMode -eq 'locked') {
        $script:uiRevealed = $false
    } elseif ($newMode -eq 'always') {
        $script:uiRevealed = $true
    }
    Update-TrayText
    if ($notify) {
        switch ($newMode) {
            'auto'   { $tray.ShowBalloonTip(1600, '자동 호버 모드 (기본)', '0.35초 머무르면 제목·버튼 표시 / 본문은 항시 클릭 투과', [System.Windows.Forms.ToolTipIcon]::Info) }
            'locked' { $tray.ShowBalloonTip(1600, '완전 고정 투과 모드', '호버해도 버튼이 열리지 않습니다. 해제: Ctrl+Alt+T', [System.Windows.Forms.ToolTipIcon]::Info) }
            'always' { $tray.ShowBalloonTip(1600, '항상 표시 모드', '제목·버튼을 항상 표시합니다 (본문은 투과 유지)', [System.Windows.Forms.ToolTipIcon]::Info) }
        }
    }
}

function Toggle-Visibility {
    if ($script:targetHwnd -eq [IntPtr]::Zero -or -not [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) { return }
    $script:isHidden = -not $script:isHidden
    if ($script:isHidden) {
        [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_HIDE) | Out-Null
    } else {
        [Poe2OverlayWin32]::ShowWindow($script:targetHwnd, [Poe2OverlayWin32]::SW_SHOWNA) | Out-Null
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
    }
}

# 트레이 우클릭 메뉴
$menu = New-Object System.Windows.Forms.ContextMenuStrip

$miHeader = New-Object System.Windows.Forms.ToolStripMenuItem('PoE2 액트 1~4 무배경 오버레이 (v8.3)')
$miHeader.Enabled = $false
$menu.Items.Add($miHeader) | Out-Null
$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$script:miAuto = New-Object System.Windows.Forms.ToolStripMenuItem('자동 호버 모드 (기본)')
$script:miAuto.Add_Click({ Set-BehaviorMode 'auto' $false })
$menu.Items.Add($script:miAuto) | Out-Null

$script:miLocked = New-Object System.Windows.Forms.ToolStripMenuItem('완전 고정 투과 — 호버 잠금 (Ctrl+Alt+T)')
$script:miLocked.Add_Click({ Set-BehaviorMode 'locked' $false })
$menu.Items.Add($script:miLocked) | Out-Null

$script:miChroma = New-Object System.Windows.Forms.ToolStripMenuItem('빈 배경 완전 투명 (크로마키)')
$script:miChroma.Add_Click({
    $script:chromaEnabled = -not $script:chromaEnabled
    $script:lastStyleKey = ''
    Update-TrayText
})
$menu.Items.Add($script:miChroma) | Out-Null

$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$miResetPos = New-Object System.Windows.Forms.ToolStripMenuItem('오버레이 위치 · 크기 기본값 초기화')
$miResetPos.Add_Click({
    if ($script:targetHwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
        $script:isHidden = $false
        [Poe2OverlayWin32]::ForceShowAndPosition($script:targetHwnd, $defaultPhysX, $defaultPhysY, $defaultPhysW, $defaultPhysH)
        Save-WindowBounds $defaultPhysX $defaultPhysY $defaultPhysW $defaultPhysH
        $script:savedBoundsKey = "$defaultPhysX,$defaultPhysY,$defaultPhysW,$defaultPhysH"
        $script:lastStyleKey = ''
        $script:lastRgnKey = ''
        $script:lastDwmKey = ''
    }
})
$menu.Items.Add($miResetPos) | Out-Null

$miHide = New-Object System.Windows.Forms.ToolStripMenuItem('오버레이 보이기 / 숨기기 (Ctrl+Alt+H)')
$miHide.Add_Click({ Toggle-Visibility })
$menu.Items.Add($miHide) | Out-Null

$miExit = New-Object System.Windows.Forms.ToolStripMenuItem('오버레이 컨트롤러 종료')
$miExit.Add_Click({ [System.Windows.Forms.Application]::ExitThread() })
$menu.Items.Add($miExit) | Out-Null

$tray.ContextMenuStrip = $menu
$tray.Add_DoubleClick({ Toggle-Visibility })
Update-TrayText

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
    if ($title -match '\[FIT:(\d+),(\d+),(\d+)\]') {
        $script:pendingFitW = [int]$Matches[1]
        $script:pendingFitCH = [int]$Matches[2]
        $script:pendingFitNonce = [int]$Matches[3]
    }
}

# =============================================================================
# 35ms 메인 루프: 첫 실행 즉시 표시 -> B방식 호버 -> 무배경 클리핑 & 크로마키
# =============================================================================
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 35
$timer.Add_Tick({
    if ($script:isHidden) {
        if ($script:targetHwnd -ne [IntPtr]::Zero -and -not [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
            [System.Windows.Forms.Application]::ExitThread()
        }
        return
    }

    $hwnd = $script:targetHwnd
    if ($hwnd -eq [IntPtr]::Zero -or -not [Poe2OverlayWin32]::IsWindow($hwnd)) {
        $hwnd = [Poe2OverlayWin32]::FindOverlayWindow('PoE2 액트 1~4 오버레이')
    }

    if ($hwnd -eq [IntPtr]::Zero) {
        if ($script:everFound) {
            $script:lostTicks++
            if ($script:lostTicks -ge 40) {
                [System.Windows.Forms.Application]::ExitThread()
            }
        } elseif (((Get-Date) - $script:startTime).TotalSeconds -gt 15) {
            [System.Windows.Forms.MessageBox]::Show(
                "오버레이 창을 찾지 못했습니다.`r`nEdge 또는 Chrome 창이 차단되지 않았는지 확인 후 다시 실행해 주세요.",
                "PoE2 액트 1~4 오버레이 (v8.3)",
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
        # 실행 직후 최소화/숨김/화면밖 상태를 강제 복원하여 주 모니터 우측에 즉시 표시
        [Poe2OverlayWin32]::ForceShowAndPosition($hwnd, $physX, $physY, $physW, $physH)
        $tray.ShowBalloonTip(
            2400,
            'PoE2 무배경 오버레이 실행됨 (v8.3)',
            '0.35초 머무르면 제목·버튼 표시 | 빈 배경 완전 투명 & 본문 항시 투과',
            [System.Windows.Forms.ToolTipIcon]::Info
        )
    } elseif ($nowTick -lt $script:startupFixUntil) {
        # Chromium이 로드 직후 자체 저장 위치/최소화 상태를 덮어쓰려 하면 1초 내 재교정
        if ([Poe2OverlayWin32]::IsIconic($hwnd) -or (-not [Poe2OverlayWin32]::IsWindowVisible($hwnd))) {
            [Poe2OverlayWin32]::ForceShowAndPosition($hwnd, $physX, $physY, $physW, $physH)
        }
    }

    if ([Poe2OverlayWin32]::IsIconic($hwnd) -or (-not [Poe2OverlayWin32]::IsWindowVisible($hwnd))) { return }

    $title = [Poe2OverlayWin32]::ReadTitle($hwnd)
    Parse-TitleMeta $title

    # 1) 전체 보기 모드(M:F): 일반 창 복원
    if ($script:metaM -eq 'F') {
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        Apply-StyleCached $hwnd 100 $false $false $false
        return
    }

    # 2) 접기 미니 바 모드(M:C): 클릭 즉시 펼칠 수 있도록 유지
    if ($script:metaM -eq 'C') {
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        Apply-StyleCached $hwnd $script:currentOpacity $false $true $false
        return
    }

    # 3) 일반 오버레이 모드(M:A): 물리 픽셀 좌표 계산 (좌/우 클래식 테두리 완전 제외)
    $winRect = New-Object Win32Rect
    if (-not [Poe2OverlayWin32]::GetWindowRect($hwnd, [ref]$winRect)) { return }
    $winW = $winRect.Right - $winRect.Left
    $winH = $winRect.Bottom - $winRect.Top
    if ($winW -lt 80 -or $winH -lt 80) { return }

    $winDpiScale = [Poe2OverlayWin32]::GetWindowDpiScale($hwnd, $dpiScale)
    $extRect = [Poe2OverlayWin32]::GetVisibleBounds($hwnd, $winRect)
    $cliRect = [Poe2OverlayWin32]::GetClientScreenRect($hwnd, $extRect)

    # 배율 연동 너비 조절 및 1클릭 높이 자동 맞춤([FIT:wCss,clientHCss,nonce]) 처리
    if ($script:pendingFitNonce -gt $script:lastFitNonce -and $script:pendingFitCH -ge 240) {
        $script:lastFitNonce = $script:pendingFitNonce
        $curScr = [System.Windows.Forms.Screen]::FromHandle($hwnd).WorkingArea

        # 실제 Win32 비클라이언트 세로 프레임(제목표시줄 + 하단 테두리) 물리 픽셀 계산
        $cliH = $cliRect.Bottom - $cliRect.Top
        $ncH = if ($cliH -gt 60 -and $winH -gt $cliH) { $winH - $cliH } else { [int][Math]::Round(40 * $winDpiScale) }

        $targetW = $winW
        if ($script:pendingFitW -gt 0) {
            $minW = [int][Math]::Round(300 * $winDpiScale)
            $maxW = [int][Math]::Round(560 * $winDpiScale)
            $targetW = [Math]::Max($minW, [Math]::Min($maxW, [int][Math]::Round($script:pendingFitW * $winDpiScale)))
        }

        $minH = [int][Math]::Round(320 * $winDpiScale)
        $maxH = [Math]::Max($minH, $curScr.Height - [int][Math]::Round(24 * $winDpiScale))
        $desiredH = [int][Math]::Round($script:pendingFitCH * $winDpiScale) + $ncH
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

        [Poe2OverlayWin32]::SetWindowPos($hwnd, [Poe2OverlayWin32]::HWND_TOPMOST, $newX, $newY, $targetW, $targetH, [Poe2OverlayWin32]::SWP_NOACTIVATE -bor [Poe2OverlayWin32]::SWP_FRAMECHANGED) | Out-Null
        Save-WindowBounds $newX $newY $targetW $targetH
        $script:savedBoundsKey = "$newX,$newY,$targetW,$targetH"
        $script:lastRgnKey = ''
        return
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

    $canClip = ($effectiveBotRel - $clipTopRel) -ge 60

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
        return
    }

    # 항상 표시 모드
    if ($script:behaviorMode -eq 'always') {
        $script:uiRevealed = $true
        Apply-DwmCached $hwnd $false
        Apply-ClipCached $hwnd $false 0 0 0 0
        $wantClick = $isLockedUI -or $inTopUI -or $inBotUI -or $inResizeBorder -or ($script:wasInteracting -and $leftDown)
        $script:wasInteracting = ($wantClick -and $leftDown)
        Apply-StyleCached $hwnd $script:currentOpacity (-not $wantClick) $true $useCK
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
        $wantClick = $isLockedUI -or $inTopUI -or $inBotUI -or $inResizeBorder -or ($script:wasInteracting -and $leftDown)
        $script:wasInteracting = ($wantClick -and $leftDown)
        Apply-StyleCached $hwnd $script:currentOpacity (-not $wantClick) $true $useCK
    } else {
        Apply-DwmCached $hwnd $true
        Apply-ClipCached $hwnd $true $visLeft $clipTopRel $visRight $effectiveBotRel
        Apply-StyleCached $hwnd $script:currentOpacity $true $true $useCK
    }
})
$timer.Start()

try {
    [System.Windows.Forms.Application]::Run()
} finally {
    $timer.Stop()
    $timer.Dispose()
    if ($script:targetHwnd -ne [IntPtr]::Zero -and [Poe2OverlayWin32]::IsWindow($script:targetHwnd)) {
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
            "오버레이 실행 중 오류가 발생했습니다.`r`n`r`n" + $_.Exception.Message + "`r`n(줄 번호: " + $_.InvocationInfo.ScriptLineNumber + ")",
            "PoE2 액트 1~4 오버레이 (v8.3)",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    } catch {}
    exit 1
}

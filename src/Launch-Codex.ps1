param(
  [Parameter(Position = 0)]
  [string]$ImagePath = "",
  [string]$Lang = "",
  [int]$PreferredPort = 54321,
  [switch]$ApplyOnly
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $scriptDir "WallpaperHelper.ps1")

$langCode = Resolve-UiLang $Lang $scriptDir
$ui = Get-UiStrings $langCode

Add-Type -AssemblyName System.Web.Extensions
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

public static class CodexWindowNative {
  [DllImport("user32.dll")]
  public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
  [DllImport("user32.dll")]
  public static extern bool SetForegroundWindow(IntPtr hWnd);
  [DllImport("user32.dll")]
  public static extern bool IsIconic(IntPtr hWnd);
}

[ComImport, Guid("2E941141-7F97-4756-BA1D-9DECDE894A3D"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IApplicationActivationManager {
  [PreserveSig]
  int ActivateApplication([In, MarshalAs(UnmanagedType.LPWStr)] string appUserModelId, [In, MarshalAs(UnmanagedType.LPWStr)] string arguments, [In] uint options, [Out] out uint processId);
  [PreserveSig]
  int ActivateForFile([In, MarshalAs(UnmanagedType.LPWStr)] string appUserModelId, [In] IntPtr itemArray, [In, MarshalAs(UnmanagedType.LPWStr)] string verb, [Out] out uint processId);
  [PreserveSig]
  int ActivateForProtocol([In, MarshalAs(UnmanagedType.LPWStr)] string appUserModelId, [In] IntPtr itemArray, [Out] out uint processId);
}

public static class StoreAppLauncher {
  public static uint Launch(string aumid, string arguments) {
    var clsidType = Type.GetTypeFromCLSID(new Guid("45BA127D-10A8-46EA-8AB7-56EA9078943C"));
    var mgr = (IApplicationActivationManager)Activator.CreateInstance(clsidType);
    uint pid;
    int hr = mgr.ActivateApplication(aumid, arguments ?? "", 0, out pid);
    if (hr != 0) {
      Marshal.ThrowExceptionForHR(hr);
    }
    return pid;
  }
}
"@

function Focus-CodexWindow {
  $proc = Get-Process -Name "ChatGPT" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
  if ($proc) {
    if ([CodexWindowNative]::IsIconic($proc.MainWindowHandle)) {
      $null = [CodexWindowNative]::ShowWindow($proc.MainWindowHandle, 9)
    }
    $null = [CodexWindowNative]::SetForegroundWindow($proc.MainWindowHandle)
    return $true
  }
  return $false
}

function Get-CodexAumid {
  $pkg = Get-AppxPackage -Name "OpenAI.Codex" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($pkg -and $pkg.PackageFamilyName) {
    return ($pkg.PackageFamilyName + "!App")
  }
  return $null
}

function Start-CodexUnified([string]$Arguments = "") {
  $aumid = Get-CodexAumid
  if ($aumid) {
    try {
      $null = [StoreAppLauncher]::Launch($aumid, $Arguments)
      return
    } catch {}
  }
  $aliasExe = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\chatgpt-desktop.exe"
  if ([string]::IsNullOrWhiteSpace($Arguments)) {
    Start-Process -FilePath $aliasExe
  } else {
    Start-Process -FilePath $aliasExe -ArgumentList $Arguments
  }
}

function Get-RunningMainCodexPort {
  $procs = Get-CimInstance Win32_Process -Filter "Name='ChatGPT.exe'" -ErrorAction SilentlyContinue
  if (-not $procs) { return $null }
  foreach ($p in $procs) {
    if ($p.CommandLine -match '--remote-debugging-port=(\d{4,5})') {
      return [int]$Matches[1]
    }
  }
  return -1
}

function Get-FreeLoopbackPort([int]$preferred) {
  try {
    $l = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $preferred)
    $l.Start()
    $l.Stop()
    return $preferred
  } catch {
    $l = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
    $l.Start()
    $port = ([System.Net.IPEndPoint]$l.LocalEndpoint).Port
    $l.Stop()
    return $port
  }
}

function Get-CdpTargets([int]$port, $ser) {
  try {
    $resp = Invoke-WebRequest -Uri "http://127.0.0.1:$port/json/list" -UseBasicParsing -TimeoutSec 2
    return $ser.DeserializeObject($resp.Content)
  } catch {
    return $null
  }
}

function Invoke-CdpEval([string]$wsUrl, [string]$expression, $ser) {
  $ws = [System.Net.WebSockets.ClientWebSocket]::new()
  $ws.Options.SetBuffer(65536, 65536)
  $cts = [System.Threading.CancellationTokenSource]::new(4000)
  try {
    $null = $ws.ConnectAsync([Uri]$wsUrl, $cts.Token).GetAwaiter().GetResult()
    $req = $ser.Serialize(@{
      id = 1
      method = "Runtime.evaluate"
      params = @{
        expression = $expression
        returnByValue = $true
        awaitPromise = $true
      }
    })
    $bytes = [Text.Encoding]::UTF8.GetBytes($req)
    $null = $ws.SendAsync([ArraySegment[byte]]::new($bytes), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $cts.Token).GetAwaiter().GetResult()
    while ($true) {
      $ms = [IO.MemoryStream]::new()
      $buf = New-Object byte[] 65536
      do {
        $rseg = [ArraySegment[byte]]::new($buf)
        $res = $ws.ReceiveAsync($rseg, $cts.Token).GetAwaiter().GetResult()
        if ($res.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) {
          throw "WebSocket closed"
        }
        if ($res.Count -gt 0) { $ms.Write($buf, 0, $res.Count) }
      } while (-not $res.EndOfMessage)
      $obj = $ser.DeserializeObject([Text.Encoding]::UTF8.GetString($ms.ToArray()))
      if ($obj -and $obj.ContainsKey("id") -and $obj["id"] -eq 1) {
        return $obj
      }
    }
  } finally {
    try {
      if ($ws.State -eq [System.Net.WebSockets.WebSocketState]::Open) {
        $closeCts = [System.Threading.CancellationTokenSource]::new(1000)
        $null = $ws.CloseAsync([System.Net.WebSockets.WebSocketCloseStatus]::NormalClosure, "", $closeCts.Token).GetAwaiter().GetResult()
        $closeCts.Dispose()
      }
    } catch {}
    $cts.Dispose()
    $ws.Dispose()
  }
}

$cssPath = Join-Path $scriptDir "wallpaper.css"

if ([string]::IsNullOrWhiteSpace($ImagePath)) {
  foreach ($extCandidate in @("webp", "png", "jpg", "jpeg")) {
    $candidate = Join-Path $scriptDir "wallpaper.$extCandidate"
    if (Test-Path -LiteralPath $candidate) {
      $ImagePath = $candidate
      break
    }
  }
}

if ([string]::IsNullOrWhiteSpace($ImagePath) -or -not (Test-Path -LiteralPath $ImagePath) -or -not (Test-Path -LiteralPath $cssPath)) {
  if (-not $ApplyOnly) {
    [System.Windows.Forms.MessageBox]::Show(
      $ui.ErrMissingAssets,
      $ui.WinTitle,
      [System.Windows.Forms.MessageBoxButtons]::OK,
      [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
  }
  exit 1
}

$aliasExe = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\chatgpt-desktop.exe"
$hasStore = [bool](Get-CodexAumid) -or (Test-Path -LiteralPath $aliasExe)
if (-not $hasStore) {
  if (-not $ApplyOnly) {
    [System.Windows.Forms.MessageBox]::Show(
      $ui.ErrMissingCodex,
      $ui.WinTitle,
      [System.Windows.Forms.MessageBoxButtons]::OK,
      [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
  }
  exit 1
}

$ser = [System.Web.Script.Serialization.JavaScriptSerializer]::new()
$ser.MaxJsonLength = 67108864

$port = Get-RunningMainCodexPort
if ($ApplyOnly) {
  if ($null -eq $port -or $port -le 0) {
    exit 0
  }
} elseif ($port -eq -1) {
  $choice = [System.Windows.Forms.MessageBox]::Show(
    $ui.PromptRestartPlain,
    $ui.LauncherTitle,
    [System.Windows.Forms.MessageBoxButtons]::YesNo,
    [System.Windows.Forms.MessageBoxIcon]::Question
  )
  if ($choice -ne [System.Windows.Forms.DialogResult]::Yes) {
    $null = Focus-CodexWindow
    exit 0
  }
  Get-Process -Name "ChatGPT" -ErrorAction SilentlyContinue | ForEach-Object {
    try { $null = $_.CloseMainWindow() } catch {}
  }
  $waitDeadline = (Get-Date).AddSeconds(6)
  while ((Get-Process -Name "ChatGPT" -ErrorAction SilentlyContinue) -and ((Get-Date) -lt $waitDeadline)) {
    Start-Sleep -Milliseconds 200
  }
  Get-Process -Name "ChatGPT" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 300
  $port = $null
}

if ($null -eq $port) {
  $port = Get-FreeLoopbackPort $PreferredPort
  Start-CodexUnified "--remote-debugging-address=127.0.0.1 --remote-debugging-port=$port"
} elseif (-not $ApplyOnly -and -not (Focus-CodexWindow)) {
  # Wake hidden Electron window when user closed X previously without relaunching
  Start-CodexUnified ""
}

$ext = [IO.Path]::GetExtension($ImagePath).ToLowerInvariant()
$mime = switch ($ext) {
  ".png"  { "image/png" }
  ".jpg"  { "image/jpeg" }
  ".jpeg" { "image/jpeg" }
  ".webp" { "image/webp" }
  default { "image/webp" }
}
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($ImagePath))
$dataUrl = "data:$mime;base64,$b64"
$cssText = ([IO.File]::ReadAllText($cssPath, [Text.Encoding]::UTF8)).Replace("__WALLPAPER_DATA_URL__", $dataUrl)
$cssJson = $ser.Serialize($cssText)

$injectJs = @"
(() => {
  if (!document.head || !document.querySelector("[data-app-shell-frame]")) return { ready: false };
  const id = "codex-static-wallpaper-style";
  let st = document.getElementById(id);
  if (!st) {
    st = document.createElement("style");
    st.id = id;
  }
  st.textContent = $cssJson;
  document.head.appendChild(st);
  return { ready: true, hasFrame: true };
})()
"@

$deadline = (Get-Date).AddSeconds(35)
$applied = $false
while ((Get-Date) -lt $deadline) {
  $targets = Get-CdpTargets $port $ser
  if ($targets) {
    $page = $targets | Where-Object {
      $_["type"] -eq "page" -and
      $_["url"] -like "app://-/index.html*" -and
      $_["url"] -notlike "*avatar-overlay*"
    } | Select-Object -First 1
    if ($page -and $page["webSocketDebuggerUrl"]) {
      try {
        $res = Invoke-CdpEval $page["webSocketDebuggerUrl"] $injectJs $ser
        $val = $res["result"]["result"]["value"]
        if ($val -and $val["ready"] -eq $true) {
          $applied = $true
          break
        }
      } catch {}
    }
  }
  Start-Sleep -Milliseconds 250
}

$statusPath = Join-Path $scriptDir "last-status.txt"
$statusLine = "{0} port={1} applied={2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $port, $applied
[IO.File]::WriteAllText($statusPath, $statusLine, [System.Text.UTF8Encoding]::new($false))

if (-not $ApplyOnly) {
  $null = Focus-CodexWindow
}
if (-not $applied) {
  exit 2
}
exit 0

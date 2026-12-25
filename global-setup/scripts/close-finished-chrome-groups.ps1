# Closes stray blank Chrome tabs that jobs leave behind. Works through Windows UI Automation like
# close-chrome-tab.ps1, so it needs no focus and no extension. Closes only a blank "New Tab" that is
# not in a group:
#   - beside other tabs: only when more than one window is open, and never in the window with the most tabs or
#     in the window in front (the owner may be typing in it);
#   - a window that holds nothing but blank tabs closes whole, also when it is the only window. When a chat
#     closes its last page, Chrome puts a blank tab in its place, and that window stayed open for good (owner,
#     2026-12-25). It must still be blank 3 seconds later, because a chat that starts has a blank tab for a
#     moment, and one in front closes only after nobody touched the PC for a minute.
# Never closes a tab in a tab group, whatever its name. Until 2026-12-23 it closed groups marked with
# the check mark and idle "Claude" groups, but the mark only says that a chat ended a reply: every chat
# runs this after each reply, so one chat closed the page another had open for the owner, and his
# whole window with it ("the site is closed by another job"). Each chat closes its own tabs.
# The file name is from then; the Stop hook, the HQ runner and the Gemini launcher call it.
# Only windows named "... - Google Chrome" are looked at: TradingView and Gemini's headless Chrome are
# not in that list. Always exits 0 and stops by itself after -MaxSeconds: a Stop hook must never block a turn.
#   powershell -NoProfile -ExecutionPolicy Bypass -File close-finished-chrome-groups.ps1 [-ListOnly]
# -ListOnly prints what it would close. Prints one line per tab still open afterwards.
param([switch]$ListOnly, [int]$MaxSeconds = 15)

$ErrorActionPreference = 'Stop'
$deadline = (Get-Date).AddSeconds($MaxSeconds)
$groupMarker = ' - Part of group '

try {
  Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
  Add-Type -Namespace Native -Name User32 -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)] public struct LastInput { public uint Size; public uint Tick; }
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LastInput info);
public static uint IdleSeconds() { var info = new LastInput { Size = 8 }; return GetLastInputInfo(ref info) ? unchecked((uint)System.Environment.TickCount - info.Tick) / 1000 : 0; }
'@
  $automation = [System.Windows.Automation.AutomationElement]
  $scope = [System.Windows.Automation.TreeScope]
  $invoke = [System.Windows.Automation.InvokePattern]::Pattern
  $isTab = New-Object System.Windows.Automation.PropertyCondition($automation::ControlTypeProperty, [System.Windows.Automation.ControlType]::TabItem)
  $isButton = New-Object System.Windows.Automation.PropertyCondition($automation::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)

  function Get-ChromeWindows {
    @($automation::RootElement.FindAll($scope::Children, [System.Windows.Automation.Condition]::TrueCondition) |
      Where-Object { $_.Current.ClassName -eq 'Chrome_WidgetWin_1' -and $_.Current.Name -like '*Google Chrome' })
  }

  # Chrome names a grouped tab "<title> - Part of group <group name>" for screen readers.
  function Get-TabInfo($window) {
    foreach ($tab in $window.FindAll($scope::Descendants, $isTab)) {
      $name = $tab.Current.Name
      $at = $name.LastIndexOf($groupMarker)
      [pscustomobject]@{
        Element = $tab
        Title = if ($at -ge 0) { $name.Substring(0, $at) } else { $name }
        Group = if ($at -ge 0) { $name.Substring($at + $groupMarker.Length) } else { $null }
      }
    }
  }

  function Close-Tab($tab) {
    $find = { $tab.FindAll($scope::Descendants, $isButton) | Where-Object { $_.Current.ClassName -eq 'TabCloseButton' } | Select-Object -First 1 }
    $closeButton = & $find
    # A window full of tabs (or a minimized one) hides the close button on every tab but the active one.
    if (-not $closeButton) {
      try { $tab.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select() } catch { return $false }
      Start-Sleep -Milliseconds 500
      $closeButton = & $find
    }
    if (-not $closeButton) { return $false }
    $closeButton.GetCurrentPattern($invoke).Invoke()
    return $true
  }

  # Windows with only blank tabs, by handle.
  function Get-BlankWindows {
    $front = [Native.User32]::GetForegroundWindow().ToInt64()
    foreach ($window in Get-ChromeWindows) {
      $handle = $window.Current.NativeWindowHandle
      if ($handle -eq $front -and [Native.User32]::IdleSeconds() -lt 60) { continue }
      $tabs = @(Get-TabInfo $window)
      if ($tabs.Count -and -not ($tabs | Where-Object { $_.Group -or $_.Title -ne 'New Tab' })) { [pscustomobject]@{ Handle = $handle; Element = $window; Count = $tabs.Count } }
    }
  }

  function Get-StrayBlankTabs {
    $windows = @(Get-ChromeWindows | ForEach-Object {
      [pscustomobject]@{ Handle = $_.Current.NativeWindowHandle; Tabs = @(Get-TabInfo $_) }
    })
    if ($windows.Count -lt 2) { return }
    $front = [Native.User32]::GetForegroundWindow().ToInt64()
    $fullest = $windows | Sort-Object { $_.Tabs.Count } -Descending | Select-Object -First 1
    foreach ($window in $windows) {
      if ($window.Handle -eq $front -or $window.Handle -eq $fullest.Handle) { continue }
      $blank = @($window.Tabs | Where-Object { -not $_.Group -and $_.Title -eq 'New Tab' })
      # Every tab is blank: Get-BlankWindows decides about the whole window.
      if ($blank.Count -lt $window.Tabs.Count) { $blank }
    }
  }

  $closed = 0
  $failed = 0
  while ((Get-Date) -lt $deadline) {
    # Looked at again after each close, because a close changes the windows.
    $tab = Get-StrayBlankTabs | Select-Object -Skip $failed -First 1
    if (-not $tab) { break }
    if ($ListOnly) { Write-Output "would close: $($tab.Title)"; break }
    if (Close-Tab $tab.Element) { $closed++ } else { $failed++ }
  }

  $seenBlank = @(Get-BlankWindows | ForEach-Object { $_.Handle })
  if ($seenBlank.Count) {
    Start-Sleep -Seconds 3
    foreach ($window in @(Get-BlankWindows | Where-Object { $_.Handle -in $seenBlank })) {
      if ($ListOnly) { Write-Output "would close: a window with only blank tabs"; continue }
      $window.Element.GetCurrentPattern([System.Windows.Automation.WindowPattern]::Pattern).Close()
      $closed += $window.Count
    }
    Start-Sleep -Milliseconds 500
  }

  Write-Output "close-finished-chrome-groups: closed $closed tab(s)"
  foreach ($window in Get-ChromeWindows) {
    foreach ($info in Get-TabInfo $window) { Write-Output ("open: " + $info.Title + $(if ($info.Group) { " [" + $info.Group + "]" } else { "" })) }
  }
} catch {
  Write-Output "close-finished-chrome-groups: failed: $($_.Exception.Message)"
}
exit 0

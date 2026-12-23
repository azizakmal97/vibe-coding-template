# Closes stray blank Chrome tabs that jobs leave behind. Works through Windows UI Automation like
# close-chrome-tab.ps1, so it needs no focus and no extension. Closes only a blank "New Tab" that is
# not in a group, when more than one window is open, and never:
#   - in the window with the most tabs, or in the window in front (the owner may be typing in it);
#   - the last tab of a window, because that closes the window.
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
  Add-Type -Namespace Native -Name User32 -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();'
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
      # Every tab is blank: keep one, so the window stays.
      if ($blank.Count -eq $window.Tabs.Count) { $blank = @($blank | Select-Object -Skip 1) }
      $blank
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

  Write-Output "close-finished-chrome-groups: closed $closed tab(s)"
  foreach ($window in Get-ChromeWindows) {
    foreach ($info in Get-TabInfo $window) { Write-Output ("open: " + $info.Title + $(if ($info.Group) { " [" + $info.Group + "]" } else { "" })) }
  }
} catch {
  Write-Output "close-finished-chrome-groups: failed: $($_.Exception.Message)"
}
exit 0

# Enforces "close every tab you open" (owner, 2026-11-27: an ElevenLabs tab sat for hours in a
# finished "✅ ..." Claude in Chrome group). Works through Windows UI Automation like
# close-chrome-tab.ps1, so it needs no focus and no extension. Closes:
#   1. every tab in a tab group whose name starts with the check mark (Claude in Chrome marks a
#      finished task that way);
#   2. every tab in a group named exactly "Claude" whose tab titles did not change over a short
#      look and whose window is not in front (idle);
#   3. a blank "New Tab" that is not in a group, in every window except the one with the most
#      tabs, and only when more than one window is open.
# Never touches tabs outside those cases, so the owner's own tabs stay. Only windows named
# "... - Google Chrome" are looked at: TradingView and Gemini's headless Chrome are not in that
# list. Always exits 0 and stops by itself after -MaxSeconds: a Stop hook must never block a turn.
#   powershell -NoProfile -ExecutionPolicy Bypass -File close-finished-chrome-groups.ps1 [-ListOnly] [-NoIdleClaude]
# -ListOnly prints what it would close. Prints one line per tab still open afterwards.
param([switch]$ListOnly, [switch]$NoIdleClaude, [int]$MaxSeconds = 15)

$ErrorActionPreference = 'Stop'
$deadline = (Get-Date).AddSeconds($MaxSeconds)
$checkMark = [string][char]0x2705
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

  function Confirm-ChromePrompt {
    foreach ($window in Get-ChromeWindows) {
      foreach ($button in $window.FindAll($scope::Descendants, $isButton)) {
        if ($button.Current.ClassName -eq 'MdTextButton' -and @('Delete group', 'Leave') -contains $button.Current.Name) {
          $button.GetCurrentPattern($invoke).Invoke()
          return $true
        }
      }
    }
    return $false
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
    # Up to two prompts can follow one close: "Delete group", then "Leave site?".
    foreach ($attempt in 1..2) { Start-Sleep -Milliseconds 700; if (-not (Confirm-ChromePrompt)) { break } }
    return $true
  }

  # Groups named "Claude" are idle when their tab titles are the same after a short wait and
  # their window is not the one in front. Looked at once, before anything is closed.
  $idleClaudeGroups = @{}
  if (-not $NoIdleClaude) {
    $snapshot = { Get-ChromeWindows | ForEach-Object { $window = $_; Get-TabInfo $window | Where-Object { $_.Group -ceq 'Claude' } | ForEach-Object { "$($window.Current.NativeWindowHandle)|$($_.Title)" } }  }
    $before = @(& $snapshot)
    if ($before.Count -gt 0) {
      Start-Sleep -Seconds 3
      $after = @(& $snapshot)
      $front = [Native.User32]::GetForegroundWindow().ToInt64()
      foreach ($window in Get-ChromeWindows) {
        $handle = $window.Current.NativeWindowHandle
        $keys = @(Get-TabInfo $window | Where-Object { $_.Group -ceq 'Claude' } | ForEach-Object { "$handle|$($_.Title)" })
        if ($keys.Count -eq 0 -or $handle -eq $front) { continue }
        if (@($keys | Where-Object { ($before -contains $_) -and ($after -contains $_) }).Count -eq $keys.Count) { $idleClaudeGroups[[string]$handle] = $true }
      }
    }
  }

  function Find-Candidate {
    $windows = Get-ChromeWindows
    $keeper = $null
    if ($windows.Count -gt 1) {
      $keeper = $windows | Sort-Object { @($_.FindAll($scope::Descendants, $isTab)).Count } -Descending | Select-Object -First 1
    }
    foreach ($window in $windows) {
      $handle = [string]$window.Current.NativeWindowHandle
      foreach ($info in Get-TabInfo $window) {
        $finished = $info.Group -and $info.Group.StartsWith($checkMark)
        $idleClaude = $info.Group -ceq 'Claude' -and $idleClaudeGroups.ContainsKey($handle)
        $strayBlank = -not $info.Group -and $info.Title -eq 'New Tab' -and $keeper -and ($window.Current.NativeWindowHandle -ne $keeper.Current.NativeWindowHandle)
        if ($finished -or $idleClaude -or $strayBlank) { return $info }
      }
    }
    return $null
  }

  $closed = 0
  $skipped = @{}
  while ((Get-Date) -lt $deadline) {
    $candidate = Find-Candidate
    if (-not $candidate) { break }
    $label = "$($candidate.Title) [$($candidate.Group)]"
    if ($ListOnly) { Write-Output "would close: $label"; break }
    if (Close-Tab $candidate.Element) { $closed++ } else {
      # Could not close it: remember so the loop cannot spin on it.
      if ($skipped.ContainsKey($label)) { Write-Output "could not close: $label"; break }
      $skipped[$label] = $true
    }
  }
  if ($ListOnly) {
    # -ListOnly shows only the first match; list the rest by walking every tab.
    foreach ($window in Get-ChromeWindows) { foreach ($info in Get-TabInfo $window) { if ($info.Group -and $info.Group.StartsWith($checkMark)) { Write-Output "finished group tab: $($info.Title) [$($info.Group)]" } } }
  }

  Write-Output "close-finished-chrome-groups: closed $closed tab(s)"
  foreach ($window in Get-ChromeWindows) {
    foreach ($info in Get-TabInfo $window) { Write-Output ("open: " + $info.Title + $(if ($info.Group) { " [" + $info.Group + "]" } else { "" })) }
  }
} catch {
  Write-Output "close-finished-chrome-groups: failed: $($_.Exception.Message)"
}
exit 0

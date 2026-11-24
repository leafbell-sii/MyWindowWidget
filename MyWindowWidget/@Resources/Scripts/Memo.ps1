<#
.SYNOPSIS
  Backup and folder dialog helper for the MyWindowWidget Memo skin.

.DESCRIPTION
  Memo.lua starts this script through the RunCommand plugin (hidden
  window). Everyday file work (load, save, list, rename) is done by
  cmd.exe and does not come here.

  Actions
    backup  Copies -Source into -Dest as <name>_<yyyyMMdd-HHmmss>.<ext>,
            unless the newest copy of that memo there is younger than
            -MinMinutes. Then keeps only the newest -Keep copies of
            that memo (older ones are deleted; other files are never
            touched).
    pick    Shows a folder dialog (-Title, starting at -Initial) and
            writes the chosen folder to -Out (UTF-8, no BOM). Nothing
            is written when the dialog is cancelled. Needs -STA.

  Nothing is written to STDOUT for the skin.
#>
param(
  [Parameter(Mandatory = $true)][ValidateSet('backup', 'pick')][string]$Action,
  [string]$Source,
  [string]$Dest,
  [int]$Keep = 20,
  [int]$MinMinutes = 10,
  [string]$Out,
  [string]$Initial,
  [string]$Title = 'Choose a folder'
)

$ErrorActionPreference = 'Stop'

function Invoke-Backup {
  if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) { return }
  if (-not (Test-Path -LiteralPath $Dest -PathType Container)) {
    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
  }
  $name = [System.IO.Path]::GetFileNameWithoutExtension($Source)
  $ext = [System.IO.Path]::GetExtension($Source)
  $pattern = '^' + [regex]::Escape($name) + '_(\d{8}-\d{6})' + [regex]::Escape($ext) + '$'

  # The stamp sorts like the time, so names sort newest first.
  $copies = @(Get-ChildItem -LiteralPath $Dest -File | Where-Object { $_.Name -match $pattern } |
      Sort-Object Name -Descending)

  $now = Get-Date
  $due = $true
  if ($copies.Count -gt 0) {
    $stamp = [regex]::Match($copies[0].Name, $pattern).Groups[1].Value
    $last = [datetime]::ParseExact($stamp, 'yyyyMMdd-HHmmss', [Globalization.CultureInfo]::InvariantCulture)
    if (($now - $last).TotalMinutes -lt $MinMinutes) { $due = $false }
  }
  if ($due) {
    $target = Join-Path $Dest ('{0}_{1}{2}' -f $name, $now.ToString('yyyyMMdd-HHmmss'), $ext)
    Copy-Item -LiteralPath $Source -Destination $target -Force
    $copies = @(Get-Item -LiteralPath $target) + $copies
  }
  if ($Keep -lt 1) { $Keep = 1 }
  $copies | Select-Object -Skip $Keep | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
}

function Invoke-Pick {
  Add-Type -AssemblyName System.Windows.Forms
  if ($Out -and (Test-Path -LiteralPath $Out)) { Remove-Item -LiteralPath $Out -Force }
  # An invisible topmost owner, so the dialog comes up in front of
  # other windows instead of behind them.
  $owner = New-Object System.Windows.Forms.Form
  $owner.TopMost = $true
  $owner.ShowInTaskbar = $false
  $owner.StartPosition = 'CenterScreen'
  $owner.Size = New-Object System.Drawing.Size(1, 1)
  $owner.Opacity = 0
  $owner.Show()
  $owner.Activate()
  try {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = $Title
    $dlg.ShowNewFolderButton = $true
    if ($Initial -and (Test-Path -LiteralPath $Initial -PathType Container)) { $dlg.SelectedPath = $Initial }
    if ($dlg.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK -and $dlg.SelectedPath) {
      [System.IO.File]::WriteAllText($Out, $dlg.SelectedPath, (New-Object System.Text.UTF8Encoding($false)))
    }
  } finally {
    $owner.Close()
  }
}

try {
  switch ($Action) {
    'backup' { Invoke-Backup }
    'pick'   { Invoke-Pick }
  }
} catch {
  exit 1
}

<#
.SYNOPSIS
  Installs Brand Kit Importer 0.3.0 for the current Windows user.

.DESCRIPTION
  Double-click "Install Brand Kit Importer.cmd", in the folder above this one, to run this setup.

  It first lists everything it will install and asks before it changes anything. Then it:
    1. downloads Brand Kit Importer for this computer (Intel/AMD or Arm) from GitHub,
    2. checks that the download is complete and unchanged (SHA-256),
    3. installs it in your user folder, with Start menu and desktop shortcuts,
    4. checks that it works on this computer.
  If the computer has neither Microsoft Edge nor Google Chrome, it also installs Microsoft Edge.

  It needs no administrator rights, no Node.js and no GitHub Copilot. (Only installing Microsoft Edge, when it is
  missing, can make Windows ask for an administrator.)

  If this computer cannot download from GitHub, put the package next to "Install Brand Kit Importer.cmd" or this file,
  and the setup uses it:
  brandkit-importer-0.3.0-windows-x64.zip or brandkit-importer-0.3.0-windows-arm64.zip

.PARAMETER Yes
  Installs without asking, for IT and unattended use. If a browser is missing, this also accepts Microsoft Edge's terms.

.PARAMETER InstallDir
  The folder to install into. Default: %LOCALAPPDATA%\Programs\Brand Kit Importer

.PARAMETER NoShortcuts
  Creates no Start menu or desktop shortcut.
#>
[CmdletBinding()]
param(
  [switch]$Yes,
  [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Programs\Brand Kit Importer'),
  [switch]$NoShortcuts
)

$AppName = 'Brand Kit Importer'
$Version = '0.3.0'
$Page = 'https://github.com/alexusa75/Copilot/tree/master/BrandKit'
$DownloadFrom = 'https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0'
$Packages = @{
  x64   = @{ File = 'brandkit-importer-0.3.0-windows-x64.zip'; Sha256 = 'bcb33a0e1fc68194c4fccedd2ca1e75e4a028b576bbfc0790132b8a8433e9d3f'; DownloadMB = '43'; DiskMB = '116'; Computer = 'Intel or AMD' }
  arm64 = @{ File = 'brandkit-importer-0.3.0-windows-arm64.zip'; Sha256 = 'bfbd5b2a44831d132e9505609653fcd4a767d824f72405ef41d449821d280089'; DownloadMB = '39'; DiskMB = '104'; Computer = 'Arm' }
}

if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') {
  Write-Host ''
  Write-Host '  Your organization restricts PowerShell on this computer, so this setup cannot run. Nothing was changed.'
  Write-Host "  Install Brand Kit Importer by hand instead: $Page#download-by-hand"
  exit 2
}

$ErrorActionPreference = 'Stop'

function Write-Line([string]$Text = '') { Write-Host "  $Text" }
function Write-Heading([string]$Text) { Write-Host ''; Write-Host "  $Text" -ForegroundColor Cyan }
function Stop-Setup([string]$Message) { throw [InvalidOperationException]::new($Message) }

function Confirm-Choice([string]$Question) {
  if ($Yes) { return $true }
  for ($i = 0; $i -lt 3; $i++) {
    $answer = Read-Host "  $Question Type Y for yes or N for no, then press Enter"
    if ($answer -match '^\s*y') { return $true }
    if ($answer -match '^\s*n') { return $false }
  }
  return $false
}

# The processor Windows itself runs on, also when this window runs under emulation.
function Get-Processor {
  $name = (Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
  switch ($name) {
    'AMD64' { return 'x64' }
    'ARM64' { return 'arm64' }
    default { Stop-Setup "Brand Kit Importer needs 64-bit Windows; this computer reports $name. Nothing was changed." }
  }
}

function Get-WindowsName {
  try { return ((Get-CimInstance -ClassName Win32_OperatingSystem).Caption -replace '^Microsoft ', '').Trim() }
  catch { return 'Windows' }
}

# Looks where Brand Kit Importer itself looks for a browser.
function Find-Browser {
  $roots = @(${env:ProgramFiles(x86)}, $env:ProgramFiles, $env:ProgramW6432, $env:LOCALAPPDATA) | Where-Object { $_ } | Select-Object -Unique
  foreach ($browser in @(@('Microsoft Edge', 'Microsoft\Edge\Application\msedge.exe'), @('Google Chrome', 'Google\Chrome\Application\chrome.exe'))) {
    foreach ($root in $roots) {
      $file = Join-Path $root $browser[1]
      if (Test-Path -LiteralPath $file) { return "$($browser[0]) $((Get-Item -LiteralPath $file).VersionInfo.ProductVersion)" }
    }
  }
  return $null
}

function Test-AppFolder([string]$Path) {
  return (Test-Path -LiteralPath (Join-Path $Path 'app\dist\main.js')) -and (Test-Path -LiteralPath (Join-Path $Path "Start $AppName.cmd"))
}

function Get-InstalledVersion {
  $file = Join-Path $InstallDir 'app\package.json'
  if (-not (Test-Path -LiteralPath $file)) { return $null }
  return (Get-Content -LiteralPath $file -Raw | ConvertFrom-Json).version
}

# Right after Quit, the app needs a moment to close.
function Test-Running {
  for ($i = 0; $i -lt 5; $i++) {
    if (-not (Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith("$InstallDir\", [StringComparison]::OrdinalIgnoreCase) })) { return $false }
    Start-Sleep -Seconds 1
  }
  return $true
}

function Wait-UntilStopped {
  for ($i = 0; Test-Running; $i++) {
    if ($Yes -or $i -ge 10) { Stop-Setup "$AppName is running. Select Quit on its page (or close its window), then run this setup again. Nothing was changed." }
    Write-Line
    Write-Line "$AppName is running. Select Quit on its page, or close its window."
    if ((Read-Host '  Then press Enter here to continue, or type C to cancel') -match '^\s*c') { Stop-Setup 'You cancelled it. Nothing was changed.' }
  }
}

# Uses the Windows proxy settings, and shows how far the download is.
function Save-Download([string]$Url, [string]$File) {
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  if ([Net.WebRequest]::DefaultWebProxy) { [Net.WebRequest]::DefaultWebProxy.Credentials = [Net.CredentialCache]::DefaultCredentials }
  $response = $null; $source = $null; $target = $null
  try {
    $request = [Net.WebRequest]::Create($Url)
    $request.UserAgent = "BrandKitImporterSetup/$Version"
    $response = $request.GetResponse()
    $total = $response.ContentLength
    $source = $response.GetResponseStream()
    $target = [IO.File]::Create($File)
    $buffer = New-Object byte[] 262144
    $done = 0; $shown = -10
    while (($count = $source.Read($buffer, 0, $buffer.Length)) -gt 0) {
      $target.Write($buffer, 0, $count)
      $done += $count
      $percent = if ($total -gt 0) { [int][Math]::Floor(100 * $done / $total) } else { 0 }
      if ($percent -ge $shown + 10) { Write-Host -NoNewline "$(if ($shown -lt 0) { '        ' })$percent% "; $shown = $percent }
    }
    Write-Host ''
  } finally {
    foreach ($item in @($target, $source, $response)) { if ($item) { $item.Dispose() } }
  }
}

# Get-FileHash is not found when a program started from PowerShell 7 runs this script, so .NET does the work.
function Get-Sha256([string]$File) {
  $stream = [IO.File]::OpenRead($File)
  $hash = New-Object Security.Cryptography.SHA256CryptoServiceProvider
  try { return [BitConverter]::ToString($hash.ComputeHash($stream)).Replace('-', '') }
  finally { $hash.Dispose(); $stream.Dispose() }
}

# Antivirus programs can hold new files for a moment, so a move is tried again before it fails.
function Move-Folder([string]$From, [string]$To) {
  for ($i = 1; ; $i++) {
    try { [IO.Directory]::Move($From, $To); return }
    catch { if ($i -ge 10) { throw }; Start-Sleep -Seconds 1 }
  }
}

function New-Shortcut([string]$Folder) {
  $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $Folder "$AppName.lnk"))
  $shortcut.TargetPath = Join-Path $InstallDir "Start $AppName.cmd"
  $shortcut.WorkingDirectory = $InstallDir
  $shortcut.Description = 'Import images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit'
  $shortcut.Save()
}

function Install-Edge {
  Write-Line '      Installing Microsoft Edge...'
  try {
    $options = @('install', '--id', 'Microsoft.Edge', '--exact', '--source', 'winget')
    if ($Yes) { $options += @('--silent', '--accept-package-agreements', '--accept-source-agreements') }
    & winget.exe @options | Out-Host
  } catch { Write-Line "      $($_.Exception.Message)" }
  if (-not (Find-Browser)) { Write-Line '      Microsoft Edge could not be installed automatically. Get it from https://www.microsoft.com/edge/download' }
}

$work = $null
try {
  $InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir).TrimEnd('\')
  $package = $Packages[(Get-Processor)]
  $browser = Find-Browser
  $winget = [bool](Get-Command winget.exe -ErrorAction SilentlyContinue)
  $installed = $null
  if (Test-Path -LiteralPath $InstallDir) {
    if (Test-AppFolder $InstallDir) { $installed = Get-InstalledVersion }
    elseif (Get-ChildItem -LiteralPath $InstallDir -Force | Select-Object -First 1) {
      Stop-Setup "The folder $InstallDir already holds something else. Nothing was changed. Choose another folder with -InstallDir."
    }
  }

  Write-Host ''
  Write-Host "  $AppName $Version setup" -ForegroundColor White
  Write-Line "This computer: $(Get-WindowsName), $($package.Computer) processor"
  Write-Line 'A community tool, provided as is. It is not a Microsoft product.'

  Write-Heading 'WHAT WILL BE INSTALLED'
  $number = 1
  Write-Line "$number. $AppName $Version for Windows ($($package.Computer))"
  Write-Line '     What it does   Imports images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit'
  Write-Line "     Download       $($package.DownloadMB) MB from GitHub (alexusa75/Copilot), checked with SHA-256"
  Write-Line "     Folder         $InstallDir ($($package.DiskMB) MB)"
  Write-Line '     It includes these, which stay in its folder and change nothing else on this computer:'
  Write-Line '       - Node.js 26.15.1 (Node.js project, MIT license): runs the app'
  Write-Line '       - playwright-core 1.65.2 (Microsoft, Apache 2.0 license): opens the Microsoft sign-in window'
  Write-Line '       - zod 4.6.7 (open source, MIT license): checks data'
  if (-not $NoShortcuts) { $number++; Write-Line "$number. Shortcuts to $AppName in the Start menu and on the desktop" }
  if (-not $browser -and $winget) {
    $number++
    Write-Line "$number. Microsoft Edge, because this computer has neither Microsoft Edge nor Google Chrome"
    Write-Line '     What it does   Shows the Microsoft sign-in window'
    Write-Line '     From           Microsoft, through winget. Windows may ask an administrator to approve it.'
  }
  if (-not $browser -and -not $winget) {
    Write-Heading 'WHAT YOU NEED TO INSTALL YOURSELF'
    Write-Line 'Microsoft Edge or Google Chrome, for the Microsoft sign-in window. This computer has neither, and it does not'
    Write-Line 'have winget, so this setup cannot install one. Get Microsoft Edge: https://www.microsoft.com/edge/download'
  }

  Write-Heading 'ALREADY ON THIS COMPUTER'
  if ($browser) { Write-Line "$browser, used for the Microsoft sign-in window. Nothing to install." }
  if ($installed) { Write-Line "$AppName $installed. It will be replaced; your sign-in, settings and import records are kept." }
  if (-not $browser -and -not $installed) { Write-Line "Nothing that $AppName needs." }

  Write-Heading 'NOT NEEDED'
  Write-Line 'Administrator rights, Node.js, GitHub Copilot or a GitHub account.'
  Write-Host ''
  if (-not (Confirm-Choice 'Install now?')) { Write-Line 'Nothing was installed or changed.'; exit 0 }
  Wait-UntilStopped

  $parent = Split-Path -Parent $InstallDir
  New-Item -ItemType Directory -Force -Path $parent | Out-Null
  $work = Join-Path $parent ".brandkit-setup-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
  New-Item -ItemType Directory -Path $work | Out-Null

  Write-Host ''
  $file = @((Split-Path -Parent $PSScriptRoot), $PSScriptRoot) | ForEach-Object { Join-Path $_ $package.File } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
  if ($file) { Write-Line "[1/4] Using $file" }
  else {
    Write-Line "[1/4] Downloading $($package.File) ($($package.DownloadMB) MB)..."
    $file = Join-Path $work $package.File
    try { Save-Download "$DownloadFrom/$($package.File)" $file }
    catch {
      Stop-Setup "The download did not work: $($_.Exception.GetBaseException().Message) Nothing was changed. Check the internet connection and try again. If your network blocks this, download $($package.File) in your browser, put it next to Install Brand Kit Importer and run this setup again."
    }
  }

  Write-Line '[2/4] Checking that the download is complete and unchanged (SHA-256)...'
  $actual = Get-Sha256 $file
  if ($actual -ne $package.Sha256) {
    Stop-Setup "$($package.File) is not the expected file, so it was not used and nothing was changed. If it is next to Install Brand Kit Importer, delete it. Then run this setup again. (Expected SHA-256 $($package.Sha256), got $($actual.ToLowerInvariant()).)"
  }

  Write-Line '[3/4] Installing...'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::ExtractToDirectory($file, (Join-Path $work 'new'))
  $new = Join-Path $work "new\$AppName"
  if (-not (Test-AppFolder $new)) { Stop-Setup 'The package does not hold the expected files. Nothing was changed.' }
  $previous = Join-Path $work 'previous'
  if (Test-Path -LiteralPath $InstallDir) { Move-Folder $InstallDir $previous }
  try { Move-Folder $new $InstallDir }
  catch {
    if (Test-Path -LiteralPath $previous) { Move-Folder $previous $InstallDir }
    throw
  }
  if (-not $NoShortcuts) {
    try { foreach ($folder in 'Programs', 'DesktopDirectory') { New-Shortcut ([Environment]::GetFolderPath($folder)) } }
    catch { Write-Line "      A shortcut could not be created. Start $AppName from its folder instead: $InstallDir" }
  }
  if (-not $browser -and $winget) { Install-Edge }

  Write-Line '[4/4] Checking that it works on this computer...'
  $ready = $false
  try {
    & (Join-Path $InstallDir 'runtime\node.exe') --use-system-ca (Join-Path $InstallDir 'app\dist\main.js') doctor | ForEach-Object { Write-Line "      $_" }
    $ready = $LASTEXITCODE -eq 0
  } catch {
    Write-Line "      $($_.Exception.Message)"
    Write-Line '      Windows did not let the app start. Your organization may only allow approved apps: ask IT to allow'
    Write-Line "      $(Join-Path $InstallDir 'runtime\node.exe') (signed by OpenJS Foundation)."
  }

  Write-Host ''
  if ($ready) { Write-Host "  Done. $AppName $Version is installed." -ForegroundColor Green }
  else { Write-Host "  $AppName $Version is installed, but it is not ready yet: see the messages above." -ForegroundColor Yellow }
  if ($NoShortcuts) { Write-Line "Start it with:   $(Join-Path $InstallDir "Start $AppName.cmd")" }
  else { Write-Line "Start it from:   the Start menu or the desktop ($AppName)" }
  Write-Line "Guide and help:  $Page"
  if (-not $ready) { exit 3 }
  if (-not $Yes) {
    Write-Host ''
    if (Confirm-Choice 'Start it now?') { Start-Process -FilePath (Join-Path $InstallDir "Start $AppName.cmd") -WorkingDirectory $InstallDir }
  }
  exit 0
} catch {
  Write-Host ''
  Write-Host "  The setup stopped. $($_.Exception.Message)" -ForegroundColor Red
  Write-Line "You can also install it by hand: $Page#download-by-hand"
  exit 2
} finally {
  if ($work -and (Test-Path -LiteralPath $work)) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

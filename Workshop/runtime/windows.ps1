# Local only. Build in a new QA directory. Install replaces the whole tested directory or restores its predecessor.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Build','Install')][string]$Mode,
    [Parameter(Mandatory=$true)][string]$Stage,
    [string]$Godot
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$game = Join-Path $root 'Game'
$builds = Join-Path $root 'Builds'
$qa = Join-Path $builds 'QA'
$stageDir = [IO.Path]::GetFullPath($Stage).TrimEnd('\')
$windows = Join-Path $stageDir 'Windows'
$target = Join-Path $builds 'Windows'
$validation = Join-Path $stageDir 'validated.json'
$executable = Join-Path $windows 'Tidewatch.exe'
$pack = Join-Path $windows 'Tidewatch.pck'
$readme = '开始游戏.txt'
$set = @('Tidewatch.exe','Tidewatch.pck',$readme,'Godot-LICENSE.txt')
$version = [regex]::Match([IO.File]::ReadAllText((Join-Path $game 'project.godot')),'config/version="([\d.]+)"').Groups[1].Value
if (!$version -or !$stageDir.StartsWith($qa+'\',[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Use a new staging directory below Builds/QA.'
}

function Assert-LocalDirectory([string]$Path) {
    $current = [IO.Path]::GetFullPath($Path)
    if (!$current.StartsWith($root+'\',[StringComparison]::OrdinalIgnoreCase)) { throw "Outside the project $current" }
    while ($current -ne $root) {
        if (Test-Path -LiteralPath $current) {
            $dir = Get-Item -LiteralPath $current -Force
            if (!$dir.PSIsContainer -or ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw "Expected a normal project directory at $current"
            }
        }
        $current = [IO.Path]::GetDirectoryName($current)
    }
}

function Get-TrialFiles([string]$Path) {
    $names = @(Get-ChildItem -LiteralPath $Path -Force | ForEach-Object Name)
    if (Compare-Object $set $names) { throw "Unexpected Windows package contents at $Path" }
    $hashes = [ordered]@{}
    foreach ($name in $set) {
        $file = Get-Item -LiteralPath (Join-Path $Path $name)
        if ($file.PSIsContainer -or !$file.Length -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Invalid $name" }
        $hashes[$name] = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    }
    return $hashes
}

function Invoke-TrialCheck([string]$Name,[string]$Tool,[string[]]$Parameters,[string]$Expected='') {
    $log = Join-Path $stageDir ($Name+'.log')
    $out = Join-Path $stageDir ($Name+'.stdout.log')
    $err = Join-Path $stageDir ($Name+'.stderr.log')
    $quoted = @('--log-file', $log) + $Parameters | ForEach-Object { '"' + $_ + '"' }
    $process = Start-Process -FilePath $Tool -ArgumentList $quoted -WorkingDirectory $stageDir -WindowStyle Hidden -RedirectStandardOutput $out -RedirectStandardError $err -PassThru
    if (!$process.WaitForExit(180000)) { throw "$Name did not finish. See $log" }
    $process.WaitForExit()
    $lines = @(Get-Content -LiteralPath $log,$out,$err -Encoding UTF8)
    if ($process.ExitCode -ne 0 -or ($lines -match 'SCRIPT ERROR|^ERROR:|^FAIL |^WARNING:') -or ($Expected -and !($lines -match $Expected))) {
        $lines | Select-Object -Last 16 | Write-Host
        throw "$Name failed. See $log"
    }
    Write-Host "$Name passed"
    if ($Expected) { $lines | Where-Object { $_ -match $Expected } | Select-Object -First 1 | Write-Host }
}

function Assert-TrialVersion([string]$Path,$Info) {
    if ($Info.version -ne $version) { throw 'Unverified build version.' }
    $hashes = Get-TrialFiles $Path
    foreach ($name in $set) {
        if ($hashes[$name] -ne $Info.files.$name) { throw "Changed after validation $name" }
    }
}

Assert-LocalDirectory $windows
Assert-LocalDirectory $target
if ($Mode -eq 'Build') {
    if ((Test-Path -LiteralPath $validation) -or (Test-Path -LiteralPath $windows)) { throw 'Use a fresh staging folder.' }
    if (!$Godot) { $Godot = (Get-Command 'Godot*_console.exe' | Select-Object -First 1).Source }
    [IO.Directory]::CreateDirectory($windows) | Out-Null
    $manual = Join-Path $PSScriptRoot $readme
    if (![IO.File]::ReadAllText($manual).Contains('v'+$version)) { throw 'Update the packaged instructions.' }
    Copy-Item -LiteralPath $manual -Destination $windows
    Invoke-TrialCheck 'notices' $Godot @('--headless','--path',$game,'-s','res://tests/notices.gd','--',$windows)
    Invoke-TrialCheck 'export' $Godot @('--headless','--path',$game,'--export-release','Windows Desktop',$executable)
    $hashes = Get-TrialFiles $windows
    Invoke-TrialCheck 'smoke' $executable @('--windowed','--position','5100,300','--audio-driver','Dummy','--quit-after','600','--','--check-game') 'Export smoke: true'
    $play = Join-Path $game 'tests/playthrough.gd'
    $base = @('--headless','--main-pack',$pack,'--quit-after','1400','-s',$play)
    Invoke-TrialCheck 'king' $Godot ($base+@('--','--king')) 'Playthrough King success=true'
    Invoke-TrialCheck 'queen' $Godot ($base+@('--','--coast')) 'Playthrough Queen success=true'
    $result = [ordered]@{version=$version; files=$hashes}
    $result | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $validation -Encoding UTF8
    Write-Host "Validated $version at $windows"
    return
}

$verified = Get-Content -LiteralPath $validation -Encoding UTF8 -Raw | ConvertFrom-Json
Assert-TrialVersion $windows $verified
$backup = Join-Path $stageDir ('previous-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
Assert-LocalDirectory $backup
if (Test-Path -LiteralPath $backup) { throw 'Backup already exists.' }
$hadTrial = Test-Path -LiteralPath $target -PathType Container
if ($hadTrial) {
    if (Get-Process -Name 'Tidewatch' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq (Join-Path $target 'Tidewatch.exe') }) {
        throw 'Tidewatch is running. Local installation was left unchanged.'
    }
    # Never accept a partial set or move unrelated files out of the player's folder.
    $null = Get-TrialFiles $target
    foreach ($name in $set) {
        $test = [IO.File]::Open((Join-Path $target $name),[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::None)
        $test.Dispose()
    }
}
$previousMoved = $false
$newMoved = $false
try {
    if ($hadTrial) {
        [IO.Directory]::Move($target,$backup)
        $previousMoved = $true
    }
    [IO.Directory]::Move($windows,$target)
    $newMoved = $true
    Assert-TrialVersion $target $verified
} catch {
    if ($newMoved) { [IO.Directory]::Move($target,$windows) }
    if ($previousMoved) { [IO.Directory]::Move($backup,$target) }
    throw
}
Write-Host "Installed $version in $target"
if ($previousMoved) { Write-Host "Previous build remains at $backup" }

# Запуск: play.ps1 stop | attention
param([ValidateSet('stop', 'attention')][string]$Mode = 'stop')
$ErrorActionPreference = 'Stop'
try {
    $SoundVolume = 700
    $SoundMaxDurationSec = 15
    . (Join-Path $PSScriptRoot 'config.ps1')
    Add-Type -Path (Join-Path $PSScriptRoot 'SoundPlayer.cs')

    # самый недавно добавленный mp3 из папки режима
    $mp3 = Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot $Mode) -Filter *.mp3 |
        Sort-Object CreationTime -Descending | Select-Object -First 1
    if (-not $mp3) { throw "В папке $Mode нет mp3" }

    [SoundPlayer]::Play($mp3.FullName, $SoundVolume, $SoundMaxDurationSec)
}
catch {
    Add-Content (Join-Path $PSScriptRoot 'error.log') "$(Get-Date -Format s) [$Mode] $_" -Encoding UTF8
}

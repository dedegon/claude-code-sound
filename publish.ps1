# Собирает твою рабочую настройку в эту папку и отправляет на GitHub
param([Parameter(Mandatory = $true)][string]$RepoUrl)
$ErrorActionPreference = 'Stop'
$root = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$src  = Join-Path $root 'sounds'
Set-Location $PSScriptRoot

New-Item -ItemType Directory -Force 'sounds\stop', 'sounds\attention' | Out-Null
Copy-Item (Join-Path $src 'play.ps1'), (Join-Path $src 'SoundPlayer.cs'), (Join-Path $src 'config.ps1') 'sounds' -Force
foreach ($e in 'stop', 'attention') {
    Remove-Item "sounds\$e\*.mp3"
    Copy-Item (Join-Path $src "$e\*.mp3") "sounds\$e"
}

if (-not (Test-Path '.git')) { git init }
git add .
git commit -m "Звуковые оповещения Claude Code"
git branch -M main
if ((git remote) -contains 'origin') { git remote set-url origin $RepoUrl } else { git remote add origin $RepoUrl }
git push -u origin main
if ($LASTEXITCODE -ne 0) { Write-Warning "Отправить не удалось, смотри сообщение git выше" }
else { Write-Host "Залито на $RepoUrl" -ForegroundColor Green }

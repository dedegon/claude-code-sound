# Установка звуковых оповещений Claude Code из этой папки
$ErrorActionPreference = 'Stop'
$root = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$dir  = Join-Path $root 'sounds'
New-Item -ItemType Directory -Force (Join-Path $dir 'stop'), (Join-Path $dir 'attention') | Out-Null

# код проигрывателя обновляем всегда
Copy-Item (Join-Path $PSScriptRoot 'sounds\play.ps1'), (Join-Path $PSScriptRoot 'sounds\SoundPlayer.cs') $dir -Force
# настройки не перезаписываем, если уже есть
if (-not (Test-Path (Join-Path $dir 'config.ps1'))) { Copy-Item (Join-Path $PSScriptRoot 'sounds\config.ps1') $dir }
# мелодии копируем только в пустые папки
foreach ($e in 'stop', 'attention') {
    if (-not (Get-ChildItem (Join-Path $dir $e) -Filter *.mp3)) {
        Copy-Item (Join-Path $PSScriptRoot "sounds\$e\*.mp3") (Join-Path $dir $e)
    }
}

# ---------- хуки в settings.json ----------
$settings = Join-Path $root 'settings.json'
$json = [pscustomobject]@{}
if (Test-Path $settings) {
    Copy-Item $settings "$settings.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    $text = Get-Content $settings -Raw -Encoding UTF8
    if ($text.Trim()) { $json = $text | ConvertFrom-Json }
}
if (-not $json.hooks) { $json | Add-Member hooks ([pscustomobject]@{}) -Force }

$play = (Join-Path $dir 'play.ps1')
function Set-SoundHook($name, $kind, $matcher) {
    # убираем старые звуковые хуки, чужие оставляем
    $keep = @($json.hooks.$name | Where-Object {
        $_ -and (ConvertTo-Json $_ -Depth 10) -notmatch 'WMPlayer|SoundPlayer|play\.ps1'
    })
    $entry = [ordered]@{}
    if ($matcher) { $entry.matcher = $matcher }
    $entry.hooks = @(@{
        type    = 'command'
        command = 'powershell.exe'
        args    = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $play, $kind)
        async   = $true
    })
    $json.hooks | Add-Member $name @($keep + [pscustomobject]$entry) -Force
}
Set-SoundHook 'Stop' 'stop' $null
Set-SoundHook 'Notification' 'attention' 'permission_prompt|elicitation_dialog'

[IO.File]::WriteAllText($settings, (ConvertTo-Json $json -Depth 20), (New-Object Text.UTF8Encoding $false))

Write-Host "Готово: $dir. Сейчас должен сыграть сигнал." -ForegroundColor Green
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $play stop
Write-Host "Перезапусти Claude Code и проверь /hooks"

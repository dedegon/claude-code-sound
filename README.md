# Звуковые оповещения Claude Code (Windows)

## Установка

Если нет Git: `winget install --id Git.Git -e`, потом открыть PowerShell заново.

```
git clone https://github.com/dedegon/claude-code-sound.git "$env:USERPROFILE\claude-code-sound"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\claude-code-sound\install.ps1"
```

## Обновить

```
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\claude-code-sound\publish.ps1" -RepoUrl https://github.com/dedegon/claude-code-sound.git
```

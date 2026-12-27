# Звуковые оповещения Claude Code (Windows)

## Установка на новом ПК (PowerShell)

Если нет Git: `winget install --id Git.Git -e`, потом открыть PowerShell заново.

```
git clone https://github.com/Bibka-AW/claude-code-sound.git "$env:USERPROFILE\claude-code-sound"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\claude-code-sound\install.ps1"
```

## Обновить копию на GitHub после изменений

```
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\claude-code-sound\publish.ps1" -RepoUrl https://github.com/Bibka-AW/claude-code-sound.git
```

param([switch]$SkipPath)

$ErrorActionPreference = 'Stop'
$binDir = Join-Path $env:USERPROFILE '.local\bin'
New-Item -ItemType Directory -Force -Path $binDir | Out-Null
Copy-Item -Force (Join-Path $PSScriptRoot 'bin\claude-account') (Join-Path $binDir 'claude-account')
Write-Host "installed $binDir\claude-account"

$gitBash = @("$env:ProgramFiles\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $gitBash) { Write-Warning 'Git for Windows (Git Bash) was not found; claude-account needs it. Install it from https://git-scm.com/download/win' }

if (-not $SkipPath) {
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($userPath -split ';') -notcontains $binDir) {
        [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $binDir), 'User')
        Write-Host "added $binDir to your user PATH - open a new terminal"
    }
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { Write-Host "note: 'claude' is not on PATH yet; install Claude Code first (https://claude.com/claude-code)" }
Write-Host 'next: claude-account add <name> <token>   (run it in Git Bash)'

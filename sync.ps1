# Mirror the live agent config into this dotfiles repo, then commit and push.
#
# Only the files named in $files are copied (allowlist). Anything else in
# ~/.config/opencode stays private - especially service.json and auth files.
#
# Usage:
#   .\sync.ps1                                  # default commit message
#   .\sync.ps1 -Message "Add speed rules"       # custom commit message

param(
    [string]$Message = "Sync agent config"
)

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$live = Join-Path $env:USERPROFILE '.config\opencode'

$gitDir = Join-Path $env:LOCALAPPDATA 'Programs\MinGit\cmd'
$ghDir  = 'C:\Program Files\GitHub CLI'
$env:Path = "$gitDir;$ghDir;$env:Path"

# allowlist: live file -> name in this repo
$files = [ordered]@{
    (Join-Path $live 'AGENTS.md')          = 'AGENTS.md'
    (Join-Path $live 'bin\publish.ps1')    = 'publish.ps1'
}

foreach ($src in $files.Keys) {
    if (-not (Test-Path $src)) { throw "Missing source file: $src" }
    Copy-Item $src (Join-Path $repo $files[$src]) -Force
    Write-Host "copied  $($files[$src])"
}

Push-Location $repo
try {
    # git writes harmless warnings (e.g. LF -> CRLF) to stderr. With
    # ErrorActionPreference = 'Stop', PowerShell turns those into terminating
    # errors, which killed this script before it could commit. Keep git output
    # non-terminating here.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'

    git add -A 2>&1 | Out-Host
    $staged = git diff --cached --name-only 2>&1
    if (-not $staged) {
        Write-Host 'Nothing changed - nothing to push.'
        return
    }
    git commit -m $Message 2>&1 | Out-Host
    git push origin HEAD 2>&1 | Out-Host
    $url = git remote get-url origin 2>&1
    Write-Host "pushed  $url"

    $ErrorActionPreference = $previous
}
finally {
    Pop-Location
}

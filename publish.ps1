<#
  publish.ps1 - put the current folder on GitHub as a PUBLIC repo (or push to an existing one).

  Safety: refuses to commit/push files that look like secrets (keys, tokens, .env, passwords).
  The agent must still review content for personal/sensitive data; this scan is a backstop.

  Examples:
    .\publish.ps1 -Path . -Name budget-tracker -Description "Track monthly spending"
    .\publish.ps1 -Path . -Name budget-tracker -Reuse go2devink-web/budget-tracker
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Path,
  [Parameter(Mandatory = $true)][ValidatePattern('^[a-z0-9][a-z0-9._-]*$')][string]$Name,
  [string]$Description = "",
  [string]$Reuse = "",
  # Only for confirmed false positives after reviewing the file. Never to bypass a real secret.
  [switch]$AllowSensitive
)

# Native tools write progress to stderr; 'Continue' keeps that from becoming a fatal error.
$ErrorActionPreference = 'Continue'

function Resolve-Tool([string]$cmd, [string]$fallback) {
  $c = Get-Command $cmd -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  if (Test-Path $fallback) { return $fallback }
  throw "Could not find '$cmd'. Install it or add it to PATH."
}

function Test-SensitiveTree([string]$root, [string[]]$files) {
  $nameBlock = '(^|/)(\.env|\.env\.(local|dev|development|prod|production|test))$|(^|/)(\.netrc|\.npmrc|id_rsa|id_ed25519|credentials(\.json)?)$|\.(pem|key|pfx|p12|keystore|jks)$'
  $patterns = @(
    @{ Name = 'GitHub token';         Regex = 'gh[pousr]_[A-Za-z0-9]{20,}' },
    @{ Name = 'GitHub fine-grained';  Regex = 'github_pat_[A-Za-z0-9_]{20,}' },
    @{ Name = 'AWS access key';       Regex = 'AKIA[0-9A-Z]{16}' },
    @{ Name = 'Private key';          Regex = '-----BEGIN (RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY-----' },
    @{ Name = 'OpenAI-style key';     Regex = 'sk-[A-Za-z0-9_-]{20,}' },
    @{ Name = 'Stripe live key';      Regex = 'sk_live_[A-Za-z0-9]{20,}' },
    @{ Name = 'Slack token';          Regex = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
    @{ Name = 'Google API key';       Regex = 'AIza[0-9A-Za-z_-]{35}' },
    @{ Name = 'JWT';                  Regex = 'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' },
    @{ Name = 'Password/secret assignment'; Regex = '(?i)(password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token)\s*[:=]\s*[''"][^''"]{8,}[''"]' }
  )
  $placeholders = '(?i)(example|placeholder|your[_-]|changeme|dummy|sample|xxxx|todo|redacted|replace[_-]?me|\*\*\*)'
  $hits = New-Object System.Collections.Generic.List[string]

  foreach ($rel in $files) {
    $rel = $rel.Trim()
    if (-not $rel) { continue }
    if ($rel -match $nameBlock) { $hits.Add("$rel  [sensitive filename]"); continue }

    $full = Join-Path $root $rel
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    $info = Get-Item -LiteralPath $full
    if ($info.Length -gt 2MB) { continue }

    $text = [System.IO.File]::ReadAllText($full)
    if ($text.IndexOf([char]0) -ge 0) { continue }   # skip binary

    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
      $lineNo++
      foreach ($p in $patterns) {
        if ($line -match $p.Regex) {
          if ($p.Name -eq 'Password/secret assignment' -and $line -match $placeholders) { continue }
          $hits.Add("${rel}:$lineNo  [$($p.Name)]")
        }
      }
    }
  }
  return $hits
}

$git = Resolve-Tool 'git' (Join-Path $env:LOCALAPPDATA 'Programs\MinGit\cmd\git.exe')
$gh  = Resolve-Tool 'gh'  'C:\Program Files\GitHub CLI\gh.exe'

# gh shells out to git; both must be on PATH for repo detection.
$env:Path = "$(Split-Path $git);$(Split-Path $gh);$env:Path"

if (-not (Test-Path $Path)) { throw "Folder not found: $Path" }
Push-Location $Path
try {
  & $gh auth status *> $null
  if ($LASTEXITCODE -ne 0) { throw "gh is not logged in. Run: gh auth login" }

  $login = (& $gh api user --jq .login).Trim()
  if (-not $login) { throw "Could not read the GitHub login." }

  $repo = $null
  if ($Reuse) { $repo = $Reuse }
  else {
    & $gh repo view "$login/$Name" --json name *> $null
    if ($LASTEXITCODE -eq 0) { $repo = "$login/$Name" }
  }

  if (-not (Test-Path '.git')) { & $git init -b main | Out-Null }

  if (-not (Test-Path '.gitignore')) {
    @('.env', '.env.*', '!.env.example', '!.env.sample', '!.env.template',
      '*.key', '*.pem', '*.pfx', '*.p12', 'node_modules/', '__pycache__/',
      '.DS_Store', 'Thumbs.db') |
      Set-Content -Path '.gitignore' -Encoding utf8
  }
  if (-not (Test-Path 'README.md')) {
    "# $Name`r`n`r`n$Description`r`n" | Set-Content -Path 'README.md' -Encoding utf8
  }

  & $git add -A

  # --- Safety gate: inspect what is actually staged, by content. ---
  $staged = @(& $git diff --cached --name-only --diff-filter=ACMR)
  $hits = Test-SensitiveTree (Get-Location).Path $staged
  if ($hits.Count -gt 0) {
    if ($AllowSensitive) {
      Write-Warning "Sensitive-looking content allowed by -AllowSensitive:"
      $hits | ForEach-Object { Write-Warning "  $_" }
    }
    else {
      $msg = "Refusing to publish. Remove/redact these first:`n" + (($hits | ForEach-Object { "  $_" }) -join "`n") +
             "`n`nIf a hit is a confirmed false positive, review it and re-run with -AllowSensitive."
      throw $msg
    }
  }

  & $git diff --cached --quiet
  if ($LASTEXITCODE -ne 0) {
    & $git commit -m "Update $Name" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "git commit failed" }
  }

  if ($repo) {
    $hasOrigin = (& $git remote) -contains 'origin'
    if (-not $hasOrigin) { & $git remote add origin "https://github.com/$repo.git" }
    & $git push -u origin HEAD
    if ($LASTEXITCODE -ne 0) { throw "git push failed (remote may have unrelated history; pull/rebase, then retry)" }
    $url = (& $gh repo view $repo --json url --jq .url).Trim()
  }
  else {
    & $gh repo create $Name --public --description $Description --source . --remote origin --push
    if ($LASTEXITCODE -ne 0) { throw "gh repo create failed" }
    $url = (& $gh repo view "$login/$Name" --json url --jq .url).Trim()
  }

  Write-Output "Published: $url"
}
finally {
  Pop-Location
}

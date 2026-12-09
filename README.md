# Dotfiles

Public record of the **agent and tooling setup** on this machine: the global
rules every thread follows, the publishing helper, and the deploy setup.

## What this gives you

- **One rulebook for every thread.** `AGENTS.md` lives in
  `~/.config/opencode/AGENTS.md`, so every new session starts with the same
  expectations: publish work publicly, commit as you go, protect secrets, and
  explain things plainly.
- **A public repo per thread.** Anything that creates or changes files gets a
  public GitHub repo. Later threads on the same project reuse that repo instead
  of making duplicates.
- **A safety filter.** `publish.ps1` inspects staged file contents and refuses
  obvious secrets (tokens, keys, `.env` files, passwords) before anything is
  pushed. The agent is also required to review content for personal data.
- **Cloudflare deploys on request.** Wrangler is installed and authenticated, so
  "deploy this" can go straight to Cloudflare Pages or Workers.

## Files

| File | Purpose |
| --- | --- |
| `AGENTS.md` | Copy of the global rules every thread follows. |
| `publish.ps1` | Publishes the current folder to a new or existing public repo. |
| `sync.ps1` | Copies the live config files here, then commits and pushes. |
| `WORKLOG.md` | Running log of what changed in each session. |

## How publishing works

```powershell
# New repo
.\publish.ps1 -Path . -Name my-project -Description "What it does"

# Existing repo
.\publish.ps1 -Path . -Name my-project -Reuse <owner>/my-project
```

The script initializes git, adds a safe `.gitignore` and `README.md` if missing,
scans for secrets, commits, creates the public repo if needed, and pushes.

## Config changes get recorded too

Editing the rules, the publishing helper, or any other setup file is work, so it
lands here in the same session:

```powershell
.\sync.ps1 -Message "Add speed rules"
```

`sync.ps1` copies only an **allowlist** of files (`AGENTS.md`, `publish.ps1`)
from `~/.config/opencode`, then commits and pushes. Bulk-copying that folder is
never allowed: `service.json` and the auth files hold a password and login
tokens and stay out of git.

## Tools installed for this

- **Git** (portable MinGit) — records changes.
- **GitHub CLI (`gh`)** — already logged in; creates repos and pushes.
- **Wrangler** — deploys sites and APIs to Cloudflare.

## Safety

Repos are public. No tokens, keys, passwords, `.env` files, or personal data are
committed. If something sensitive ever slips in, it is treated as exposed and
rotated, not just deleted.

## Status

Working. Setup completed 2026-12-09.

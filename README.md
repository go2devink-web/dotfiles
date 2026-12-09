# Global Agents Setup

This repo is the public record of setting up a **global `AGENTS.md`** plus the
tooling that keeps every piece of work public, committed, and deployable.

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

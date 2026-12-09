# Worklog

## 2026-12-09 — Initial setup

- Created global rules at `~/.config/opencode/AGENTS.md`:
  public repo per thread, reuse similar repos, commit/push as work happens,
  README + WORKLOG in every repo, agent-owned privacy filter, quiet teaching.
- Installed portable Git (MinGit 2.56.1) because no git was present.
- Verified GitHub CLI auth (`gh auth status`) and wired it as git's credential helper.
- Set global git identity from the GitHub account.
- Added `publish.ps1` with a content-based secret scanner.
- Installed Wrangler 4.172.1 and completed Cloudflare OAuth login.
- Added deployment rules: Cloudflare Pages for static sites, Workers for APIs.
- Published this repo at https://github.com/go2devink-web/dotfiles.
- Fixed `publish.ps1`: prepend the git/gh folders to PATH so `gh` can detect the repo.

Next: use the setup on a real thread and confirm the first project repo.

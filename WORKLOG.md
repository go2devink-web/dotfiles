# Worklog

## 2026-12-09 - Speed rules + config changes now get mirrored

- Added a **Speed first** section to `AGENTS.md`: start work in the same turn,
  near-zero questions, smallest working version first, batch parallel calls,
  timebox stuck steps, never go silent, stop at good, short replies.
- Definition of done gained item 5 ("it was quick") and an instruction to run
  all steps in one pass without asking for confirmation.
- Added rule 6 under the public track record: config/dotfile edits are also
  published here, in the same session.
- Added `sync.ps1`: copies an allowlist (`AGENTS.md`, `publish.ps1`) from
  `~/.config/opencode`, commits, pushes. Never copies `service.json` or auth.
- `service.json` added to `.gitignore` as a backstop.

## 2026-12-09 - Initial setup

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

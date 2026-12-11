# Work machine setup

The work-only pieces are not in this repo. They hold company details and
credentials. This page lists what they are and how to rebuild them. The generic
parts, such as `workspace`, `devwin` and the `ticket-notes` skill, come from
`./install`.

## What lives only on the work machine

| Item | Where | What it does |
| ---- | ----- | ------------ |
| `work_env/extra_config.zsh` | `~/.oh-my-zsh/custom/work_env/` | Environment variables: `JIRA_URL`, `TICKET_NOTES_DIR`, `PR_TEMPLATE_NOTE` |
| `work_env/functions.zsh` | `~/.oh-my-zsh/custom/work_env/` | Ticket and worktree commands (see below) |
| `start-ticket` skill | `~/.claude/skills/start-ticket/` | Kicks off a ticket: read it, research, plan, build |
| `obie-pr-review` skill | `~/.claude/skills/obie-pr-review/` | `pr-review` plus the ticket and deploy rules |
| `triage-sentry-errors` skill | `~/.claude/skills/triage-sentry-errors/` | Ranks recent Sentry errors |
| MCP servers `atlassian`, `sentry` | `~/.claude.json` (user scope) | Jira and Sentry access for Claude |
| `synced/` in the skills folder | `~/.claude/skills/synced/` | Created by Claude Code itself; ignore it |

The `my-pr` skill and the `PR template` note it reads are not work-only: the skill is in this repo, and the note lives in your notes vault. Only the note's path is set here.

`./install` loads every `*.zsh` file in `work_env/`, so the order of files
doesn't matter. Skills are linked one at a time, so untracked skills can sit
beside the linked ones.

## Rebuild steps

1. Run `./install`, then add the git identity from the README (`~/.gitconfig_local`).
2. Install the tools the work functions call: `git-town`, `kitty`, `yabai`, the
   Heroku CLI (log in with `heroku login`), Node through `nvm`, and `yarn`.
3. Clone the work repos. Keep each main checkout at `~/projects/<repo>`.
   Worktrees go beside them as `~/projects/<prefix>_<TICKET>_<description>`.
4. Create `~/.oh-my-zsh/custom/work_env/extra_config.zsh`:

   ```zsh
   export JIRA_URL='https://<your-site>.atlassian.net/'
   export TICKET_NOTES_DIR="$HOME/Documents/<vault>/<folder>/tickets"
   export PR_TEMPLATE_NOTE="$HOME/Documents/<vault>/<folder>/PR template.md"
   ```

5. Create `work_env/functions.zsh` with the functions below.
6. Add the MCP servers to each agent you use. They are configured separately.

   Claude Code:

   ```sh
   claude mcp add --scope user --transport http atlassian https://mcp.atlassian.com/v2/mcp
   claude mcp add --scope user --transport http sentry https://mcp.sentry.dev/mcp
   ```

   OpenCode:

   ```sh
   opencode mcp add atlassian --global --url https://mcp.atlassian.com/v2/mcp
   opencode mcp add sentry --global --url https://mcp.sentry.dev/mcp
   ```

   Then sign in to each: `/mcp` in Claude Code, `/mcps` in OpenCode.
7. Copy the three work skills from your backup (see "Back up the work files").

## The work functions

Each one has a single job. This is the shape to rebuild; the bodies are short.

| Function | Job |
| -------- | --- |
| `jira_branch` | Print the ticket key from a branch named `type/KEY-123/description` |
| `_resolve_repo` | Set `_repo` and `_repo_root` from the git remote, not the folder name |
| `_main_checkout` | Print the main checkout's path, from any worktree |
| `_free_main` | Detach HEAD in whichever worktree holds `main`, so `git town sync` can update it |
| `feat <KEY>/<description> ["context"] [--no-agent]` | Create a worktree and branch, then run `ready` |
| `ready` | Run the repo's setup, then start the agent session |
| `rmready`, `sready` | Per-repo setup: write local env files, install, migrate, generate |
| `_start_agent_session` | Create the ticket note, then open `workspace` with `/start-ticket <KEY>` |
| `tst <file>` | Run one spec file with the right runner for the repo |
| `console` | Open a production console, logged to a file |

Example of the core of `_feat_worktree`:

```zsh
local branch="<you>/${input}"
local directory="$HOME/projects/<prefix>_${input//\//_}"

git -C "$main_repo" fetch --prune origin main
_free_main "$main_repo"
git -C "$main_repo" worktree add --no-track -b "$branch" "$directory" origin/main
git -C "$directory" config "git-town-branch.${branch}.parent" main
git -C "$directory" config "git-town-branch.${branch}.branchtype" feature
```

`--no-track` matters: without it the new branch tracks `origin/main` and a bare
`git push` would push to `main`.

`_start_agent_session` calls the generic `_ensure_ticket_note` (in
`config/shell/.functions.zsh`) and then `workspace`:

```zsh
_ensure_ticket_note "$ticket" "$branch"
workspace --name "$ticket" --dir "$root" \
  --prompt "/start-ticket ${ticket} $*" \
  --url "http://localhost:<port>" \
  --url "${JIRA_URL}browse/${ticket}"
```

## Credentials

Don't paste keys or passwords into function bodies. Put them in an untracked
file and source it:

```zsh
# ~/.oh-my-zsh/custom/work_env/secrets.zsh  (chmod 600, never committed)
export STRIPE_SECRET_KEY="..."
```

For per-repo `.env` files that `rmready` and `sready` write, read the values
from environment variables instead of embedding them in the heredoc. Get the
values from the team's password manager or a teammate.

## Back up the work files

These are the only copy. Keep them in a private place you control, such as a
company-approved private repo or a password manager's secure notes:

- `~/.oh-my-zsh/custom/work_env/` (without the secrets file)
- `~/.claude/skills/start-ticket/`
- `~/.claude/skills/obie-pr-review/`
- `~/.claude/skills/triage-sentry-errors/`

## Two agents

Skills and `CLAUDE.md` live under `~/.claude/` and both agents read them. These
differ:

| Piece | Claude Code | OpenCode |
| ----- | ----------- | -------- |
| Subagents | `~/.claude/agents/` | `~/.config/opencode/agents/`, generated by `sync-agents` (run by `./install`; rerun after editing an agent) |
| MCP servers | `~/.claude.json` | `~/.config/opencode/opencode.json` |
| Hooks (kitty tab title) | `settings.json` | none; needs an OpenCode plugin |
| Model names | `opus`, `sonnet`, `haiku` | `<provider>/<alias>`; the provider is `claude-agent` unless `OPENCODE_CLAUDE_PROVIDER` says otherwise |
| Launch order | fallback | preferred, used by `devwin` and `pr-review-poll` |

`pr-review-poll` runs on whichever is installed. Set `PR_REVIEW_AGENT=claude` or
`opencode` in `~/.config/pr-review/local.zsh` to force one. On OpenCode it
writes a deny-by-default agent so a review can read and run only the allowed
commands.

## Checking it worked

```sh
zsh -ic 'type feat ready jira_branch _ensure_ticket_note'   # all five print as functions
claude mcp list                                             # atlassian and sentry connected
opencode mcp list                                           # same, for OpenCode
feat TEST-1/check-setup --no-agent                          # worktree and branch appear
```

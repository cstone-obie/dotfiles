---
name: dev-workspace
description: Open and drive the dev workspace — the kitty window from `devwin` (Claude, git, one pane per dev server), the full ticket workspace from `workspace` (kitty and Chrome on one macOS space via yabai), and `ws` to switch between them. Also how to read a dev server pane's output or restart it with kitty remote control. Use when asked to open a workspace, when checking dev server logs or errors, or when restarting a dev server.
---

# The dev workspace

`devwin [dir] [agent-prompt]` opens a new kitty OS window laid out for the repo:

```
┌────────────────────┬──────────────────┐
│                    │  git / commands  │
│                    ├──────────────────┤
│   CLAUDE           │  dev server 1    │
│   (focused)        ├──────────────────┤
│                    │  dev server 2    │
└────────────────────┴──────────────────┘
```

Claude takes the left half and starts focused. The right column holds a shell
for git and one window per dev server. **Server commands are typed into their
prompts but not run** — the user presses Enter when dependencies are installed
and they actually want them up.

Commands are inferred from `package.json`:

1. A root `dev` script wins — one window running `yarn dev`.
2. Otherwise, each **non-glob** workspace entry with a `dev` or `start` script
   gets a window. Globbed entries like `packages/*` are treated as libraries,
   since they often carry unrelated `start` scripts.
3. Failing that, globbed workspaces with a `dev` script specifically.
4. Failing that, a root `start` script.

The generated session file lands in `~/.local/state/devwin/<dir-name>.kitty-session`.
Read it to see exactly what was set up. If the inference picked the wrong
servers, edit that file and rerun `kitty --single-instance --session <file>`, and
tell the user which rule guessed wrong so it can be corrected.

`devwin` and the prompt-prefill hook live in `~/dotfiles/config/shell/`
(`.functions.zsh` and `.zshrc`).

## The ticket workspace

`workspace` opens the whole working set and puts it on one dedicated space:

```
workspace --dir D [--name N] [--prompt P] [--url U]...
```

Kitty and the browser each fill the whole space and are stacked, with kitty in
front. Cmd+Tab moves between them; each is full size rather than a cramped
quarter. VS Code is not opened; open it yourself if you want it.

What the placement relies on, all verified on this machine:

- **Moving a window to an existing space works without the scripting addition**
  (`window --space N`, `window --display N`). Only `space --create` is blocked,
  so keep a few spare spaces made by hand in Mission Control — `workspace`
  claims the first one on the main display with no windows on it.
- `--grid 1:1:0:0:1:1` fills the usable area, with yabai computing the menu bar,
  Dock and padding. Prefer it over absolute move/resize, which has to work
  around apps that refuse to grow near a screen edge and apps with minimum
  sizes (Chrome will not go below ~375px tall).
- A **native-fullscreen window owns its own space and will not move**. Un-fullscreen it first
  (`--toggle native-fullscreen`) before moving it.
- Focusing a space restores whichever window that space last had focused, so
  re-focus the window you want in front afterwards.

`workspace_tile` re-fills and re-stacks whatever is on the current space — safe
to rerun, takes no arguments.

## Switching between workspaces

`workspace` records its window ids and space under
`~/.local/state/workspace/<NAME>.ids`.

```
ws                 list saved workspaces, their space, and surviving windows
ws NAME            focus NAME's space and restore its stacking order
ws --forget NAME   drop a saved workspace
```

yabai must be running (`yabai --start-service`) with macOS Accessibility
permission, or it aborts with "could not access accessibility features".
Config lives in `~/.yabairc`.

## Dev server panes

Inside a `devwin` window you can read and drive the other panes with
`kitty @`. Every pane is tagged with the workspace's folder name, and pane
titles repeat across workspaces (each one has an `api`), so always match on
both:

```bash
ws=$(basename "$(git rev-parse --show-toplevel)")
kitty @ get-text --match "var:devwin=$ws and title:^api\$" --extent screen
```

Titles come from the dev-server command: `yarn workspace api start` → `api`,
`yarn dev` → `dev`. `kitty @ ls` lists every pane with its title and vars if
you need to look.

**Read output** after a change that should show at runtime, instead of asking
the user to paste errors:

```bash
kitty @ get-text --match "var:devwin=$ws and title:^api\$" --extent screen      # what's on screen
kitty @ get-text --match "var:devwin=$ws and title:^api\$" --extent all | tail -200   # with scrollback
```

**Restart a server** after migrations, generated types, or config changes the
server won't pick up on its own. Ctrl-C (`\x03`), then rerun its command:

```bash
kitty @ send-text --match "var:devwin=$ws and title:^api\$" $'\x03yarn workspace api start\n'
```

Only restart a server that is already running in this workspace — read the
pane first. If its prompt is idle with the command still typed but not run,
leave it: the user may have another worktree's server on that port and want
that one to keep running. Say what you'd restart and let them decide.

Never `send-text` to the `agent` or `git` panes; those are the user's.

If `kitty @` fails with "Remote control is disabled" or a connection error,
kitty was started before `allow_remote_control` was set. Say so (the fix is
quitting and reopening kitty), and ask the user for the output instead.

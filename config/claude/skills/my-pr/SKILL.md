---
name: my-pr
description: Title and body format for pull requests opened for this user. Title is `type(scope): [ABC-123] summary`. The body uses the user's own `PR template` note from their Obsidian vault, with a collapsible Background section condensed from the ticket note. Use whenever opening, creating, editing or drafting a pull request, or writing a PR title or body. It overrides the repo `pr` skill's title and body skeleton but not its writing rules.
---

# My pull requests

Personal override of a repo's own PR rules. If the repo has a `pr` skill, it still
supplies the writing rules (plain words, no metaphors, bold the lead word of
bullets); this skill supplies the title, the sections and the Background block.
Don't edit repo files.

## Title

```
type(scope, scope): [ABC-123] short change description
```

- `type` is the kind of change, usually one of `feat`, `bug`, `db`,
  `optimization`, `refactor`, `cleanup`.
- The scopes are the apps or packages the diff touches, by folder name: `api`,
  `web-client`, `fortify`, `shared`, `rules-engine`, and so on.
- Drop `[ABC-123]` when there is no ticket.

Example: `bug(web-client): [ABC-123] Send policy edit alarm answers as booleans`

The repo's own title rules do not apply, including any size label or length cap.

## Template

The template is a note in the user's notes vault. Its path is `$PR_TEMPLATE_NOTE`,
else `~/notes/PR template.md`; check with
`echo "${PR_TEMPLATE_NOTE:-$HOME/notes/PR template.md}"`. Read it every time and
use its sections in its order. The user edits it, so don't work from memory. If it
is missing, say so and ask.

Today it holds: Description, Ticket, Background, Demo and testing, CHANGELOG,
Release notes, LLM Context. There is no "What has changed" section; CHANGELOG
plays that role.

## Filling each section

- **Description**: the "why". As long as it needs to be, but concise.
  - Open with one plain sentence on what the PR does and why.
  - Then say what prompted it (the bug, issue or request, and who it affected)
    and the reasoning behind the change.
  - Then bold-lead bullets for whichever apply, skipping the rest:
    - **Gotchas**: surprising behavior, edge cases, things a reviewer might
      trip on.
    - **Later**: future enhancement ideas, and what was left out on purpose.
    - **Findings**: important things learned while investigating.
  - Over 500 changed lines and mostly specs: add a friendly aside in parentheses
    ("Looks big, but most of it is specs."), worded differently each time.
- **Ticket**: `**Ticket:** [ABC-123](<tracker URL>/browse/ABC-123)` (the tracker URL
  is `$JIRA_URL` when set), or `none`. For a stacked PR, don't write "Part N of
  M" or "stacked on #123" anywhere in the body: GitHub's UI already shows the
  stack.
- **Background**: see below.
- **Demo and testing**: leave empty for the user. No testing plan; tests are in
  the diff. Keep the heading.
- **CHANGELOG**: a bulleted list of simple one-line descriptions of what changed,
  in past tense, naming the thing, such as:
  - ``added a schema migration to add `col_a` to the `users` table``
  - ``changed `createQuickQuoteRewrite` to reject flat cancels on terms 60+ days old``

  One line per change. Mechanics are fine here; this is the list of what the diff
  does. `- N/A` only if nothing changed in behavior or schema.
- **Release notes**: one plain sentence for non-engineers, or `N/A`.
- **LLM Context**: inside a collapsed block, for an LLM that later continues or
  debugs the work: files that carry the change, invariants it relies on, options
  rejected, follow-ups. `N/A` when there is nothing to add.

  ```markdown
  <details>
  <summary>LLM context and notes</summary>

  - ...

  </details>
  ```

## Background

A collapsed block a reviewer can open to get the context they need to judge this
PR. It replaces the template's Background heading. Source: the ticket note
(`$TICKET_NOTES_DIR/<KEY>.md`, see the `ticket-notes` skill). Condense it again:
the note is already short, this is shorter.

```markdown
<details>
<summary>Background</summary>

**Terms**
- **Flat cancel**: ...

**Rules**
- ...

| Case | Before | Now |
| ---- | ------ | --- |
| ... | ... | ... |

</details>
```

- **Only what this PR needs.** Include a term only if the Description or diff
  uses it. Include a rule only if a reviewer would otherwise have to dig for it.
  For a stacked PR, trim to this part.
- **About 10 lines or fewer.** One line per term or rule, in plain words.
- **At most one table, at most 4 rows**, and only when this PR's behavior
  branches. Use real values.
- **No** progress, branch or PR details, decision history, or anything the
  Description already says. The Description is the why; Background is the
  vocabulary and rules needed to read it.
- **It must render on GitHub.** Keep a blank line after `<summary>` and before
  `</details>`, or the markdown inside shows as raw text. No headings inside,
  since they break the collapsed layout; use bold lead words.
- No ticket note: write it from what is known, or delete the section if there is
  nothing a reviewer needs.

## Opening it

Process stays as the repo and `git-town-worktree` skills say: draft, no
reviewers, `git town propose --title ... --body-file ...`, and the user clicks
Create. Keep the body file so the compare-page URL can be rebuilt.

---
name: pr-review
description: Pre-review a GitHub PR someone asked the user to review — summarize it, find the risky spots, and draft questions and comments, written as a markdown note. Never posts to GitHub. Use when asked to review or summarize a PR by number or URL, and when run by the `pr-review-poll` script.
argument-hint: "<pr-url> [head=<ref>] [base=<ref>] [since=<sha>] [opened=<date>]"
---

# Pre-review a PR

The goal is to make the user's own review faster: tell them what the PR does,
where to look hard, and what to ask. They decide what to post.

**Never post, comment, approve, or request changes on GitHub.** Use `gh` only to
read: `gh pr view`, `gh pr diff`.

## Inputs

The argument is the PR URL, optionally followed by refs the poll script already
fetched:

- `head=refs/pr-review/<n>`: the PR's latest commit, fetched locally.
- `base=origin/<branch>`: the branch it merges into, freshly fetched.
- `since=<sha>`: the commit you reviewed last time, if this is a re-review.
- `opened=<date>`: when the PR was opened.
- `stack=<file>`: the PR is part of a stack. The file describes the PRs below
  it (already in its base branch) and above it (built on it): each one's title,
  description, and the summary from its own review if there is one. Read it
  before the diff. Without `stack=`, the PR isn't stacked.

Run from a checkout of the repo when there is one. If `head=` wasn't given,
and you are allowed to run `git fetch`, fetch it yourself:

```bash
git fetch origin "+pull/<n>/head:refs/pr-review/<n>" <base-branch>
```

If you can't fetch, work from `gh pr diff` alone and say the surrounding code
wasn't checked.

## Steps

1. `gh pr view <url> --json title,body,author,baseRefName,headRefOid,files,commits`
   to learn what the PR says it does. The description often explains the why.
2. `gh pr diff <url>` for the changes.
3. Read code through git, not the working tree. The checkout may be on another
   branch or out of date:
   ```bash
   git show <head>:path/to/file.ts      # the PR's version of a whole file
   git show <base>:path/to/file.ts      # the same file before the PR
   git log --oneline <base>..<head>     # the PR's commits
   git ls-tree --name-only <head> path/to/dir/   # files next to a changed one
   ```
4. If `since=` is given, this is a follow-up review: review only the commits
   added since then, and use the follow-up output below.
   ```bash
   git log --oneline --no-merges <since>..<head> ^<base>   # the new commits
   git show <commit>                                       # each one's changes
   ```
   Don't use `git diff <since> <head>`: if the author merged the base branch in,
   that diff includes everyone else's work. If `<since>` is gone (the author
   force-pushed), compare `gh pr view`'s commit list with the earlier review.
5. Judge it as described in "What to look for" below.

## What to look for

Review the way the user would if they had the time. Their standards are in
`~/.claude/CLAUDE.md` ("Code design", "Go easy on comments in code") and
`~/.claude/skills/project-kickoff/design-principles.md`. Read both first.

In order of weight:

1. **Bugs and risks you find**: wrong behavior, missed edge cases, data loss,
   security, a deploy that breaks what's already running, missing tests for the
   behavior that changed. These always come first, whether or not the user's
   docs mention them.
2. **What the user cares about**: code that is clever where simple would do,
   functions or modules doing several jobs, tight coupling, unclear names,
   weak TypeScript types (`any`, unexplained casts, `!`, `@ts-ignore`), tests
   that check private details instead of behavior, comments that only restate
   the code, and comments the change made stale.
3. **Questions**: anything you can't settle from the code, such as why an
   approach was chosen or whether a case is meant to be out of scope.

In a stack, you have the other PRs' descriptions, not their code:

- **Below**: that work is already in the base, so this diff doesn't include
  it. Don't review it; use it to understand what this PR builds on.
- **Above**: if something looks missing here and a PR above says it adds it
  (a feature flag, a test, the frontend half), say so in one line instead of
  flagging it: "No flag here; #201 adds it." Flag it only if nothing in the
  stack covers it. You can't check that the later PR does it right; its own
  review will.

Keep it useful, not exhaustive:

- **Each item says what goes wrong.** "Breaks when `endDate` is null" is worth
  raising. "Could be cleaner" is not.
- **Skip** formatting, import order, naming taste, and anything a linter or
  formatter would catch. Skip personal preference the repo doesn't share. Match
  the repo's own conventions over the user's when they differ.
- **Short by default.** One or two sentences per item. Go longer only when the
  reader needs context to see the problem, such as how two files interact or
  why an edge case can actually happen, and stop once it's clear. Don't hedge
  ("probably fine, but…"), don't restate the PR description, and don't say the
  same point in two sections: a concern in "Worth a closer look" doesn't also
  need a question and a suggested comment unless they add something.
- **Five items at most** in "Worth a closer look". If there are more, keep the
  ones that matter most and say how many minor ones you left out.
- **A clean PR gets a short review.** "Nothing worrying" is a good result; don't
  invent concerns to fill the sections. Leave out any section with nothing in
  it.
- **Draft comments** the way the user writes: plain words, a concrete example
  where it helps, no jargon, and a question rather than an order when you're
  not sure.

## Priority

Rate how soon the user should get to this review: `high`, `medium`, or `low`.
Judge importance, not size:

- **high**: fixes a production bug or security issue; a migration or other
  change that is hard to undo; blocks other work (the stack file lists PRs
  above this one, or a release is waiting on it); or you found a serious
  problem the author needs to hear about soon.
- **medium**: normal feature work and bug fixes.
- **low**: refactors, test-only or docs-only changes, chores, dependency bumps
  with no behavior change, drafts.

A caller may add other inputs to this. How long the PR has been open isn't one
of them; the user sorts by that themselves.

## Line numbers

Every `path:line` is a line in the PR's version of that file, never a position
in the diff output. Get it with `git show <head>:path | grep -n 'some text'`, or
from a hunk header: `@@ -40,6 +42,9 @@` means the new side starts at line 42.
For a deleted line, cite the base version and say so.

## Output

Reply with only these sections, no preamble. The `Priority:` and `Title:` lines
must be the first two lines, exactly in that form; the poll script reads them.
`Title:` becomes the note's name: what the PR does in about eight plain words,
drawn from its title and description, with no PR number and no
`/ \ : # ^ [ ] |`. A caller may add more sections.

```markdown
Priority: high — one sentence on why.
Title: Space out the producer license number


## Summary
Two or three sentences: what it changes and why.

## Worth a closer look
- `path:line` — the concern and what goes wrong. Most important first.

## Questions for the author

## Suggested comments
- `path:line` — a draft comment the user could post as is.
```

If the PR is large, add one line saying which parts you skimmed.

### Follow-up reviews

With `since=`, the earlier review is already in the note above this one, so
write only what's new. Keep the `Priority:` and `Title:` lines, then:

```markdown
## What changed
One or two sentences on what the new commits do.

## New concerns
- `path:line` — only problems the new commits introduce or reveal.

## Resolved
- One line per earlier point the new commits fix.
```

Leave out empty sections. If the new commits are minor and raise nothing, the
whole follow-up is the "What changed" line plus `Nothing new to flag.` Don't
repeat earlier points that still stand; the user can read them above.

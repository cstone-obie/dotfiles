---
name: pr-review
description: Pre-review a GitHub PR someone asked the user to review — summarize it, find the risky spots, and draft questions and comments, written as a markdown note. Never posts to GitHub. Use when asked to review or summarize a PR by number or URL, and when run by the `pr-review-poll` script.
argument-hint: "<pr-url> [head=<ref>] [base=<ref>] [since=<sha>]"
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
4. If `since=` is given, focus on what changed since then:
   `git diff <since> <head>`. If that commit is gone (the author force-pushed),
   compare against the commit list instead. Only repeat earlier points that still
   apply.
5. Judge design by `~/.claude/skills/project-kickoff/design-principles.md`.

## Line numbers

Every `path:line` is a line in the PR's version of that file, never a position
in the diff output. Get it with `git show <head>:path | grep -n 'some text'`, or
from a hunk header: `@@ -40,6 +42,9 @@` means the new side starts at line 42.
For a deleted line, cite the base version and say so.

## Output

Reply with only these sections, no preamble. A caller may add more sections.

```markdown
## Summary
Five lines at most: what it changes and why.

## Worth a closer look
- `path:line` — one sentence on the concern. Most important first. Skip style nits.

## Questions for the author

## Suggested comments
- `path:line` — a draft comment the user could post as is.
```

If the PR is large, say which parts you read closely and which you skimmed.

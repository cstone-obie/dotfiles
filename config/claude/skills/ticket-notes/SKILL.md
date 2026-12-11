---
name: ticket-notes
description: Read and update the user's note for the ticket or task being worked on, kept as a markdown file in their notes vault (Obsidian). Holds key terms, rules and facts about the code and feature, tables comparing code paths, decisions, and open questions. Use at the start of ticket work, whenever a definition, rule, decision or code path gets settled, and when the user says "add that to my notes", "update the note" or asks what the note says.
---

# Ticket notes

One note per ticket, in the user's notes vault, for the user's quick reference
and yours. It stores context about the code and feature. It is not a progress
tracker.

## Where

`<dir>/<KEY>.md`, where `<KEY>` is the ticket key (`ABC-123`), or the branch name
with slashes turned to dashes when there is no ticket.

`<dir>` is, in order: a folder named by the calling skill or `CLAUDE.md`, else
`$TICKET_NOTES_DIR`, else `~/notes/tickets`. Check with
`echo "${TICKET_NOTES_DIR:-$HOME/notes/tickets}"`.

## Create

The user's `feat` command creates it from `ticket-note-template.md` (in this
folder). If it is missing, create it the same way, replacing `__TICKET__`,
`__BRANCH__`, `__DATE__` and `__LINK__` (drop the `link:` line when there is no
tracker URL). Then fill in the title and "In one line".

## Read first

Read the note before researching. Earlier sessions may already have settled the
terms and decisions, so don't re-derive them. The user edits it too: read it
before changing it, and keep their wording.

## Keep it short

The user should be able to read the whole note in about two minutes. Aim for
under 60 lines.

- **One line per item.** A term is `**Term**: what it means`. A fact is one
  bullet, with `file:line` when it points at code.
- **Tables and diagrams only for branching logic**, such as behavior that
  differs by age, role, type or date. One per question, with real values,
  up to about 6 rows, and mark the cells that changed. Two or three per note.
- **Decisions are one bullet:** what, because why, and what was rejected if it
  matters.
- **Open questions are high priority only:** something that could change the
  design or block the work. Leave out nice-to-haves and things left alone on
  purpose. An empty section is fine.
- **Leave out** anything the code or the tracker already shows, the story of how
  we got here, progress (status, PRs, branch stacking), and test lists.
- **Replace, don't append.** When a fact turns out wrong or a question is
  answered, edit or delete that line. No correction notes, no history.
- Before adding a line, ask: would the user want to re-read this next week? If
  not, skip it.

## Update as you go

Edit the note in the same turn something is settled, not at the end:

| Settled | Goes in |
| ------- | ------- |
| A term the user didn't know, or the ticket uses loosely | Key terms |
| A rule, limit or invariant | Rules and facts |
| How cases differ across inputs | Paths compared |
| A choice made | Decisions |
| Blocked on the user or another team | Open questions |

The note is not for PR bodies; don't copy it into them.

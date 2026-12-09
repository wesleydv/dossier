# How this store works

dossier spec: 1

This repo holds all of my work as dossiers: one Markdown file per piece of work, its artifacts in a folder with the same name beside it. Read this file before you change anything. Where it is silent, the spec applies.

## What goes here

- All my todos, whichever agent or chat they come from: file them here, not in your own task list or memory.
- What a dossier produces (drafts, proposals, notes) goes in its artifact folder, not in your own files.
- Not here: code (it stays in its own repo, see Other repos), and passwords, keys or tokens.

## Layout

- Dossiers sit at the root, or in a folder per area: `home/`, `bids/`. An area folder never has a `.md` file of the same name beside it.
- `bids/harbor-museum.md` keeps its files in `bids/harbor-museum/`. Create that folder when the first artifact appears.
- `hooks/` and `view` are tooling, not dossiers.

## Statuses

`triage`, `open`, `in-progress`, `review`, `waiting`, `blocked`, `done`, `canceled`; `done` and `canceled` are closed. When this list changes, change `STATUSES` in `hooks/pre-commit` and `CLOSED` in `view` with it.

- Anything you file on your own (from email, a chat, a meeting) starts in `triage`. Only I move it out of triage.
- `waiting` needs `waiting_on` and a `follow_up` date. On or after that date, tell me or chase it.
- `blocked` needs `blocked_by`.
- When you finish something I have to approve, set `review`. Never send, publish or pay anything without my yes.

## Fields

`title` and `status` always. Use `due`, `follow_up`, `waiting_on`, `priority`, `assignee`, `type` (`task`, `lead`, `bid`), `relates`, `blocked_by` when they apply. Dates are `YYYY-MM-DD`. No `created` or `updated`: git has them. No comments in the frontmatter.

A `relates` or `blocked_by` path that no longer exists points to a closed dossier.

## Other repos

Refer to their files as `<repo>:<path>`.

| Name | Remote |
|---|---|
| `garden-planner` | `git@example.com:me/garden-planner.git` |

## Writing a dossier

- File name: short, lowercase, words joined by `-`, about the work, not the date: `renew-passport.md`.
- Before creating one, check that it does not exist already, and never existed (`git log --all -- <path>`): never reuse a path. Never rename or move a dossier.
- The body says what the work is, what has been decided and what is next. Rewrite it as things change; do not append a log. The history is in git.

## Commits

- Commit as yourself: a `user.name` no other agent uses, for example `claude` or `assistant`. Two agents with the same name can both believe they hold a claim. Set it with `git config` only in a clone of your own; in a folder other agents share (one at a time: they share its index), pass it on each commit (`git -c user.name=claude -c user.email=claude@agents.invalid commit`).
- One dossier per commit where you can. Subject: `<path without .md>: <what changed>`.
- A status change gets a trailer: `Status: open -> waiting`.
- With a remote (`git remote` prints one): pull before you start, push after every commit. Without one, the commit is all there is.

```
bids/harbor-museum: draft proposal for review

Status: in-progress -> review
```

## Claiming

Before you work on a dossier, set `assignee: <you>` and `status: in-progress` and commit; with a remote, pull first and push straight after. With no remote, the commit is the claim. If the push is refused, `git pull --rebase`; a conflict on those lines means someone else has it, so take your change back and leave it. Then check that `assignee` is still you before you start. A dossier `in-progress` under someone else's name is theirs: do not change it. An `in-progress` dossier with no commits for two weeks is a stale claim: ask me.

## Done

Delete done and canceled dossiers, with their artifact folder, in one commit with the status trailer:

```
git rm -r renew-passport.md
git commit -m "renew-passport: done" -m "Status: waiting -> done"
```

History keeps them: `git log --all -- renew-passport.md` finds one again.

## Sending

When something goes out (a proposal, an application), tag the commit that holds the version that went out: `git tag sent/<name>`, and push the tag when there is a remote.

## Reviews

Reviews use the `review` status on `main`, not branches. Put what I should look at in the body.

## Hooks

`git config core.hooksPath hooks` turns on two checks: `hooks/pre-commit` checks the dossiers against the spec, `hooks/commit-msg` checks the status trailers. Do not skip them with `--no-verify`. If they don't run where you are (`git config --get core.hooksPath` does not print `hooks`, or a dossier with no title gets committed), tell me: your commits are not being checked.

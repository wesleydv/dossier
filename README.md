# dossier

**Don't let your AI agent own your work.**

Your todos, your drafts, the way you like things done: keep them in a git repo you own, in plain Markdown. Any agent can work in it. None can keep it.

[![Repository tree with bids/ expanded: harbor-museum.md sits beside the harbor-museum/ folder containing cv.md and proposal.md. The same bid appears as an open case folder stamped “In review.”](docs/images/harbor-museum.svg)](example/bids/harbor-museum.md)

*One agent drafted the proposal. Another can pick up the review.*

## Your agent is becoming hard to leave

Your tasks, drafts and habits pile up inside it, in its format, on its server. When a better one comes out, or yours raises its price or shuts down, leaving means starting over. So you stay.

## Keep the work, swap the agent

A dossier store is a git repo of Markdown files: one file per piece of work, on your laptop, your server or any git host. Your agents read and write it. You own it.

- **Leave any day.** Point a new agent at the repo. It carries on. Nothing to export.
- **Your rules come along.** How you work lives in the store's `AGENTS.md`, not in an agent's memory. A new agent follows it from day one.
- **Plain files, forever.** Markdown in git. Readable with no agent, no app, no account, in twenty years.
- **Many agents, one store.** One files leads from your email, another drafts the replies. Git keeps them from taking the same job.
- **Every change on record.** Who did what, when. Undo anything.
- **Nothing in between.** No app, no server, no install. Not even a dossier product to get locked into.

Bonus: "what's still open?" finally has one answer, with each task's results (the proposal, the CV) right beside it.

dossier is a way of working, not software: a short [spec](SPEC.md), this page, and an [example store](example/) to copy.

### Who it is for

Anyone with AI agents doing real work for them, alone or in a small business, who wants that work to stay theirs.

Not a team issue tracker. Not a reminder app: a due date shows up when you or an agent looks. And owning the store doesn't hide your work from your agents: they see what they work on. What you own is the copy that counts.

## What it looks like

- You tell your agent "remind me to call the plumber before Friday". It writes `call-plumber.md` with a `due` date and commits it.
- An agent going through your email finds a request for a quote. It files `bids/harbor-museum.md` with `status: triage`, because you have not accepted it yet.
- You accept it. The agent drafts a proposal in `bids/harbor-museum/proposal.md` and sets `status: review`.
- You read it, change a line, and say it can go. The agent tags the commit that went out `sent/harbor-museum`, so you can always find exactly what you sent, then closes the dossier by deleting it: gone from the list, still in the history.
- Next year you move to another agent. You point it at the repo. It reads `AGENTS.md` and carries on.

## Get started

Give your agent this prompt:

```
Set up a dossier store for me, following https://github.com/wesleydv/dossier/blob/main/docs/setup.md
```

It asks where the store should live, what name it commits under and which statuses you use. Then it creates the store and checks that it really works. If an agent runs on another machine, such as a cloud agent, it also helps you set up a private git remote and access for that agent. Last, it asks how you want to use the store day to day (what goes in, what needs your review) and writes that into the store's `AGENTS.md`.

Prefer to do it yourself? See [Set up by hand](#set-up-by-hand).

## Use it

Talk to your agent as usual. It keeps the work in the store.

- **Add work:** "Remind me to call the plumber before Friday." The agent writes a dossier and commits it.
- **See what is open:** ask "What is open?", or run `./view` in the store. It lists what is overdue, due soon, waiting, in review, in triage and otherwise still open.
- **Review:** anything waiting for your yes has `status: review`. Read it, then tell the agent to go ahead or what to change.
- **Bring in another agent,** or switch to a new one:

  ```
  My work is in the dossier store at <path or git URL>. Read its AGENTS.md first and follow it.
  ```

## How it works

A **store** is your git repo. A **dossier** is one piece of work in it, a Markdown file with a little frontmatter:

```markdown
---
title: Renew the passport
status: waiting
waiting_on: the town hall, appointment request sent
follow_up: 2026-12-15
---

Photos are done. They will call to book an appointment; bring the old passport.
```

When it produces something (an **artifact**), its files go in a folder with the same name next to it:

```
bids/harbor-museum.md          the dossier
bids/harbor-museum/proposal.md its artifacts
bids/harbor-museum/cv.md
```

The rest is git:

- **The path is the ID.** Never rename a dossier; two agents creating the same one get a conflict, not two copies.
- **The commit author is who did it.** Each agent commits as itself.
- **History is in the commits, not in the file.** The file says where things stand and what is left; `git log` says how it got there. That keeps what an agent has to read small.
- **A claim is a commit.** Set `assignee` and `status: in-progress`, commit, push. If someone else pushed a claim first, you get a conflict and back off. That is why each agent commits under a name of its own.
- **The only thing that goes out is the git remote.** No server, no API, nothing new to secure.

Each store says how it works in its own `AGENTS.md`: which statuses it uses, what happens to done dossiers, whether reviews go on a branch. An agent reads that first. That is how the spec can stay small and optional while each store stays predictable.

## Set up by hand

```sh
test ! -e ~/work &&                  # a new folder, so nothing else gets committed
cp -R example ~/work && cd ~/work
```

If that fails, stop: `~/work` already exists. Otherwise check with `pwd` that you are in the new store, then delete the example dossiers and edit `AGENTS.md` to your own choices (and the settings at the top of `hooks/pre-commit` and `view` to match). Then:

```sh
git init -b main &&
git config core.hooksPath hooks &&   # optional: checks each commit against the spec
git add -A && git commit -m "Start my dossier store"
```

Then give your agent the store with the prompt under [Use it](#use-it): a path on your machine, or a private remote that a cloud agent can clone. [docs/setup.md](docs/setup.md) covers remotes and access.

## Why "dossier"

A dossier is a case with everything about it. It can be thin (one todo, one file) and grow thick (a bid with its proposal, CV and notes), which is how work behaves. In Belgian Dutch the word is used lightly: "I'll follow up on that dossier" can mean one email. It is understood in Dutch, French, English and German.

## Status

Version 1 of the spec. The design and the reasons behind it are in [docs/design.md](docs/design.md).

## License

[MIT](LICENSE).

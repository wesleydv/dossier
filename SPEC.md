# dossier spec, version 1

A dossier store is a git repo of Markdown files, one per piece of work. Any agent or person that can read Markdown and run git can use it. This page says what a store must do, what it should do, and what it may do. The [README](README.md) explains the way of working; [example/](example/) is a store to copy.

"Must" is required. "Should" is recommended: skip it when you have a reason. "May" is an option; each one lists its trade-off.

## Terms

- **Store:** the git repo.
- **Dossier:** one work item: a todo, a lead, a bid, a draft. Thin or thick, it is one file.
- **Artifact:** a file a dossier produces or keeps: a proposal, a CV, notes.

## Required

1. **A store is a git repo.**
2. **A dossier is one Markdown file**, `<name>.md`, anywhere in the store. Folders may group dossiers (`home/`, `bids/`); such a folder has no `.md` file of the same name beside it, or it would be an artifact folder.
3. **Its artifacts go in a folder with the same name beside it:** `bids/harbor-museum.md` keeps its files in `bids/harbor-museum/`. Create the folder when the first artifact appears. Files in an artifact folder are not dossiers.
4. **The path is the ID. Never rename or move a dossier** (except into an archive, see Optional), and never reuse the path of a deleted one. Two agents creating the same dossier then get a git conflict instead of two copies.
5. **A dossier starts with YAML frontmatter** holding at least `title` and `status`:

   ```markdown
   ---
   title: Call the plumber about the kitchen tap
   status: open
   ---
   ```

6. **Files named `README.md`, `AGENTS.md` or `CLAUDE.md` are not dossiers.** A store may name other exceptions in its `AGENTS.md`.

That is all a store needs.

## Recommended

### Say how the store works

A store should have an `AGENTS.md` at its root that states the spec version it follows (`dossier spec: 1`) and the store's own choices: its statuses, what happens to done dossiers, how reviews work, which other repos it refers to. An agent reads this file first. Switching agents then works, because the rules live in the store, not in the agent.

### Statuses

Use these unless the store says otherwise:

| Status | Meaning |
|---|---|
| `triage` | Filed but not accepted yet. Dossiers an agent files on its own start here. |
| `open` | Accepted, to do. |
| `in-progress` | Someone is working on it (see Claims). |
| `review` | Done by an agent, waiting for the person to approve. |
| `waiting` | Waiting on someone else. Set `waiting_on` and `follow_up`. |
| `blocked` | Waiting on another dossier. Set `blocked_by`. |
| `done` | Finished. Closed. |
| `canceled` | Dropped. Closed. |

A store that uses other words should say which ones are closed. Everything else counts as open.

### Fields

All optional. Keep frontmatter flat: `key: value`, lists as `[a, b]`, no comments. Dates are `YYYY-MM-DD`.

| Field | Meaning |
|---|---|
| `due` | The date it must be done. |
| `follow_up` | The date to check again, usually with `waiting`. |
| `waiting_on` | Who or what it waits for. |
| `priority` | `high`, `normal` or `low`. |
| `assignee` | Who is working on it; also the claim. |
| `type` | The kind, when a store mixes kinds: `task`, `lead`, `bid`, … |
| `relates` | Related dossiers. |
| `blocks` / `blocked_by` | Dossiers this one holds up, or is held up by. Write one side; the other is implied. |

Refer to a dossier by its path from the store root (`bids/harbor-museum.md`). Refer to a file in another repo as `<repo>:<path>` (`garden-planner:docs/roadmap.md`), with `<repo>` a name the store's `AGENTS.md` lists. A link to a path that no longer exists points to a closed dossier; `git log --all -- <path>` finds it.

Leave out what git knows: no `created`, `updated`, `author` or `source`. The commit says who and when.

### The body

The body holds the current state and what is left: what the work is, what has been decided, the next step. Not a log. History is in the commits (`git log -p -- <path>`), which keeps the file short for the next agent.

### Commits

- **Each agent commits as itself** (`git config user.name`), so the author shows who did what.
- **The subject names the dossier:** `bids/harbor-museum: send proposal`.
- **A status change gets a trailer:** `Status: open -> waiting`. When a commit changes several dossiers, put the path first: `Status: bids/harbor-museum.md review -> done`.

### Claims

To take a dossier: pull, set `assignee` to your own name and `status: in-progress`, commit, push. If the push is refused, pull with rebase. A conflict on those lines means someone else claimed it first: drop yours. Then check that `assignee` is still you. Each agent needs a name of its own: two agents with the same name make identical claims, which git merges without a conflict. A dossier `in-progress` with someone else as `assignee` is theirs: leave it alone. There are no leases; an old `in-progress` dossier is a stale claim, cleared by hand.

Push after every change when there is a remote, so others see it.

## Optional

Each store picks its own and says so in its `AGENTS.md`.

- **Done dossiers.** Delete them (`git rm`, with its artifact folder): the tree shows only open work and history keeps the rest. Or move them to `archive/` with the same path below it: easy to browse, but the tree grows. Or keep them with `status: done`: easy to reuse an old proposal, but every listing must skip them.
- **Review on a branch.** The agent works on `review/<name>`; merging approves, deleting the branch rejects. Clean, and the diff is the review; more git work than a `review` status on the main branch.
- **A tag on what was sent:** `sent/<name>` on the commit that went out, so "exactly what I sent" can always be found.
- **Git LFS** for large artifacts. Keeps clones small; every agent needs LFS installed.
- **Hooks** via `git config core.hooksPath hooks`: a pre-commit check of this spec and a commit-msg check of the trailers, in POSIX shell, kept in the store. Nothing to install; advisory, since an agent can skip them and some environments turn hooks off. A refused bad commit shows they run. [example/hooks/](example/hooks/) has both.
- **A view script** for the person: what is due, waiting or in review. A convenience, not part of the convention. [example/view](example/view) is one.

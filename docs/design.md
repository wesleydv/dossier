# dossier: design notes

Where the design stands and why. Written 2026-12-08 from a design conversation and four web research reports. This is the input for the spec, the README and the example store; it is not the spec.

## Goal

One place for all of someone's work, wherever it comes from, that any AI agent can read and write. "Work" covers todos and the things they produce: a proposal, a draft, a CV, anything that still needs doing or reviewing. A todo and a proposal are the same thing at different stages.

It is **a way of working, not software**: a short spec for a git repo of Markdown work items, optional by default, with an opinionated example.

**Its main value is ownership: no personal lock-in.** An agent such as Hermes, OpenClaw, ChatGPT dots or Meta Muse gathers someone's open work, drafts and way of working in its own stores and formats (see Research), so the longer they use it, the harder it is to leave. With dossier the work, and the rules for working on it (the store's `AGENTS.md`), sit in a repo the person owns, in the plainest format there is. Agents become replaceable: switch to a better one, run several side by side, or drop one that changes its price or shuts down, without losing anything. One answer to "what is open?" follows from that; it is a consequence, not the pitch.

This is also why dossier is not a product itself (D2, D7): a tool, a server or a hosted service would be one more thing to be locked into.

## The name

A dossier is a case with everything about it. It can be thin (one todo, one file) and grow thick (a bid with its proposal, CV and notes, a folder), which is exactly how a work item behaves. In Belgian Dutch the word is used lightly ("I'll follow up on that dossier" can mean one email). It is understood in Dutch, French, English and German. The README should explain the name.

Terms: the convention and this repo are `dossier`; one work item is a dossier; a store holds someone's dossiers.

## Research (2026-12-08)

Read from primary sources (docs, repos, source code) on 2026-12-08. These projects move fast: re-check a detail before relying on it.

**Hermes Agent** (NousResearch, `main` at `9f3782f`):
- State under `~/.hermes/` in several stores: small capped `MEMORY.md` and `USER.md`, a SQLite session database, `cron/jobs.json`, `kanban.db`. Not in git; backup is a zip of the whole home.
- Two task layers: a `todo_list` that lives only for one session, and a persistent Kanban in SQLite (`triage | todo | ready | running | blocked | review | done | archived`). No due dates. Comments are the record of what happened.
- Artifacts: a card's scratch folder is deleted when the card finishes, except files declared as deliverables. A missing declared file keeps the card open.
- One gateway owns the dispatcher; agents claim cards atomically under a SQLite lock. One writer per home, no multi-device sync.

**OpenClaw** (`v2026.12.6-beta.3`):
- A Markdown workspace (`AGENTS.md`, `MEMORY.md`, `memory/YYYY-MM-DD.md`), `git init`-ed automatically, plus SQLite databases for sessions, standing intents and cron.
- Tasks: the Workboard plugin, off by default, SQLite, Kanban (`triage … review, blocked, done`), cards with artifacts, proof and an event log, claim tokens for agents. No due dates. It says it is "not a replacement for GitHub Issues, Linear, Jira".
- Ideas: separate intentions by trigger (clock, event, aspiration); record provenance per memory (owner, agent, untrusted); keep a worker's own "passed" apart from verification.
- Weakness shared with Hermes: work is spread over files and several databases, so "what is open?" has no single answer.

**GitLab** (docs and `master`, 19.x):
- Issues, epics and tasks became one concept, **work items**: one table, a `type`, and per type a set of widgets (description, assignees, labels, dates, hierarchy, linked items, notes, status, …).
- Status is configurable, but each status belongs to one of five fixed categories (triage, to do, in progress, done, canceled); the category alone decides open or closed.
- Two link types are stored, `relates_to` and `blocks`; "blocked by" is the reverse.
- Issues are database-only; repos and wikis are git. The project export leaves out links between issues. A deliverable is reviewed in a merge request, which closes the issue when merged.

**Existing projects:** nothing does all of it. The common pattern is one Markdown file per item with frontmatter in git, plus a CLI and often an MCP server.
- **Backlog.md** (MIT, active) is the most complete: configurable statuses, due dates, a CLI with JSON, MCP, a cross-repo "Waiting for you" inbox. Built for code repos: a task is one file, artifacts share one `assets/` folder.
- **aiboard** makes each item a folder (brief, worklog, comments), with the status as the folder it sits in.
- **dstask** is one personal git repo for all projects, synced between machines, with UUID filenames (YAML, no artifacts).
- **beads** (now on Dolt) and **issue-mgmt** have atomic claims, leases and a "ready" query.
- **git-bug** stores items as git objects, not files: good merging, not readable as Markdown.
- Not covered by any of them: waiting with a follow-up date, triage of items filed by agents, artifacts with their own lifecycle, one personal store linked to many project repos.

**Cloud agents:** ChatGPT dots and Meta Muse each run on their own cloud computer, so they can install software and clone a git repo themselves. Muse was released in the EU on 2026-12-07.

## Decisions (2026-12-08)

- **D1. One store for all work.** Todos and their artifacts live together: a dossier can be a folder holding its proposal and CV.
- **D2. A convention, not a product.** Version 1 is a spec, a README on the way of working, an example store with an opinionated `AGENTS.md`, and an optional hook script. **No tool or binary in v1**: agents read and write Markdown and run git themselves, and filtering frontmatter is what agents are good at. Anyone can build a validator or a viewer against the spec later.
- **D3. Optional by default.** The spec requires little; everything else is a recommendation or an optional practice with its trade-off, plus an opinionated example. More people adopt it that way.
- **D4. Each store declares its own choices** in its own `AGENTS.md` (or README): which statuses, what happens to done dossiers, whether reviews use branches. An agent that opens the store reads how this store works. That keeps it optional and still predictable, and makes switching agents work.
- **D5. As git-native as possible:**
  - The path is the ID. Two agents creating the same name get an add/add conflict. Rule: never rename a dossier.
  - The commit author records who created or changed something; each agent commits as itself. No `source` field.
  - History is in commits, not in the file. This is a feature: the file holds only the current state and what is left, which keeps an agent's context small, and history is there when needed (`git log`). Git trailers can add structure (`Status: open -> waiting`).
  - Only dates git can't know go in the frontmatter: `due`, `follow_up`. No `created` or `updated`.
- **D6. A claim is a pull, a commit and a push.** Set `assignee` (one line) and status `in-progress`, commit, push. If the push is refused, pull with rebase; a conflict on that line means someone else claimed it first. No leases or expiry: a stale claim is an old `in-progress` dossier, cleared by hand.
- **D7. No server.** An agent needs only git, and the optional hook script comes with the store; the only thing that goes out is the git remote. No HTTP or MCP endpoint, so no extra attack surface. Someone on dots or Muse typically runs one agent per store, so local hooks are enough.
- **D8. The name is dossier** (see The name).

Settled 2026-12-09, while writing version 1:

- **D9. A dossier is always a file; its artifacts go in a folder beside it.** `x.md` keeps its files in `x/`, created with the first artifact. The path never changes, so D5 holds, and two agents creating `x.md` still collide. Rejected: always a folder (`x/README.md`, a folder for every one-line todo), and a file that becomes `x/index.md` (a rename, and `x.md` and `x/index.md` would not conflict). Cost: closing a dossier removes two paths.
- **D10. The spec's form:** one `SPEC.md` with a version number; a store states it in its `AGENTS.md` as `dossier spec: 1`. The example store is `example/`, copied out to start a store; its hooks live in `hooks/`.
- **D11. Statuses have categories:** `done` and `canceled` are closed, everything else is open; a store with other words says which are closed (after GitLab, see Research).
- **D12. License: MIT.**

Settled 2026-12-09, while reviewing the README:

- **D13. The pitch is ownership.** The README leads with personal lock-in (your agent is becoming hard to leave) and owning your work; "one list of what is open" and artifacts beside their todo come after, as consequences. It also says what ownership does not give: an agent still sees what it works on.

Settled 2026-12-09, after an agent set up a store in a restricted cloud environment (SSH reset, hooks turned off, scripts flagged):

- **D14. Setup proves each step by its effect.** A config that "worked" may be stripped and a configured hook may never run, so `docs/setup.md` checks results: a bad commit is refused, the remote has `HEAD`, the executable bits survive. It also lists the example's executables up front for review, gives an order of credential routes with troubleshooting, and ends by agreeing day-to-day use with the owner. Not a setup script: it would be one more executable to trust, in exactly the environments that flag them (D2).
- **D15. A snapshot upload is not a remote.** A connector that uploads files loses history and executable bits and gives no claims; setup must not report it as done.
- **D16. Agent memory holds the pointer and the access, not the rules.** Where the store is and how this machine reaches it go in an agent's memory; how the owner works goes in the store's `AGENTS.md` (D4). The example's `AGENTS.md` says "with a remote" where it pulls and pushes, so adding a remote later needs no edit.

**Rejected, and why:**
- A separate task database or app (Hermes, OpenClaw): spreads work over stores, no diffable history.
- Adopting Backlog.md: a tool for code repos, not a convention.
- Random short IDs and a `source` field: git already gives conflicts and authorship.
- A log section in each dossier: history belongs in commits (D5).
- Leases, a server-side hook enforcing claims, exchange repos per cloud agent: built for many agents writing at once, which the target users rarely have.
- A public HTTP/MCP server for cloud agents: new public surface; agents only need git (D7).
- A CLI or a local MCP server in v1: claims and history are plain git, creating and listing items is what agents already do, and a binary must be installed first, which is a hurdle for an agent on dots or Muse (D2).
- Names considered and dropped: openloops, klus, zaak, opdracht, kwestie, farde, baton, workpile, caseload, agenda, folio.

## Draft of the spec

The shape agreed before writing; the finished text is [SPEC.md](../SPEC.md).

**Required core:**
- A git repo.
- One Markdown file per dossier, or a folder per dossier with an index file once it has artifacts.
- Frontmatter with `title` and `status`.

**Recommended:**
- A status vocabulary, for example `triage | open | in-progress | review | waiting | blocked | done | canceled`, with `waiting_on` and `follow_up` for `waiting`. Dossiers filed by agents start in `triage`.
- `due`, `priority`, `assignee` (also the claim, D6), `type` when a store mixes kinds (task, lead, bid, …).
- Links as `relates` and `blocks`, and references into other repos as `<repo>:<path>`.
- Commit messages that name the dossier, with trailers for status changes.

**Optional practices, each with its trade-off:**
- Done dossiers: delete (`git rm`; history keeps them, the tree stays small), move to `archive/`, or keep with `status: done` (easy to reuse an old proposal).
- Review on a branch: an agent works on `review/<dossier>`; merging approves, deleting rejects. Clean and git-native, but more work than a `review` status on main.
- A tag on the commit that was sent (`sent/<dossier>`), so "exactly what I sent" stays retrievable.
- Git LFS for large artifacts.
- A hook script via `core.hooksPath`: a pre-commit check of the core, optionally a commit-msg check of the trailers. POSIX shell, kept in the store, so it works wherever git works with nothing to install. Advisory; an agent can bypass it.
- A view for the person (what is due, waiting or in review): a script in the store. A personal convenience, not part of the convention.

## Open questions

- **Trailers for many dossiers in one commit:** v1 puts the path first (`Status: <path> a -> b`). Watch whether agents get this right or whether one dossier per commit should become the rule.

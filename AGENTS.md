# AGENTS.md: dossier

dossier is a convention: one git repo of Markdown work items (todos and the artifacts they produce) that any AI agent can read and write. This repo holds the spec, the README on the way of working, an example store and an optional hook script. **No tool or binary in v1.**

Read [docs/design.md](docs/design.md) first: the goal, the research behind it, decisions D1–D12 and the open questions. Don't reopen a decision without a new reason; say so if you have one.

## Layout

- `SPEC.md`: the spec (version 1). `README.md`: the way of working and the name.
- `docs/setup.md`: setup steps an agent follows when the owner points it there (linked from the README by its public URL).
- `example/`: a store to copy, with an opinionated `AGENTS.md`, invented dossiers, `hooks/` and `view` (POSIX sh and awk).
- `tests/hooks.sh`: tests for the example hooks. Run `tests/hooks.sh sh` and `tests/hooks.sh dash` after changing a hook.

## Rules

- **This repo is meant to be public.** Nothing from the owner's private projects goes in: no project names, hosts, paths or people. Examples in the spec and the example store are invented.
- **Optional by default.** The spec requires as little as possible; everything else is a recommendation or an optional practice with its trade-off. When in doubt, make it optional and show it in the example store.
- **Git-native.** Prefer what git already does (paths, authors, commits, conflicts, branches, tags) over new fields or files.
- **Plain, short English.** The spec should read in a few minutes, for people and for agents.
- **Commits:** plain git, a short subject naming what changed (`spec: …`, `example: …`). No attribution trailers. The public repo is github.com/wesleydv/dossier; pushing is the owner's call.
- Files matching `*.local.md` are gitignored and may hold private context for the owner's sessions.

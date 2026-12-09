# Set up a dossier store

These steps are for an agent setting up a store for its owner; a person can follow them too. Where a step says to ask the owner, ask: don't guess. If a command fails, stop and tell the owner.

## 1. Ask the owner

- **New or existing?** If they already have a store, go to step 5.
- **Where does it live?** A new folder that does not exist yet. Then: does it need a remote?
  - **No remote:** one folder that agents on this machine take turns in. They share one working tree and index, so only one agent edits, stages and commits at a time.
  - **A remote:** needed when agents work at the same time or on another machine (a cloud agent, a second computer). Each agent works in a clone of its own. The remote is a private repository on a git host, or a bare repository on this machine (`git init --bare -b main ~/work.git`) when every agent runs here.
- **Your name.** You commit under a name no other agent of theirs uses. Git keeps `user.name` per checkout, so set it with `git config` only in a clone that is yours alone. In a shared folder, leave it unset and pass it on each commit: `git -c user.name="$me" -c user.email="$me@agents.invalid" commit …`.
- **Their choices.** Go through the [example `AGENTS.md`](../example/AGENTS.md) with them: statuses and which ones are closed, who accepts triage, how reviews and done work go, whether anything is tagged when it goes out.

## 2. Create the store

Set `store` to the folder the owner chose. The `test` stops the setup if it already exists: copying into an existing folder nests the example inside it, and in an existing repo `git add -A` would commit unrelated files.

```sh
store="$HOME/work"   # the folder the owner chose
test ! -e "$store" &&
src=$(mktemp -d) &&
git clone --depth 1 https://github.com/wesleydv/dossier.git "$src" &&
cp -R "$src/example" "$store" &&
rm -rf "$src" &&
cd "$store" &&
git init -b main
```

Then fit the copy to the owner:

- Delete the example dossiers and their folders. Keep `AGENTS.md`, `README.md`, `hooks/` and `view`.
- Rewrite `AGENTS.md` with the owner's choices, and drop the example rows under "Other repos".
- Make the tooling match `AGENTS.md`: `STATUSES` and `ARCHIVE` at the top of `hooks/pre-commit`, and `CLOSED` at the top of `view`. Leave `STATUSES` empty to accept any status.
- **No remote:** in `AGENTS.md`, drop the pull and push steps from "Commits", "Claiming" and "Sending". On one machine the commit is the claim. Put them back when a remote is added.

```sh
me="<your name>"
git config core.hooksPath hooks &&    # checks each commit against AGENTS.md's rules
git add -A &&
git -c user.name="$me" -c user.email="$me@agents.invalid" commit -m "Start the dossier store"
```

`./view` should run and show nothing open.

## 3. Give each agent its own access (if the remote is on a git host)

The owner creates an **empty, private** repository on their git host, or you do it if you have access and they agree. Empty means no README, license or `.gitignore`: those make the first push fail.

Every agent that pushes needs a git credential **on its own machine**, starting with the one making the first push in step 4. Signing in to the git host in a browser does not count. Give each agent access to this one repository only, with write access:

- **SSH:** generate a key on the agent's machine; the owner adds the public key to this repository with write access (on GitHub: a deploy key with "Allow write access"). Use a `git@…` remote URL with it.
- **HTTPS:** the owner creates a token limited to this repository, with write access to its contents and an expiry (on GitHub: a fine-grained token with "Contents: Read and write"). Store it in a git credential helper, and plan for renewing it.

A private key or token never goes into chat, a dossier, a commit or the remote URL.

## 4. Add the remote (if needed)

```sh
url="git@github.com:OWNER/REPO.git"   # set this first: the repository's URL, or "$HOME/work.git" for a bare repository here
git remote add origin "$url" &&
git push -u origin main
```

For a bare repository on this machine, create it before the `git remote add`:

```sh
git init --bare -b main "$url"        # without -b main, a clone can come up empty
```

If the push is refused because the remote has commits, stop and ask. Never force-push a store. Each agent then clones the remote into a folder of its own; the folder from step 2 can be the owner's clone.

## 5. Check, for each agent

1. Get the store: clone the remote into a folder of your own, or, with no remote, use the shared folder when no other agent is working in it. Read its `AGENTS.md` and follow it.
2. Set your name as in step 1: `git config` in a clone of your own, on each commit in a shared folder.
3. Use only the tools the store has. If it has `hooks/` and `git config core.hooksPath` prints nothing, run `git config core.hooksPath hooks`; never replace a hook setting that is already there. If it has `./view`, run it.
4. Make a first real commit: a dossier the owner asked for. Any hooks must accept it without `--no-verify`, and `git log -1` must show your name.
5. **With a remote:** a clone only proves read access. Push, then check that the branch you pushed has your commit on the remote:

   ```sh
   branch=$(git branch --show-current)
   git push origin "$branch"
   test "$(git ls-remote origin "refs/heads/$branch" | cut -f1)" = "$(git rev-parse HEAD)" && echo pushed
   ```

Then tell the owner what you set up, where the store is, and anything still left for them to do.

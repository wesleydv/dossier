# Set up a dossier store

These steps are for an agent setting up a store for its owner; a person can follow them too. Where a step says to ask the owner, ask: don't guess. If a command fails, stop and tell the owner.

Three rules hold throughout:

- **Prove each step by its effect, not by its exit code.** A `git config` that "worked" can be stripped by the environment, and a hook that is configured may never run. Each step below says how to check it.
- **Use only routes the environment and the owner allow.** SSH on port 443 and the environment's own proxy are routes it offers; turning off a check, getting around a scan or tunnelling past a block is not. When the environment flags or blocks something (a downloaded script, a port, a hook), or the proxy, the git host or the owner says no, stop, say what happened, and ask the owner.
- **A private key or token never goes into chat, a dossier, a commit or a remote URL.**

## 0. Look at the environment

Before you ask anything, find out what this machine allows. Cloud and sandboxed agents differ a lot here.

```sh
git --version && command -v sh awk ssh
env | grep -io '^[a-z_]*proxy' | sort -u   # proxy variables, names only: their values can hold credentials
```

Then answer for yourself, and tell the owner what you don't know:

- **Does this machine keep files between sessions?** Your home folder, `~/.ssh`, the global git config. If not, a key or a config setting made today is gone tomorrow; see [Keep the access working](#keep-the-access-working).
- **Can it reach the git host, and how?** Direct, or only through an HTTPS proxy. Step 3 tests this.
- **Is it sandboxed?** Some environments block or flag downloaded scripts, or turn git hooks off. Step 2 and step 5 find out.

## 1. Ask the owner

- **New or existing?** If they already have a store, go to step 5.
- **Where does it live?** A new folder that does not exist yet. Then: does it need a remote?
  - **No remote:** one folder that agents on this machine take turns in. They share one working tree and index, so only one agent edits, stages and commits at a time.
  - **A remote:** needed when agents work at the same time or on another machine (a cloud agent, a second computer). Each agent works in a clone of its own. The remote is a private repository on a git host, or a bare repository on this machine (`git init --bare -b main ~/work.git`) when every agent runs here.
- **Your name.** You commit under a name no other agent of theirs uses. Git keeps `user.name` per checkout, so set it with `git config` only in a clone that is yours alone. In a shared folder, leave it unset and pass it on each commit: `git -c user.name="$me" -c user.email="$me@agents.invalid" commit …`.
- **Statuses and done work.** Go through the [example `AGENTS.md`](../example/AGENTS.md) with them for what the tooling needs: which statuses, which of those are closed, and whether done dossiers are deleted, archived or kept. The rest of how they work comes in step 6, once the store works.

## 2. Create the store

Fetch the example and look at it before you copy or run anything:

```sh
src=$(mktemp -d) &&
git clone --depth 1 https://github.com/wesleydv/dossier.git "$src" &&
git -C "$src" rev-parse HEAD &&                 # tell the owner which version you copied
find "$src/example" -type f -perm -u+x          # the executables: expect exactly three
```

The three are `hooks/pre-commit` and `hooks/commit-msg`, which git runs on each commit once hooks are turned on (they check dossiers and status trailers and refuse a bad commit), and `view`, which lists open work. They are POSIX sh and awk, under 300 lines together; they read the repo and print, and write nothing and use no network. **Read them before you run them,** and tell the owner what they are. If your environment flags them, stop and ask the owner; it is their call. The store works without them: leave `hooks/` and `view` out if the owner prefers. Then skip every line below that names them: the `STATUSES` and `CLOSED` check, `core.hooksPath`, the executable-bit checks, `./view`, and the lines marked `# hooks` in step 5.

Set `store` to the folder the owner chose. The `test` stops the setup if it already exists: copying into an existing folder nests the example inside it, and in an existing repo `git add -A` would commit unrelated files.

```sh
store="$HOME/work"   # the folder the owner chose
test ! -e "$store" &&
cp -R "$src/example" "$store" &&
rm -rf "$src" &&
cd "$store" &&
git init -b main
```

Then fit the copy to the owner:

- Delete the example dossiers and their folders. Keep `AGENTS.md`, `README.md`, `hooks/` and `view`.
- Rewrite `AGENTS.md` with the owner's choices so far, and drop the example rows under "Other repos". Its "What goes here" keeps the example's default (all todos and their artifacts) until step 6; if setup stops before then, tell the owner that default is in place.
- Make the tooling match `AGENTS.md`: `STATUSES` and `ARCHIVE` at the top of `hooks/pre-commit`, and `CLOSED` at the top of `view`. Leave `STATUSES` empty to accept any status.

The example's `AGENTS.md` says "with a remote" where it pulls and pushes, so it needs no change when a remote is added later. Check the fit:

```sh
find . -name '*.md' ! -path './.git/*'     # only AGENTS.md, README.md and dossiers the owner wants
grep -n 'example\.com' AGENTS.md           # nothing: the example "Other repos" row is gone
grep -n 'closed\.' AGENTS.md; grep -n '^STATUSES=\|^ARCHIVE=' hooks/pre-commit; grep -n '^CLOSED=' view
                                           # the same statuses, the same closed ones
```

Commit:

```sh
me="<your name>"
git config core.hooksPath hooks &&    # step 5 checks that the hooks really run
git add -A &&
git -c user.name="$me" -c user.email="$me@agents.invalid" commit -m "Start the dossier store" &&
git ls-files -s hooks view            # 100755 on each line: they kept their executable bit
```

`./view` should run and show nothing open.

## 3. Give each agent its own access (if the remote is on a git host)

The owner creates an **empty, private** repository on their git host, or you do it if you have access and they agree. Empty means no README, license or `.gitignore`: those make the first push fail.

Every agent that pushes needs a git credential **on its own machine**, starting with the one making the first push in step 4. Signing in to the git host in a browser does not count. Give each agent access to this one repository only, with write access. Choose in this order:

1. **SSH with a deploy key.** Best when the machine keeps files between sessions: scoped to one repository, nothing to renew, and the private key never leaves the machine.
2. **HTTPS with a token,** when SSH cannot get out or the machine cannot keep a key but has a place for secrets. It expires, so it needs renewing.
3. **Not a remote:** a connector or app that uploads files to the git host for you. See [A snapshot upload is not a remote](#a-snapshot-upload-is-not-a-remote).

**SSH.** Make a key for this store only, and give the owner the public half:

```sh
ssh-keygen -t ed25519 -N "" -C "dossier-$me" -f ~/.ssh/dossier_ed25519
cat ~/.ssh/dossier_ed25519.pub   # the owner adds it to the repository with write access
```

On GitHub that is a deploy key with "Allow write access". Then test it (on another host, use its SSH address):

```sh
ssh -i ~/.ssh/dossier_ed25519 -o IdentitiesOnly=yes -T git@github.com
```

| Output | Means | Do |
|---|---|---|
| `Hi OWNER/REPO! You've successfully authenticated…` (exit code 1 is normal) | It works. | Go on. |
| `Permission denied (publickey)` | The network is fine; the key is not accepted. | Check the owner added this `.pub`, to this repository, and that you pass this key (`-i`, `IdentitiesOnly`). |
| `Host key verification failed`, or a question about authenticity | You don't know the host's key yet. | See [Host keys](#host-keys). Never turn off `StrictHostKeyChecking`. |
| `Connection reset`, `Connection closed`, `timed out`, `refused`, before any of the above | The network blocks SSH. | See [SSH is blocked](#ssh-is-blocked). |

**HTTPS.** The owner creates a token for this repository only, with write access to its contents and an expiry (on GitHub: a fine-grained token, "Only select repositories", "Contents: Read and write"). See [Tokens](#tokens) for getting it to you and keeping it.

## 4. Add the remote (if needed)

```sh
url="git@github.com:OWNER/REPO.git"   # set this first: the repository's URL, or "$HOME/work.git" for a bare repository here
```

For a bare repository on this machine, create it first:

```sh
git init --bare -b main "$url"        # without -b main, a clone can come up empty
```

Then check before the first push, and push:

```sh
git remote add origin "$url" &&
git ls-remote origin &&               # succeeds and prints nothing: you can read it, and it is empty
git push -u origin main &&
test "$(git ls-remote origin refs/heads/main | cut -f1)" = "$(git rev-parse HEAD)" && echo pushed
```

Ask the owner to confirm the repository is private, or check it yourself (on GitHub: `gh repo view OWNER/REPO --json visibility`). If `ls-remote` prints anything, the remote has commits: stop and ask. Never force-push a store. Each agent then clones the remote into a folder of its own; the folder from step 2 can be the owner's clone.

## 5. Check, for each agent

1. Get the store: clone the remote into a folder of your own, or, with no remote, use the shared folder when no other agent is working in it. Read its `AGENTS.md` and follow it.
2. Set your name as in step 1: `git config` in a clone of your own, on each commit in a shared folder.
3. Use only the tools the store has. If it has `hooks/` and `git config core.hooksPath` prints nothing, run `git config core.hooksPath hooks`; never replace a hook setting that is already there.
4. Prove the hooks run and the store works, end to end, with a test dossier. A refused commit is the proof: "hooks are configured" is not the same as "this commit was checked".

   ```sh
   me="<your name>"
   o=open; d=done      # an open and a closed status of this store, from its AGENTS.md
   c() { git -c user.name="$me" -c user.email="$me@agents.invalid" commit -q "$@"; }
   f="setup-check-$me-$(date +%Y%m%d%H%M%S).md"       # a new path each run: a deleted path is never reused
   git config --get core.hooksPath                                                   # hooks: must print "hooks"
   printf -- '---\nstatus: %s\n---\n' "$o" > "$f" && git add "$f"                   # hooks
   if c -m "${f%.md}: no title"; then echo "FAIL: pre-commit did not run"; git reset -q --soft HEAD~1   # hooks
   else echo "ok: pre-commit refused a dossier with no title"; fi                    # hooks
   printf -- '---\ntitle: Check the store setup\nstatus: %s\n---\n' "$o" > "$f" && git add "$f" && c -m "${f%.md}: file"
   ./view | grep -q "$f" && echo "ok: ./view lists it"
   git rm -q "$f"
   if c -m "${f%.md}: close"; then echo "FAIL: commit-msg did not run"; git reset -q --soft HEAD~1      # hooks
   else echo "ok: commit-msg refused a close with no trailer"; fi                    # hooks
   c -m "${f%.md}: $d" -m "Status: $o -> $d" && echo "ok: closed"
   ```

   The two refusals print the hooks' own messages; that is expected. A `FAIL` means your commits are not checked: see [Hooks don't run](#hooks-dont-run).
5. **With a remote:** a clone only proves read access. Push, and check what the remote has:

   ```sh
   git push
   git fetch -q && git status -sb | head -1              # "## main...origin/main", nothing after it
   test -z "$(git status --porcelain)" && echo clean
   test "$(git ls-remote origin refs/heads/main | cut -f1)" = "$(git rev-parse HEAD)" && echo "remote has HEAD"
   git ls-tree origin/main hooks/ view | cut -c1-6        # 100755 on each line
   git remote -v                                          # no token in any URL
   ```

Then tell the owner what you proved, and what you could not: for example "hooks don't run in this environment", or "the token expires on 2027-03-01".

## 6. Agree how the store is used

A working store is not yet a way of working. Once the checks pass, ask the owner how they want to use it from now on:

- **What goes in?** All their todos, or some areas only? What stays out? (Code stays in its own repo, referred to as `<repo>:<path>`; secrets never go in.)
- **Artifacts:** do drafts, proposals and notes for a dossier go in its artifact folder, rather than in your own files or a shared drive?
- **Your own todo list or memory:** should new todos go into the store instead? Should open ones you already hold be moved in now?
- **Triage:** what may agents file on their own, and who moves it out of `triage`?
- **Review:** what needs their yes before it goes out, and how do they want to hear that something is in `review`?
- **Waiting and blocked:** who follows up on a `follow_up` date, and how do they hear about it?
- **Done and sent:** confirm what happens to done dossiers, and whether what goes out is tagged.
- **Seeing it:** do they ask you, run `./view`, or want a summary at a set time?

Write the answers into the store's `AGENTS.md`, rewriting "What goes here" if they chose something narrower than the default, then commit and push: every agent reads it, so the owner never has to repeat them. In your own standing memory or instructions, keep only what is about you: where the store is, to read its `AGENTS.md` first, and how this machine reaches the remote. Not the rules themselves: a copy in one agent drifts from the store and ties the owner to that agent.

## Troubleshooting

### Hooks don't run

Find out who sets the hook path:

```sh
git config --show-origin --show-scope --get-all core.hooksPath
env | grep '^GIT_CONFIG'    # names and values of config forced by the environment
```

- **Nothing printed** after `git config core.hooksPath hooks`: the environment strips local git config. Set it again and check in a new shell; if it does not stay, it cannot be fixed from inside the store.
- **A value from `command line` or the environment** (often `/dev/null`): the environment turns hooks off on purpose. Don't work around it.

Either way, tell the owner that commits from this agent are not hook-checked. If the environment lets you run the store's scripts (step 2), ask whether you should run the checks by hand before each commit (`hooks/pre-commit` checks what is staged; `hooks/commit-msg <file>` checks a message in a file). If it blocks the scripts too, don't. Agents elsewhere still run the hooks.

### SSH is blocked

1. **Port 443.** Many hosts also take SSH on 443 (GitHub: `ssh.github.com`):

   ```sh
   ssh -i ~/.ssh/dossier_ed25519 -o IdentitiesOnly=yes -p 443 -T git@ssh.github.com
   ```

   The remote URL is then `ssh://git@ssh.github.com:443/OWNER/REPO.git`.
2. **Through the environment's HTTPS proxy.** If step 0 found a proxy variable, direct connections are probably blocked, even on 443. Ask the proxy for a CONNECT tunnel with a `ProxyCommand`, without printing the variable:

   ```sh
   p=${HTTPS_PROXY:-$https_proxy}
   case $p in *@*) echo "the proxy needs a password: use HTTPS (step 3)" ;; esac
   proxy=$(printf '%s' "$p" | sed 's|^[a-z]*://||; s|^.*@||; s|/.*$||')   # host:port only
   ssh -i ~/.ssh/dossier_ed25519 -o IdentitiesOnly=yes \
     -o ProxyCommand="nc -X connect -x $proxy %h %p" -p 443 -T git@ssh.github.com
   ```

   `nc -X` is OpenBSD netcat (macOS, `netcat-openbsd` on Debian); `socat`, `corkscrew` or `connect-proxy` do the same. If the proxy needs a password, don't copy it into a command, a config or a file: use HTTPS instead, where git reads the proxy variable itself. If the proxy refuses the tunnel (a `403`, `CONNECT … failed`, or the connection closes), it does not allow SSH: stop there.
3. **Still blocked:** use HTTPS with a token, which goes through the proxy like any web request.

### Host keys

Get the host's key from a source you trust before you connect, not from the connection itself. GitHub publishes its keys at `https://api.github.com/meta`, fetched over HTTPS; `github.com` and `ssh.github.com:443` use the same ones:

```sh
host='[ssh.github.com]:443'   # or github.com for port 22
curl -fsS https://api.github.com/meta | grep -oE '"(ssh-ed25519|ecdsa-sha2-nistp256|ssh-rsa) [^"]+"' |
  tr -d '"' | sed "s/^/$host /" >> ~/.ssh/known_hosts
ssh-keygen -l -F "$host"      # compare with "GitHub's SSH key fingerprints" in GitHub's docs
```

For another host, compare the fingerprint `ssh` shows with the one the host publishes. If they differ, stop.

### Keep the access working

Once a command works, make it stick, and check that it did in a new shell:

```sh
git config core.sshCommand "ssh -i $HOME/.ssh/dossier_ed25519 -o IdentitiesOnly=yes -o UserKnownHostsFile=$HOME/.ssh/known_hosts"
# add  -o ProxyCommand='nc -X connect -x host:port %h %p'  if you needed it
git config --get core.sshCommand
```

Spell out the key and `known_hosts` paths: some environments ignore `~/.ssh/config`. If the setting does not survive, set the same command as `GIT_SSH_COMMAND` in the environment's settings for variables, if it has them, and write it into your standing memory or instructions so your next session sets it first. It holds paths and a proxy address, no secret. If the key itself does not survive between sessions, SSH is the wrong route for this machine: use a token from the platform's secret store.

### Tokens

- **Getting it to you:** the owner puts the token where you can read it without it passing through chat: the platform's settings for secrets or environment variables, or a credential prompt they type into themselves. If chat is the only way, stop and choose another route.
- **Keeping it:** in a git credential helper, never in the remote URL. An OS keychain helper (`osxkeychain`, `libsecret`, `manager`) is best; `store` writes it in plain text to `~/.git-credentials`, so use that only on a machine that is this agent's alone. For a secret the platform gives you as a variable, a helper can read it at the moment git needs it:

  ```sh
  git config credential.https://github.com.helper \
    '!f() { test "$1" = get && echo username=x-access-token && echo "password=$DOSSIER_TOKEN"; }; f'
  ```

  Git asks a helper set in the global config first, so an existing one (another account's) can answer instead; `git config --show-origin --get-all credential.helper` lists them.

- **Renewing it:** file a dossier, such as `renew-store-token.md`, with a `due` date a week before the token expires. The date only, never the token.
- **Checking it:** `git ls-remote origin` proves read access; only a push proves write access.

### A snapshot upload is not a remote

A connector or app that uploads files to the git host (through OAuth, an "upload" or "create file" action) makes a snapshot, not a clone. It can drop the history and the executable bit on `hooks/` and `view`, and it gives no pull or push, so no claims. Never report it as a working remote. If it is the only route, tell the owner plainly what it is and what is missing, and leave step 4 undone.

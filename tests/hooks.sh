#!/bin/sh
# Tests for example/hooks: copies the example store to a temp dir and commits good and bad changes.
# Usage: tests/hooks.sh [shell]   (default sh; also run with dash)
SH=${1:-sh}
REPO=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
cp -R "$REPO/example/." "$T"; cd "$T" || exit 1
git init -q; git config user.name test; git config user.email test@example.com
# Run the hooks under the chosen shell.
mkdir .wrap; printf ".wrap\nout\n" > .git/info/exclude
for h in pre-commit commit-msg; do
	printf '#!/bin/sh\nexec %s "$(git rev-parse --show-toplevel)/hooks/%s" "$@"\n' "$SH" "$h" > .wrap/$h; chmod +x .wrap/$h
done
git config core.hooksPath .wrap
failed=0
t() { desc=$1; expect=$2; shift 2; if "$@" >out 2>&1; then r=ok; else r=refused; fi
  if [ "$r" = "$expect" ]; then echo "PASS $desc ($r)"; else echo "FAIL $desc (got $r)"; cat out; failed=1; fi; }
t "initial commit" ok sh -c 'git add -A && git commit -qm start'
printf -- '---\ntitle: X\nstatus: open\n---\n' > new-thing.md
t "valid new dossier" ok sh -c 'git add new-thing.md && git commit -qm "new-thing: file"'
printf 'no frontmatter\n' > bad.md
t "no frontmatter" refused sh -c 'git add bad.md && git commit -qm bad'
git reset -q; rm bad.md
printf -- '---\ntitle: X\nstatus: someday\n---\n' > bad.md
t "unknown status" refused sh -c 'git add bad.md && git commit -qm bad'
git reset -q; rm bad.md
printf -- '---\ntitle: X\nstatus: open\ndue: next friday\n---\n' > bad.md
t "bad date" refused sh -c 'git add bad.md && git commit -qm bad'
git reset -q; rm bad.md
printf -- '---\nstatus: open\n---\n' > bad.md
t "no title" refused sh -c 'git add bad.md && git commit -qm bad'
git reset -q; rm bad.md
printf '# notes, no frontmatter\n' > bids/harbor-museum/notes.md
t "artifact without frontmatter" ok sh -c 'git add bids/harbor-museum/notes.md && git commit -qm "bids/harbor-museum: notes"'
t "rename refused" refused sh -c 'git mv call-plumber.md plumber.md && git commit -qm rename'
git reset -q --hard
mkdir -p archive
t "archive refused by default" refused sh -c 'git mv new-thing.md archive/new-thing.md && git commit -qm "new-thing: archive" -m "Status: open -> open"'
sed -i.bak 's/^ARCHIVE=""/ARCHIVE="archive"/' hooks/pre-commit && rm hooks/pre-commit.bak
t "archive allowed when set" ok sh -c 'git commit -qm "new-thing: archive" -m "Status: open -> open"'
git checkout -q hooks/pre-commit
sed -i.bak 's/status: open/status: waiting/' call-plumber.md && rm call-plumber.md.bak
t "status change, no trailer" refused sh -c 'git add call-plumber.md && git commit -qm "call-plumber: wait"'
t "status change, trailer" ok sh -c 'git commit -qm "call-plumber: wait" -m "Status: open -> waiting"'
sed -i.bak 's/status: waiting/status: open/' call-plumber.md && rm call-plumber.md.bak
t "status change, path trailer" ok sh -c 'git add call-plumber.md && git commit -qm "call-plumber: back" -m "Status: call-plumber.md waiting -> open"'
t "malformed trailer" refused sh -c 'git commit -q --allow-empty -m "x" -m "Status: open"'
t "delete, artifact folder left" refused sh -c 'git rm -q bids/harbor-museum.md && git commit -qm "bids/harbor-museum: done" -m "Status: review -> done"'
git reset -q --hard
t "delete without trailer" refused sh -c 'git rm -q -r bids/harbor-museum.md bids/harbor-museum && git commit -qm "bids/harbor-museum: done"'
t "delete with trailer" ok sh -c 'git commit -qm "bids/harbor-museum: done" -m "Status: review -> done"'
t "body edit, no status change" ok sh -c 'echo more >> renew-passport.md && git commit -qam "renew-passport: note"'
exit $failed

#!/usr/bin/env bash
# End-to-end test: Docker containers act as new users installing ewen-skills, the way the README says.
# The working tree (committed or not) is served inside the container as a git repo, like GitHub would be.
# Needs Docker and the network (the third-party plugins come from GitHub). Not part of CI.
#   bash tests/e2e/run.sh                 every scenario
#   bash tests/e2e/run.sh claude keep     some of them: claude codex skills keep update migrate guide reset browser
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# Snapshot the working tree as a commit with a separate index: the real index, branch and refs stay as they are.
export GIT_INDEX_FILE="$tmp/index"
git -C "$root" read-tree HEAD
git -C "$root" add -A
tree=$(git -C "$root" write-tree)
commit=$(git -C "$root" commit-tree "$tree" -p HEAD -m "e2e snapshot")
unset GIT_INDEX_FILE
git init -q --bare "$tmp/srv/skills.git"
# "main" is the last release that still had superpowers-picks, skill-creator and the Playwright server
# (PR #2), so the update scenario has leftovers to find.
old_release=452047091252f0f20e3d720fdcb898e0e68007f3
git -C "$root" push -q "$tmp/srv/skills.git" "$commit:refs/heads/test-branch" "$old_release:refs/heads/main"
git -C "$tmp/srv/skills.git" update-ref refs/heads/feat/project-1-marketplace d23f69db8cfa983984f5e32e9ec1951e20b638a2
git -C "$tmp/srv/skills.git" symbolic-ref HEAD refs/heads/main
# Reset accepts only main. Make the same snapshot available as a second repository.
git clone -q --bare "$tmp/srv/skills.git" "$tmp/srv/current.git"
git -C "$tmp/srv/current.git" update-ref refs/heads/main refs/heads/test-branch
echo "serving the working tree as test-branch ($(git -C "$root" rev-parse --short HEAD) + uncommitted changes), and the old release as main"

# Keep long-running shells on the same snapshot even if the host files change mid-test.
git -C "$root" archive "$commit" README.md docs/setup.md docs/guide.md tests/e2e | tar -x -C "$tmp"
docker build -q -t ewen-skills-e2e "$tmp/tests/e2e" >/dev/null
docker run --rm -v "$tmp/srv:/srv:ro" -v "$tmp/tests/e2e:/e2e:ro" -v "$tmp/README.md:/README.md:ro" -v "$tmp/docs:/docs:ro" ewen-skills-e2e bash /e2e/scenarios.sh "$@"

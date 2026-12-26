#!/usr/bin/env bash
# prepush_guard.sh [CHECKOUT]: refuse a push while a rebase, merge, cherry-pick or revert is stopped half way in
# CHECKOUT (default: the current directory; a worktree works too), or while files are left unmerged (Coach 55, for
# the Lead: four lanes slipped on 2026-12-25 pushing from a stopped rebase). Call it first in a lane's push gate:
#   tools/prepush_guard.sh <checkout> || exit 1
# Exit 0: nothing in progress (prints "prepush_guard: clean"); 1: something stopped (says what and how to go on);
# 2: not a git checkout.
dir="${1:-.}"
cd "$dir" 2>/dev/null || { echo "prepush_guard: no such directory: $dir"; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "prepush_guard: not a git checkout: $dir"; exit 2; }
bad=()
for p in rebase-merge rebase-apply; do
	[ -e "$(git rev-parse --git-path "$p")" ] && bad+=("a rebase is stopped ($p): finish it (git rebase --continue) or git rebase --abort")
done
[ -e "$(git rev-parse --git-path MERGE_HEAD)" ] && bad+=("a merge is stopped: commit it or git merge --abort")
[ -e "$(git rev-parse --git-path CHERRY_PICK_HEAD)" ] && bad+=("a cherry-pick is stopped: git cherry-pick --continue or --abort")
[ -e "$(git rev-parse --git-path REVERT_HEAD)" ] && bad+=("a revert is stopped: git revert --continue or --abort")
u=$(git diff --name-only --diff-filter=U 2>/dev/null | head -5 | tr '\n' ' ')
[ -n "$u" ] && bad+=("unmerged files: $u")
if [ ${#bad[@]} -gt 0 ]; then
	echo "prepush_guard: REFUSED in $(pwd) (branch: $(git symbolic-ref -q --short HEAD || echo 'detached HEAD'))"
	for b in "${bad[@]}"; do echo "  - $b"; done
	exit 1
fi
echo "prepush_guard: clean ($(git symbolic-ref -q --short HEAD || echo 'detached HEAD') at $(git rev-parse --short HEAD))"

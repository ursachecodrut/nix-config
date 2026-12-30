#!/bin/zsh
# Create a herdr worktree as a sibling of the main repo: ../<repo>-<branch-slug>
# Then open two tabs in it: "code" (vim .) and "pi".
set -euo pipefail
herdr=${HERDR_BIN_PATH:-herdr}
common=$(git -C "${HERDR_ACTIVE_PANE_CWD:-$PWD}" rev-parse --path-format=absolute --git-common-dir)
root=${common:h}   # main checkout, even when invoked from inside a worktree
read "branch?New worktree branch: "
[[ -n $branch ]] || exit 0
dest=${root:h}/${root:t}-${branch//\//-}
out=$($herdr worktree create --cwd "$root" --branch "$branch" --path "$dest" --focus) \
  || { print "failed, press any key"; read -k1; exit 1; }

ws=$(/usr/bin/jq -r '.result.workspace.workspace_id' <<<"$out")
$herdr tab rename "$(/usr/bin/jq -r '.result.tab.tab_id' <<<"$out")" code >/dev/null
$herdr pane run "$(/usr/bin/jq -r '.result.root_pane.pane_id' <<<"$out")" "vim ." >/dev/null
pi_pane=$($herdr tab create --workspace "$ws" --cwd "$dest" --label pi --no-focus | /usr/bin/jq -r '.result.root_pane.pane_id')
$herdr pane run "$pi_pane" "pi" >/dev/null

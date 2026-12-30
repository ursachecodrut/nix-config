#!/bin/zsh
# created: link gitignored personal files, start the Pitchfork stack in a bottom pane, open claude.
# removed: prune the Pitchfork containers/volumes the deleted worktree left behind.
set -euo pipefail
herdr=${HERDR_BIN_PATH:-herdr}
data=$(/usr/bin/jq -c '.data // .' <<<"$HERDR_PLUGIN_EVENT_JSON")
wt=$(/usr/bin/jq -r '.worktree.path' <<<"$data")
main=$(/usr/bin/jq -r '.workspace.worktree.repo_root // empty' <<<"$data")
main=${main:-$HOME/PDQ/houston}
[[ -f $main/pitchfork.toml ]] || exit 0   # Houston only

case $1 in
created)
  for f in AGENTS.local.md CLAUDE.local.md .claude/settings.local.json docs/agents; do
    [[ -e $main/$f && ! -e $wt/$f ]] && mkdir -p $wt/${f:h} && ln -s $main/$f $wt/$f
  done
  # copy, not link: shards/worktree_label are per worktree
  [[ -f $main/pitchfork.local.toml && ! -e $wt/pitchfork.local.toml ]] && cp $main/pitchfork.local.toml $wt/

  ws=$(/usr/bin/jq -r '.workspace.workspace_id' <<<"$data")
  pane=$($herdr pane list --workspace $ws | /usr/bin/jq -r '.result.panes[0].pane_id')
  stack=$($herdr pane split $pane --direction down --ratio 0.25 --cwd $wt --no-focus | /usr/bin/jq -r '.result.pane.pane_id')
  $herdr pane run $stack "task standalone:start"
  $herdr pane run $pane "claude"
  ;;
removed)
  /opt/homebrew/bin/mise x -C $main -- task -d $main standalone:prune
  ;;
esac

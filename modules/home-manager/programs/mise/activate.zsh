# mise from Homebrew. Stock activation runs `mise hook-env` on every prompt (~25ms);
# this only runs it on cd, after a mise command, or when a config or install changed.
if (( $+commands[mise] )); then
  _cached_init mise activate zsh
  source $REPLY

  zmodload -F zsh/stat b:zstat
  autoload -Uz add-zsh-hook
  add-zsh-hook -d precmd _mise_hook_precmd
  add-zsh-hook -d chpwd _mise_hook_chpwd

  _mise_signature() {
    local dir=$PWD
    local -a files mtimes
    while true; do
      files+=($dir/{,.}mise{,.local}.toml(N) $dir/.tool-versions(N) $dir/{,.}mise/config{,.local}.toml(N) $dir/.config/mise.toml(N) $dir/.config/mise/config{,.local}.toml(N))
      [[ $dir == / ]] && break
      dir=${dir:h}
    done
    files+=(~/.config/mise/conf.d/*.toml(N) ~/.local/share/mise/installs(N) ~/.local/share/mise/installs/*(N/))
    (( $#files )) && zstat -A mtimes +mtime -- $files
    REPLY="$PWD|$files|$mtimes"
  }

  _mise_refresh() {
    _mise_signature
    [[ $REPLY == $_mise_last ]] && return
    typeset -g _mise_last=$REPLY
    _mise_hook
  }
  add-zsh-hook chpwd _mise_refresh
  add-zsh-hook precmd _mise_refresh

  functions[_mise_command]=$functions[mise]
  mise() {
    _mise_command "$@"
    local ret=$?
    _mise_last=
    return $ret
  }

  # activation above already loaded the current directory
  _mise_signature
  typeset -g _mise_last=$REPLY
fi

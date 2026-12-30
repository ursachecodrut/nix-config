# Faster zsh startup: init scripts are generated at build time or cached,
# instead of running every tool on each new shell.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  mkInit =
    name: command:
    pkgs.runCommandLocal "${name}-init.zsh" { } ''
      export HOME="$TMPDIR"
      ${command} > "$out"
    '';
  starship = mkInit "starship" "${lib.getExe config.programs.starship.package} init zsh --print-full-init";
  zoxide = mkInit "zoxide" "${lib.getExe config.programs.zoxide.package} init zsh ${lib.concatStringsSep " " config.programs.zoxide.options}";
  fzf = mkInit "fzf" "${lib.getExe config.programs.fzf.package} --zsh";
in
{
  programs = {
    starship.enableZshIntegration = lib.mkForce false;
    zoxide.enableZshIntegration = lib.mkForce false;
    fzf.enableZshIntegration = lib.mkForce false;

    zsh = {
      completionInit = ''
        autoload -Uz compinit
        _zcompdump="$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
        # rebuilt after a switch (see activation below) or when Homebrew adds completions
        if [[ -s $_zcompdump && ! /opt/homebrew/share/zsh/site-functions -nt $_zcompdump ]]; then
          compinit -C -d "$_zcompdump"
        else
          mkdir -p "''${_zcompdump:h}"
          rm -f "$_zcompdump"
          compinit -d "$_zcompdump"
          zcompile "$_zcompdump"
        fi
        unset _zcompdump
      '';

      initContent = lib.mkMerge [
        (lib.mkOrder 540 ''
          # Print the init script of a tool installed outside Nix, once per version.
          # Usage: _cached_init <binary> <args...>; sets REPLY to the cached file
          _cached_init() {
            local bin=''${commands[$1]:A}
            REPLY="$HOME/.cache/zsh/$1-''${''${bin//\//_}#_}.zsh"
            [[ -s $REPLY ]] && return
            mkdir -p "''${REPLY:h}"
            rm -f "$HOME/.cache/zsh/$1-"*(N)
            # a PATH snapshot must not be cached
            "$@" | grep -v '^export PATH=' > "$REPLY.$$" && mv "$REPLY.$$" "$REPLY"
          }
        '')
        (lib.mkOrder 910 ''
          if [[ -o zle ]]; then
            source ${fzf}
          fi
          if [[ $TERM != dumb ]]; then
            source ${starship}
          fi
          source ${zoxide}
        '')
      ];
    };
  };

  home.activation.clearZshCompdump = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run rm -f "$HOME/.cache/zsh/zcompdump-"*
  '';
}

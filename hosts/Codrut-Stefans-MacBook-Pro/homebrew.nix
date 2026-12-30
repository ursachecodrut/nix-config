let
  trusted = name: {
    inherit name;
    trusted = true;
  };
in
{
  homebrew = {
    enable = true;

    # Switching stays fast and offline; run `brew upgrade` to update.
    # Every switch uninstalls packages that are not listed here.
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall";
    };

    taps = [
      "ampcode/tap"
      "anomalyco/tap"
      "can1357/tap"
      "dashbitco/tap"
      "devhub-tools/tap"
      "openai/tools"
      (trusted "launchdarkly/tap")
      (trusted "nikitabobko/tap")
      (trusted "railwaycat/emacsmacport")
    ];

    brews = [
      (trusted "ampcode/tap/ampcode")
      (trusted "anomalyco/tap/opencode-v2")
      (trusted "can1357/tap/omp")
      (trusted "railwaycat/emacsmacport/emacs-mac@29")
      "gdb"
      "hf"
      "ldcli"
      "mise" # houston and devops set a recent min_version
      "pre-commit"
      "pipes-sh"
      "python@3.12"
      "qemu"
      "unbound"
      "wxwidgets"

      # rover VM scripts
      (trusted "openai/tools/softnet")
      (trusted "openai/tools/tart")
    ];

    casks = [
      (trusted "anomalyco/tap/hex")
      (trusted "dashbitco/tap/chonk")
      (trusted "devhub-tools/tap/querydesk")
      (trusted "nikitabobko/tap/aerospace")
      "adobe-acrobat-reader"
      "android-platform-tools"
      "appcleaner"
      "bitwarden"
      "brave-browser"
      "bruno"
      "clickhouse"
      "discord"
      "etcher"
      "firefox"
      "ghostty"
      "herdr-app"
      "kitty"
      "linear"
      "obsidian"
      "raycast"
      "signal"
      "skim"
      "slack"
      "syncthing-app"
      "tailscale-app"
      "visual-studio-code"
      "vorssaint"
      "zoom"
    ];
  };
}

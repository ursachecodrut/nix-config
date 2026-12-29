{
  hmModules,
  pkgs,
  ...
}:

{
  imports = [
    "${hmModules}/common"
    "${hmModules}/misc/wallpaper"
    "${hmModules}/desktop/plasma"
    "${hmModules}/desktop/niri"
    "${hmModules}/programs/noctalia"
    "${hmModules}/programs/brave"
    "${hmModules}/programs/firefox"
    "${hmModules}/programs/kitty"
    "${hmModules}/programs/agents"
    "${hmModules}/programs/claude-code"
    "${hmModules}/programs/opencode"
    "${hmModules}/programs/pi-coding-agent"
    "${hmModules}/programs/signal"
    "${hmModules}/programs/mangohud"
    "${hmModules}/programs/lutris"
    "${hmModules}/programs/obsidian"
    "${hmModules}/programs/calibre"
    "${hmModules}/programs/obs-studio"
    "${hmModules}/programs/thunderbird"
    "${hmModules}/services/syncthing"
    "${hmModules}/services/kdeconnect"
  ];

  programs.home-manager.enable = true;

  signal.passwordStore = "kwallet6";

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/mailto" = "thunderbird.desktop";
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

  home.packages = with pkgs; [
    kdePackages.kate
    discord
    wl-clipboard
    xclip
    vlc
    localsend
    ncdu 
    kdePackages.filelight
    libreoffice-qt
    gimp3

    # gaming
    heroic
    protonup-qt
    vulkan-tools # vulkaninfo --summary
  ];

  home.stateVersion = "26.05";
}

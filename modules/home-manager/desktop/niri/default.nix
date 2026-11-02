{ pkgs, ... }:

{
  xdg.configFile."niri/config.kdl".text =
    builtins.replaceStrings [ "@gtkLaunch@" ] [ "${pkgs.gtk3}/bin/gtk-launch" ]
      (builtins.readFile ./config.kdl);

  catppuccin.cursors.enable = true;
  home.pointerCursor = {
    enable = true;
    size = 24;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "catppuccin-mocha-lavender-cursors";
    cursor-size = 24;
  };
}

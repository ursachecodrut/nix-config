{ userConfig, ... }:

{
  imports = [ ../steam ];

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  programs.gamemode = {
    enable = true;
    settings.general.renice = 10;
  };

  users.users.${userConfig.name}.extraGroups = [ "gamemode" ];
}

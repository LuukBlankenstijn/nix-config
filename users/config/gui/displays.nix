{
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  desktop = osConfig.cfg.userConfig.desktop;

  lid-guard = pkgs.writeShellApplication {
    name = "shikane-lid-guard";
    runtimeInputs = [
      pkgs.wlr-randr
      pkgs.jq
    ];
    text = ''
      grep -qs closed /proc/acpi/button/lid/*/state || exit 0
      wlr-randr --json | jq -r '
        if any(.[]; .enabled and (.name | startswith("eDP") | not))
        then .[] | select(.enabled and (.name | startswith("eDP"))) | .name
        else empty end' |
        while read -r output; do wlr-randr --output "$output" --off; done
    '';
  };

  display-layouts =
    pkgs.writers.writePython3Bin "display-layouts"
      {
        libraries = [ pkgs.python3Packages.tomli-w ];
        flakeIgnore = [ "E501" ];
      }
      (
        builtins.replaceStrings
          [ "@shikanectl@" "@notifySend@" "@systemctl@" "@lidGuard@" ]
          [
            (lib.getExe' pkgs.shikane "shikanectl")
            (lib.getExe' pkgs.libnotify "notify-send")
            (lib.getExe' pkgs.systemd "systemctl")
            (lib.getExe lid-guard)
          ]
          (builtins.readFile ./_assets/scripts/display-layouts.py)
      );
in
lib.mkIf (desktop.enable && desktop.displays.enable) {
  home.packages = [
    pkgs.wdisplays
    display-layouts
  ];

  xdg.desktopEntries.display-layouts = lib.mkIf (desktop.niri.enable && desktop.niri.noctalia.enable) {
    name = "Manage display layouts";
    exec = "display-layouts";
    icon = "video-display";
    terminal = false;
  };

  systemd.user.services.shikane = {
    Unit = {
      Description = "Apply saved display layouts with shikane";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStartPre = "${lib.getExe display-layouts} assemble";
      ExecStart = "${lib.getExe' pkgs.shikane "shikane"} -c %t/shikane/config.toml";
      ExecReload = [
        "${lib.getExe display-layouts} assemble"
        "${lib.getExe' pkgs.shikane "shikanectl"} reload"
      ];
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  desktop.binds.displaySettings = {
    key = "F2";
    command = [ (lib.getExe pkgs.wdisplays) ];
  };
}

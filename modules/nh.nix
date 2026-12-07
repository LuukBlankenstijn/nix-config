{ config, lib, ... }:
let
  cfg = config.cfg.nh;
in
lib.mkIf cfg.enable {
  programs.nh = {
    enable = true;
    flake = cfg.flake;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 30d --keep 5";
    };
  };
}

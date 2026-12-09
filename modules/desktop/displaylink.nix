{ config, lib, ... }:
lib.mkIf config.cfg.desktop.displaylink.enable {
  nixpkgs.overlays = [
    (final: prev: {
      displaylink = prev.displaylink.overrideAttrs (old: {
        src = final.fetchurl {
          inherit (old.src) name;
          url = "https://www.synaptics.com/sites/default/files/exe_files/2026-06/DisplayLink%20USB%20Graphics%20Software%20for%20Ubuntu6.3-EXE.zip";
          hash = old.src.outputHash;
        };
      });
    })
  ];

  services.xserver.videoDrivers = [
    "displaylink"
    "modesetting"
  ];

  systemd.services.dlm.wantedBy = [ "multi-user.target" ];
}

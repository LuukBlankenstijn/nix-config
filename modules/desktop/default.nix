{ ... }:
{
  imports = [
    ../common.nix
    ./hyprland.nix
    ./niri.nix
    ./display-manager.nix
    ./fingerprint-scanner.nix
    ./portals.nix
    ./hardware.nix
    ./bluetooth.nix
    ./power-management.nix
    ./printing.nix
    ./displaylink.nix
    ./virtualisation.nix
    ./services.nix
    ./shell.nix
    ./touchscreen.nix
  ];

  nixpkgs.config.allowUnfree = true;
}

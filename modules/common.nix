{ config, lib, pkgs, ... }:
{
  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  environment.systemPackages = with pkgs; [
    age
    btop
    git
    vim
    bind
    jq
    openssh
    ripgrep
    wget
    unzip
    zip
    tree
    file
  ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [
        "https://noctalia.cachix.org"
        "https://cache.luukblankenstijn.nl"
      ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "cache.luukblankenstijn.nl-1:kXSUjBK7KWqn9l5VKlAiHXA0t+Xq+D9XeqxXkgFAQfk="
      ];
    };

    gc = {
      automatic = !config.cfg.nh.enable;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    settings.trusted-users = [
      "root"
      "@wheel"
    ];
  };

  users.users.${config.cfg.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]
      ++ lib.optional config.cfg.networking.enable "networkmanager"
      ++ lib.optional config.cfg.networking.netbird.enable "netbird";
  };
  users.defaultUserShell = pkgs.zsh;
}

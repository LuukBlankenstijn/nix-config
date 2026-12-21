{ pkgs, ... }:
{
  imports = [
    ./disko.nix
    { hardware.facter.reportPath = ./facter.json; }
  ];

  cfg = {
    nh.enable = true;
    impermanence.enable = true;
    desktop = {
      enable = true;
      displayManager = {
        enable = true;
      };
      audio.enable = true;
      printing.enable = true;
      hardware.enable = true;
      displaylink.enable = true;
    };

    deviceCert.enable = true;
    services.alloy.enable = true;

    bluetooth.enable = true;
    boot.splash.enable = true;
    networking = {
      enable = true;
      wifi.enable = true;
      wireguard = {
        router.enable = true;
        gewis.enable = true;
      };
      netbird = {
        enable = true;
        profiles = {
          nb = {
            port = 51820;
            managementUrl = "https://netbird.luukblankenstijn.nl";
            ssh.enable = true;
            ssh.netbirdSsh = true;
          };
          nbg = {
            port = 51821;
            managementUrl = "https://nb.gewis.nl";
          };
        };
      };
    };
    laptop.enable = true;
    virtualisation = {
      docker.enable = true;
      podman.enable = true;
      libvirtd.enable = true;
      virtManager.enable = true;
    };

    users.luuk = {
      desktop = {
        enable = true;
        wallpaper = ../../assets/wallpapers/mountain-sunrise.jpg;
        displays.enable = true;
        hyprland = {
          enable = true;
          idle.enable = true;
          lock = {
            enable = true;
            wallpaper = ./../../assets/wallpapers/dreamy-night-landscape-mh.jpg;
          };
          paper.enable = true;
          shell.enable = true;
          picker.enable = true;
          pyprland.enable = true;
        };

        niri = {
          enable = true;
          outputs."eDP-1" = {
            mode = {
              width = 2880;
              height = 1800;
              refresh = 120.0;
            };
            scale = 2.0;
          };
        };

        cursor.enable = true;
        nautilus.enable = true;
        styling.enable = true;
        waybar.enable = true;
        keyring.enable = true;
        notifications.enable = true;

        terminal.enable = true;
        browser = {
          enable = true;
          deviceCert.enable = true;
          containers = {
            m-account = {
              color = "green";
              id = 1;
            };
            a-account = {
              color = "red";
              id = 2;
            };
          };
          extensions = [
            "ublock-origin"
            "bitwarden"
            "multi-account-containers"
            "vimium-c"
          ];
        };
        email.enable = true;
        bluetooth.enable = true;
        claudeDesktop.enable = true;
        element.enable = true;

        winapps.enable = true;
      };

      git.enable = true;
      neovim.enable = true;
      rbw.enable = true;
      omp = {
        enable = true;
        modelRoles = {
          default = "anthropic/claude-opus-5.5";
          advisor = "anthropic/claude-opus-5.5";
        };
      };
      pi.enable = true;
      opencode.enable = true;
      memo.enable = true;
      tunnelrs-ctl.enable = true;
      shell.enable = true;
      clipboard = {
        enable = true;
        history.enable = true;
      };

      extraPackages = with pkgs; [
        claude-code
        spotify
        discord
        signal-desktop
        eduvpn-client
        prismlauncher
        gnome-calculator
        slack
        gh
        gh-dash
        remmina
        bitwarden-desktop
        mattermost-desktop
        zmx
        (callPackage ../../pkgs/elegoo-slicer.nix { })
      ];

      extraGroups = [ "dialout" ];

      gewis.enable = true;
    };
  };
  services.udev.packages = [ pkgs.picotool ];
  boot = {
    loader = {
      efi = {
        canTouchEfiVariables = true;
      };
      systemd-boot = {
        configurationLimit = 20;
        enable = true;
      };
    };
    kernelModules = [ "iwlwifi" ];
    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  hardware.graphics = {
    extraPackages = [
      pkgs.intel-compute-runtime
      pkgs.intel-media-driver
    ];
  };

  system.stateVersion = "25.11";

  networking.hostId = "6bbc35ad";
}

{ pkgs, ... }:
{
  imports = [
    ./disko.nix
    { hardware.facter.reportPath = ./facter.json; }
  ];

  cfg = {
    impermanence.enable = true;
    desktop = {
      enable = true;
      displayManager = {
        enable = true;
      };
      audio.enable = true;
      printing.enable = true;
      hardware.enable = true;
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
          displays = {
            enable = true;
            profiles = [
              {
                name = "home-3mon";
                output = [
                  {
                    search = "n=eDP-1";
                    enable = true;
                    mode = "2880x1800@120Hz";
                    position = "2640,1080";
                    scale = 2.0;
                  }
                  {
                    search = "s=V90745TL";
                    enable = true;
                    mode = "1920x1080@60Hz";
                    position = "1440,0";
                    scale = 1.0;
                  }
                  {
                    search = "s=V90745TB";
                    enable = true;
                    mode = "1920x1080@60Hz";
                    position = "3360,0";
                    scale = 1.0;
                  }
                ];
              }
              {
                name = "laptop-only";
                output = [
                  {
                    search = "n=eDP-1";
                    enable = true;
                    mode = "2880x1800@120Hz";
                    position = "0,0";
                    scale = 2.0;
                  }
                ];
              }
            ];
          };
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
        (symlinkJoin {
          name = "element-desktop";
          paths = [ element-desktop ];
          nativeBuildInputs = [ makeWrapper ];
          postBuild = "wrapProgram $out/bin/element-desktop --add-flags --password-store=gnome-libsecret";
        })
        (callPackage ../../pkgs/elegoo-slicer.nix { })
      ];

      extraGroups = [ "dialout" ];

      gewis.enable = true;
    };
  };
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

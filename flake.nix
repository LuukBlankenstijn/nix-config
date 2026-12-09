{
  description = "NixOS config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    ssh-keys = {
      url = "https://github.com/LuukBlankenstijn.keys";
      flake = false;
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprshell = {
      url = "github:H3rmt/hyprshell?ref=hyprshell-release";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim.url = "path:./nvim";

    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi = {
      url = "github:ChauDucToan/pi-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    omp = {
      url = "github:can1357/oh-my-pi/v19.4.4";
    };

    agent-bridge = {
      url = "github:LuukBlankenstijn/agent-bridge/v0.7.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    opencode = {
      url = "github:anomalyco/opencode/v2.2.5";
    };

    claude-desktop = {
      url = "github:tomsch/claude-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    memo = {
      url = "github:LuukBlankenstijn/memo";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      disko,
      home-manager,
      ...
    }@inputs:
    let
      mkHost =
        {
          hostname,
          user ? "luuk",
          system ? "x86_64-linux",
          modules ? [ ./hosts/${hostname}/configuration.nix ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            disko.nixosModules.disko
            inputs.sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            inputs.impermanence.nixosModules.impermanence
            inputs.comin.nixosModules.comin
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
                users.${user} = import ./users/${user}/home.nix;
              };
              cfg.user = user;
              networking.hostName = hostname;
            }
            ./modules
            (_: {
              virtualisation.vmVariant = {
                virtualisation.memorySize = 8192;
                virtualisation.cores = 4;
              };
            })
          ]
          ++ modules;
        };
    in
    {
      lib = { inherit mkHost; };

      nixosConfigurations = {
        zenbook = mkHost { hostname = "zenbook"; };
        thinkpad = mkHost { hostname = "thinkpad"; };
      };
    };
}

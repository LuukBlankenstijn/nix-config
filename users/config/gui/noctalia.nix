{
  osConfig,
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  userCfg = osConfig.cfg.userConfig;
  memo = userCfg.memo.enable;
  memoPlugin = inputs.memo.packages.${pkgs.stdenv.hostPlatform.system}.noctalia-plugin;

  zenTemplate = ./_assets/noctalia-templates/zen-browser;

  pluginDir = ./_assets/noctalia-plugins;

  communityPlugins = pkgs.fetchFromGitHub {
    owner = "noctalia-dev";
    repo = "community-plugins";
    rev = "875b56073155f2c858d394210228cffca855f744";
    hash = "sha256-DVmwaWXecrkwGdfDLpTPko/fnYC/xvYrOz4XRkcFVF4=";
  };

  claudebar = pkgs.callPackage ./_assets/claudebar.nix { };

  noctaliaComma = pkgs.callPackage ./_assets/noctalia-comma {
    nix-index = config.programs.nix-index.package;
  };

  installed = pname: builtins.any (p: (p.pname or p.name or "") == pname) userCfg.extraPackages;

  dockPinned =
    lib.optional userCfg.desktop.terminal.enable "com.mitchellh.ghostty"
    ++ lib.optional userCfg.desktop.browser.enable "zen-beta"
    ++ lib.optional userCfg.desktop.nautilus.enable "org.gnome.Nautilus"
    ++ lib.optional userCfg.desktop.email.enable "thunderbird"
    ++ lib.optional (installed "signal-desktop") "signal"
    ++ lib.optional (installed "slack") "slack"
    ++ lib.optional (installed "discord") "discord"
    ++ lib.optional (installed "spotify") "spotify"
    ++ lib.optional (installed "bitwarden-desktop") "bitwarden";

  lockTextColor = "#F2F3F4BF";
  lockLineHeight = 1.3;

  logicalSize =
    output:
    let
      scale = output.scale or 1.0;
      rotated = builtins.elem (output.transform.rotation or 0) [
        90
        270
      ];
      width = output.mode.width / scale;
      height = output.mode.height / scale;
    in
    if rotated then
      {
        width = height;
        height = width;
      }
    else
      { inherit width height; };

  lockWidget =
    output: size: attrs:
    {
      inherit output;
      placement_width = size.width;
      placement_height = size.height;
      cx = size.width / 2;
    }
    // attrs;

  lockClock =
    {
      output,
      size,
      format,
      fontSize,
      offsetAboveCenter,
    }:
    lockWidget output size {
      type = "clock";
      cy = size.height / 2 - offsetAboveCenter;
      box_width = size.width;
      box_height = fontSize * lockLineHeight;
      settings = {
        inherit format;
        color = lockTextColor;
        background = false;
        center_text = true;
      };
    };

  lockWidgets = lib.concatMapAttrs (
    output: outputCfg:
    let
      size = logicalSize outputCfg;
    in
    {
      "lockscreen-date@${output}" = lockClock {
        inherit output size;
        format = "{:%A, %B %d}";
        fontSize = 22;
        offsetAboveCenter = 300;
      };
      "lockscreen-time@${output}" = lockClock {
        inherit output size;
        format = "{:%-I:%M}";
        fontSize = 95;
        offsetAboveCenter = 200;
      };
      "lockscreen-login-box@${output}" = lockWidget output size {
        type = "login_box";
        cy = size.height - 182;
      };
    }
  ) userCfg.desktop.niri.outputs;

  msg = args: {
    command = [
      (lib.getExe config.programs.noctalia.package)
      "msg"
    ]
    ++ args;
    sessions = [ "niri" ];
  };

  osdBind =
    args:
    msg args
    // {
      whenLocked = true;
      repeat = true;
    };
in
{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;

    settings = {
      shell = {
        font_family = "JetBrainsMono Nerd Font Mono";
        niri_overview_type_to_launch_enabled = true;
      };

      plugins = {
        enabled = [
          "luuk/claudebar"
          "luuk/comma"
          "nightwatch75/todo"
        ]
        ++ lib.optional memo "luuk/memo";
        auto_update = "none";
        source = [
          {
            name = "local";
            kind = "path";
            location = "${pluginDir}";
            enabled = true;
          }
          {
            name = "community";
            kind = "path";
            location = "${communityPlugins}";
            enabled = true;
          }
        ]
        ++ lib.optional memo {
          name = "memo";
          kind = "path";
          location = "${memoPlugin}";
          enabled = true;
        };
      };

      widget.claude_usage.type = "luuk/claudebar:bar";
      widget.todo.type = "nightwatch75/todo:todo";
      widget.memo = lib.mkIf memo { type = "luuk/memo:memo"; };

      bar.main = {
        auto_hide = false;
        reserve_space = true;
        start = [
          "launcher"
          "wallpaper"
          "workspaces"
          "todo"
        ]
        ++ lib.optional memo "memo";
        end = [
          "claude_usage"
          "tray"
          "notifications"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      widget.network.show_label = false;

      dock = {
        enabled = true;
        auto_hide = true;
        reserve_space = false;
        margin_edge = 16;
        pinned = dockPinned;
      };

      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "btop"
            "ghostty"
            "gtk3"
            "gtk4"
          ];

          user.zen_browser_chrome = {
            input_path = "${zenTemplate}/zen-userChrome.css";
            output_path = "${config.xdg.cacheHome}/noctalia/zen-browser/zen-userChrome.css";
            post_hook = "bash ${zenTemplate}/apply.sh";
            hook_async = false;
          };
          user.zen_browser_content = {
            input_path = "${zenTemplate}/zen-userContent.css";
            output_path = "${config.xdg.cacheHome}/noctalia/zen-browser/zen-userContent.css";
            post_hook = "bash ${zenTemplate}/apply.sh";
            hook_async = false;
          };
        };
      };

      wallpaper = {
        enabled = true;
        directory = "${../../../assets/wallpapers}";
        default.path = "${userCfg.desktop.wallpaper}";
      };
      lockscreen.enabled = true;

      lockscreen_widgets = {
        enabled = true;
        widget = lockWidgets;
      };

      calendar = {
        enabled = true;
        refresh_minutes = 15;
        account.google = {
          type = "google";
          name = "Google";
        };
      };
      idle.behavior = {
        lock = {
          enabled = true;
          timeout = 600;
          action = "lock";
        };
        screen-off = {
          enabled = true;
          timeout = 660;
          action = "screen_off";
        };
      };
    };
  };

  programs.niri.settings.spawn-at-startup = [
    { argv = [ (lib.getExe config.programs.noctalia.package) ]; }
  ];

  desktop.binds = {
    launcher =
      msg [
        "panel-toggle"
        "launcher"
      ]
      // {
        key = "Space";
      };
    themeMode = msg [ "theme-mode-toggle" ] // {
      key = "D";
      mods = [
        "mod"
        "shift"
      ];
    };
    controlCenter =
      msg [
        "panel-toggle"
        "control-center"
      ]
      // {
        key = "A";
      };
    shellSettings = msg [ "settings-toggle" ] // {
      key = "Comma";
    };
    windowSwitcher = msg [ "window-switcher" ] // {
      key = "Tab";
      mods = [ "alt" ];
    };
    sessionMenu =
      msg [
        "panel-toggle"
        "session"
      ]
      // {
        key = "X";
      };
    todoPanel =
      msg [
        "panel-toggle"
        "nightwatch75/todo:panel"
      ]
      // {
        key = "T";
        mods = [
          "mod"
          "shift"
        ];
      };
    memoPanel = lib.mkIf memo (
      msg [
        "panel-toggle"
        "luuk/memo:panel"
      ]
      // {
        key = "N";
        mods = [
          "mod"
          "shift"
        ];
      }
    );
    wallpaperPicker =
      msg [
        "panel-toggle"
        "wallpaper"
      ]
      // {
        key = "W";
        mods = [
          "mod"
          "shift"
        ];
      };
    clipboardPanel =
      msg [
        "panel-toggle"
        "clipboard"
      ]
      // {
        key = "V";
        mods = [
          "mod"
          "shift"
        ];
      };
    lockSession =
      msg [
        "session"
        "lock"
      ]
      // {
        key = "Escape";
      };

    volumeUp = osdBind [ "volume-up" ] // {
      key = "XF86AudioRaiseVolume";
      mods = [ ];
    };
    volumeDown = osdBind [ "volume-down" ] // {
      key = "XF86AudioLowerVolume";
      mods = [ ];
    };
    volumeMute = osdBind [ "volume-mute" ] // {
      key = "XF86AudioMute";
      mods = [ ];
    };
    brightnessUp = osdBind [ "brightness-up" ] // {
      key = "XF86MonBrightnessUp";
      mods = [ ];
    };
    brightnessDown = osdBind [ "brightness-down" ] // {
      key = "XF86MonBrightnessDown";
      mods = [ ];
    };
    micMute = {
      key = "XF86AudioMicMute";
      mods = [ ];
      command = [
        "${pkgs.wireplumber}/bin/wpctl"
        "set-mute"
        "@DEFAULT_AUDIO_SOURCE@"
        "toggle"
      ];
      whenLocked = true;
      sessions = [ "niri" ];
    };
  };

  home.activation.resetNoctaliaLockscreenLayout = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    noctaliaSettings="${config.xdg.stateHome}/noctalia/settings.toml"
    if [ -f "$noctaliaSettings" ]; then
      run ${lib.getExe pkgs.yq-go} -i -p toml -o toml 'del(.lockscreen_widgets)' "$noctaliaSettings"
    fi
  '';

  gtk = {
    gtk3.extraCss = ''@import url("noctalia.css");'';
    gtk4.extraCss = ''@import url("noctalia.css");'';
  };

  home.packages = [
    claudebar
    noctaliaComma
  ]
  ++ (with pkgs; [
    matugen
    brightnessctl
    wl-clipboard
  ]);
}

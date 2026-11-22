{
  osConfig,
  lib,
  inputs,
  pkgs,
  config,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  browserCfg = osConfig.cfg.userConfig.desktop.browser;
  addonsPkgs = import inputs.nixpkgs {
    inherit system;
    config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) browserCfg.extensions;
    overlays = [ inputs.firefox-addons.overlays.default ];
  };
  addons = addonsPkgs.firefox-addons;
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  config =
    lib.mkIf (osConfig.cfg.userConfig.desktop.enable && osConfig.cfg.userConfig.desktop.browser.enable)
      (
        lib.mkMerge [
          {
            home.file.".zen".source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/zen";

            programs.zen-browser = {
              enable = true;
              policies = {
                AutofillAddressEnabled = true;
                AutofillCreditCardEnabled = false;
                DisableAppUpdate = true;
                DisableFeedbackCommands = true;
                DisableFirefoxStudies = true;
                DisablePocket = true;
                DisableTelemetry = true;
                DontCheckDefaultBrowser = true;
                NoDefaultBookmarks = true;
                OfferToSaveLogins = false;
                EnableTrackingProtection = {
                  Value = true;
                  Locked = true;
                  Cryptomining = true;
                  Fingerprinting = true;
                };
              };
              profiles.default = {
                containersForce = true;
                containers = browserCfg.containers;
                isDefault = true;
                settings = {
                  "zen.welcome-screen.seen" = true;
                  "zen.theme.hide-unified-extensions-button" = false;
                  "zen.updates.show-update-notification" = false;
                  "browser.tabs.warnOnClose" = false;
                  "browser.translations.automaticallyPopup" = false;
                  "browser.shell.checkDefaultBrowser" = false;
                  "signon.rememberSignons" = false;
                  "devtools.toolbox.host" = "right";
                  "extensions.autoDisableScopes" = 0;
                };
                extensions.packages = map (name: addons.${name}) browserCfg.extensions;
                search = {
                  force = true;
                  default = "ddg";
                };
              };
            };

            desktop.binds.browser = {
              key = "B";
              command = [
                "${inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/zen-beta"
              ];
            };

            desktop.pinnedApps.browser = {
              command = [
                "${inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/zen-beta"
              ];
              appId = "zen-beta";
              workspace = "web";
              columnWidth = 1.0;
            };
          }

          (lib.mkIf osConfig.cfg.userConfig.desktop.hyprland.enable {
            wayland.windowManager.hyprland.settings = {
              browser = {
                _var = "${inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/zen-beta";
              };

              on = [
                {
                  _args = [
                    "hyprland.start"
                    (lib.generators.mkLuaInline ''
                      function()
                        hl.exec_cmd(browser)
                      end
                    '')
                  ];
                }
              ];

              window_rule = [
                {
                  match.class = "zen-beta";
                  workspace = 2;
                }
              ];
            };
          })

          (lib.mkIf (osConfig.cfg.deviceCert.enable && browserCfg.deviceCert.enable) (
            let
              cert = osConfig.cfg.deviceCert;
              profileDir = "${config.programs.zen-browser.profilesPath}/${config.programs.zen-browser.profiles.default.path}";
              importCert = pkgs.writeShellApplication {
                name = "zen-import-device-cert";
                runtimeInputs = [
                  pkgs.nssTools
                  pkgs.openssl
                ];
                text = ''
                  db="sql:${profileDir}"
                  nick="${cert.commonName}"
                  [ -r "${cert.certFile}" ] || exit 0

                  mkdir -p "${profileDir}"
                  [ -e "${profileDir}/cert9.db" ] || certutil -N -d "$db" --empty-password

                  tmp=$(mktemp -d)
                  trap 'rm -rf "$tmp"' EXIT
                  openssl pkcs12 -export -inkey "${cert.keyFile}" -in "${cert.certFile}" \
                    -name "$nick" -passout pass: -out "$tmp/cert.p12"

                  while certutil -L -d "$db" -n "$nick" >/dev/null 2>&1; do
                    certutil -F -d "$db" -n "$nick" -f /dev/null
                  done
                  pk12util -d "$db" -i "$tmp/cert.p12" -W "" -K ""
                '';
              };
            in
            {
              programs.zen-browser.profiles.default.settings."security.default_personal_cert" =
                "Select Automatically";

              systemd.user.services.zen-device-cert = {
                Unit.Description = "Import the device certificate into Zen";
                Service = {
                  Type = "oneshot";
                  ExecStart = lib.getExe importCert;
                };
                Install.WantedBy = [ "default.target" ];
              };

              systemd.user.paths.zen-device-cert = {
                Unit.Description = "Re-import the device certificate into Zen when it is renewed";
                Path.PathChanged = cert.certFile;
                Install.WantedBy = [ "default.target" ];
              };
            }
          ))
        ]
      );
}

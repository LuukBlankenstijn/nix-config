{
  osConfig,
  lib,
  inputs,
  ...
}:
let
  deviceCert = osConfig.cfg.deviceCert;
in
{
  imports = [ inputs.memo.homeManagerModules.default ];

  config = lib.mkIf osConfig.cfg.userConfig.memo.enable {
    assertions = [
      {
        assertion = deviceCert.enable;
        message = "memo authenticates to its registry with the device certificate; enable cfg.deviceCert.";
      }
    ];

    programs.memo = {
      enable = true;
      registry = "https://memo.luukblankenstijn.nl";
      discovery = "https://disco.luukblankenstijn.nl/";
      relay = "relay://st-relay.luukblankenstijn.nl:22067";
      clientCert = {
        inherit (deviceCert) certFile keyFile;
      };
      desktop.enable = osConfig.cfg.userConfig.desktop.enable;
    };
  };
}

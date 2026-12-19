{
  osConfig,
  lib,
  inputs,
  ...
}:
{
  imports = [ inputs.tunnelrs.homeManagerModules.default ];

  config = lib.mkIf osConfig.cfg.userConfig.tunnelrs-ctl.enable {
    programs.tunnelrs-ctl = {
      enable = true;
      server = {
        id = "5387b0ee57707157ac4b3107c339e88659913bc2cb32b90dd6f0a0bf9d764d62";
        relays = [ "https://relay.luukblankenstijn.nl:8443" ];
      };
    };
  };
}

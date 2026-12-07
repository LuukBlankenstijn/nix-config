{
  osConfig,
  lib,
  pkgs,
  ...
}:
lib.mkIf (osConfig.cfg.userConfig.desktop.enable && osConfig.cfg.userConfig.desktop.element.enable) {
  home.packages = [
    (pkgs.symlinkJoin {
      name = "element-desktop";
      paths = [ pkgs.element-desktop ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = "wrapProgram $out/bin/element-desktop --add-flags --password-store=gnome-libsecret";
    })
  ];
}

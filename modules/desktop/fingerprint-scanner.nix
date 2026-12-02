{
  config,
  lib,
  ...
}:
# the fingerprint service and all pam options are automatically enabled by factor if there is a scanner
lib.mkIf config.services.fprintd.enable {
  environment.persistence."/persist" = lib.mkIf config.cfg.impermanence.enable {
    directories = [
      "/var/lib/fprint"
    ];
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{ID_PERSIST}=="0", TAG+="systemd", ENV{SYSTEMD_WANTS}+="fprintd-reattach.service"
  '';

  systemd.services.fprintd-reattach = {
    description = "Restart fprintd after the fingerprint sensor re-enumerates";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.systemd.package}/bin/systemctl try-restart fprintd.service";
    };
  };

  systemd.services.fprintd.serviceConfig.TimeoutStopSec = 5;
}

{ config
, lib
, pkgs
, ...
}: {
  # Boot
  boot.loader.systemd-boot.enable = true;
  #boot.kernelParams = ["quiet"];

  # luks
  boot.plymouth.enable = true;
}

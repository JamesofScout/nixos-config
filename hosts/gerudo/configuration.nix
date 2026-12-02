{ config, pkgs, lib, modulesPath, ... }: {
  imports = [
    "${modulesPath}/nixos-hardware/rasperry-pi/4"
  ];

  nixpkgs.overlays = [
    (self: super: { libcec = super.libcec.override { withLibraspberrypi = true; }; })
  ];

  hardware = {
    rasperry-pi."4".apply-overlays-dtmerge.enable = true;
    deviceTree = {
      enable = true;
      filter = "*rpi-4-*.dtb";
    };
  };
  console.enable = false;
  environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
    libcec
  ];

}

{ config
, pkgs
, lib
, ...
}: {
  options = {
    myprograms.desktop.gnome.enable = lib.mkEnableOption "Enable Gnome";
  };

  config = lib.mkIf config.myprograms.desktop.gnome.enable {
    services = {
      xserver = {
        enable = true;
        desktopManager.gnome.enable = true;
        displayManager.gdm.enable = true;
      };
    };
    hardware.pulseaudio.enable = false;

    environment.gnome.excludePackages = lib.mkIf (config.myprograms.desktop.firefox.enable) (with pkgs; [
      epiphany
    ]);

    environment.systemPackages = with pkgs; [
      gnome-boxes
      gnomeExtensions.gsconnect
      gnomeExtensions.tailscale-qs
      spot
    ];

    home-manager.sharedModules = [
      {
        dconf.settings = {
          # ...
          "org/gnome/shell" = lib.mkDefault {
            favorite-apps = [
              (lib.mkIf config.myprograms.desktop.firefox.enable "firefox-esr.desktop")
              "org.gnome.Nautilus.desktop"
              "code.desktop"
              "org.gnome.Terminal.desktop"
              "org.gnome.Console.desktop"
            ];
            enabled-extensions = [
              "gsconnect@andyholmes.github.io"
              "tailscale-qs@tailscalejoaophi.github.com"
            ];
          };
        };
      }
    ];
  };
}

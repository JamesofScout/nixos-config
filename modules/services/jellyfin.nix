{ lib, config, pkgs, ... }: {
  options.myprograms.services.jellyfin = {
    enable = lib.mkEnableOption ''
      Enable Jellyfin streaming services
    '';
  };


  config = lib.mkIf config.myprograms.services.jellyfin.enable {
    containers.jellyfin = {
      extraFlags = [ "--bind=/dev/dri:/dev/dri" ];
      # Needed for /dev/dri passthrough because for some weird Reasons idmap does not work :(
      privateUsers = lib.mkForce "no";
      allowedDevices = [
        {
          modifier = "rwm";
          node = "/dev/dri/renderD128";
        }
        {
          modifier = "rwm";
          node = "/dev/dri/renderD129";
        }
      ];
    };
    nix-tun.utils.containers.jellyfin = {
      domains.jellyfin = {
        domain = "jellyfin.hatscript.de";
        port = 8096;
      };
      volumes = {
        "/var/cache/jellyfin" = { };
        "/var/lib/jellyfin" = { };
        "/media" = { owner = "jellyfin"; group = "jellyfin"; };
        "/books" = { owner = "jellyfin"; group = "jellyfin"; };
        "/cache" = { owner = "jellyfin"; group = "jellyfin"; };
      };
      config = { ... }: {
        hardware.graphics = {
          enable = true;
          extraPackages = with pkgs; [
            intel-media-driver
            vpl-gpu-rt
          ];
        };

        users.users.jellyfin.extraGroups = [ "video" "render" ];

        environment.systemPackages = [
          pkgs.jellyfin
          pkgs.jellyfin-web
          pkgs.jellyfin-ffmpeg
        ];

        services.jellyfin = {
          enable = true;
          transcoding.enableHardwareEncoding = true;
        };
      };
    };
  };
}

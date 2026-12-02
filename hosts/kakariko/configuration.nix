# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running `nixos-help`).
{ pkgs
, lib
, inputs
, config
, ...
}: {
  imports = [
    ../../fonts.nix
    ../../modules/modules.nix
  ];
  nixpkgs.config.permittedInsecurePackages = [
    "olm-3.2.16"
  ];

  nix-tun.storage.persist = {
    enable = true;
    subvolumes = {
      "home" = {
        bindMountDirectories = true;
        directories = {
          "/home/florian" = {
            owner = "florian";
            group = "florian";
            mode = "0700";
          };
        };
      };
    };
  };
  nix-tun.yubikey-gpg.enable = true;
  myservices = {
    tailscale.enable = true;
  };

  services.easyroam = {
    enable = true;
    pkcsFile = "/home/florian/Nixos.p12";
    wpa-supplicant.enable = true;
    networkmanager.enable = true;
  };

  networking.wireless.userControlled = true;

  qt.enable = true;

  myprograms = {
    desktop.cosmic.enable = true;
    cli.better-tools.enable = true;
    cli.nixvim.enable = true;
  };

  services = {
    printing = {
      enable = true;
      drivers = with pkgs; [
        cups-filters
        cups-browsed
        epson-escpr2
        epson-escpr
      ];
    };
    cloudflare-warp.enable = true;
    fprintd.enable = false;
    pulseaudio.zeroconf.discovery.enable = true;
    pipewire = {
      enable = true;
      audio.enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  services.samba.enable = true;
  services.gvfs.enable = true;

  services.mpd = {
    enable = true;
    startWhenNeeded = true;
  };

  nixpkgs.config.allowUnfree = true;

  hardware.bluetooth.enable = true;
  programs.nano.enable = false;

  # Networking
  networking.firewall.enable = true;
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.
  systemd.network.enable = true;
  services.tailscale.enable = true;
  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    keyMap = "us";
  };

  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;
  virtualisation.docker.enable = true;
  # for a WiFi printer
  virtualisation.libvirtd.enable = true;
  services.avahi.openFirewall = true;

  sops.secrets.florian-pass = {
    format = "yaml";
    sopsFile = ../../secrets/florian.yaml;
    neededForUsers = true;
  };

  programs.wireshark.enable = true;

  # User Account
  users.users.florian = {
    isNormalUser = true;
    hashedPasswordFile = config.sops.secrets.florian-pass.path;
    extraGroups = [ "wheel" "networkmanager" "uinput" "input" "docker" ];
    shell = pkgs.fish;
  };

  users.users.karaoke = {
    isNormalUser = true;
    password = "";
  };

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.florian = import
    ../../home/florian.nix;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    ultrastardx
    sox
    solaar
    keepassxc
    cloudflare-warp
    prismlauncher
    easyroam-connect-desktop
    olm
    dig
  ];

  services.openssh.hostKeys = [
    {
      bits = 4096;
      openSSHFormat = true;
      path = "/persist/ssh-keys/ssh_host_rsa_key";
      rounds = 100;
      type = "rsa";
    }
    {
      comment = "key comment";
      path = "/persist/ssh-keys/ssh_host_ed25519_key";
      rounds = 100;
      type = "ed25519";
    }
  ];

  programs.ssh.extraConfig = ''
    Host *
      ForwardAgent yes
  '';

  programs.java.enable = true;
  programs.java.package = pkgs.jdk21;

  # List services that you want to enable:
  services.udev.packages = [ pkgs.yubikey-personalization ];
  services.udev.extraRules = ''
    KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
  '';

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.10"; # Did you read the comment?

  system.autoUpgrade.enable = true;
  system.autoUpgrade.allowReboot = false;
}

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running `nixos-help`).
{ pkgs
, ...
}: {
  imports = [
    ../../fonts.nix
    ../../modules/modules.nix
  ];

  jamesofscout.yubikey-gpg.enable = true;

  nixpkgs.overlays = [
    (self: super: {
      handbrake = super.handbrake.override {
        libbluray = super.libbluray-full;
      };
      openldap = super.openldap.overrideAttrs {
        doCheck = !super.stdenv.hostPlatform.isi686;
      };
    })
  ];

  myservices = {
    tailscale.enable = true;
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libGL
    ];
  };

  myprograms = {
    development.vm.enable = true;
    desktop.gnome.enable = true;
    desktop.programs.enable = true;
    desktop.sunshine.enable = true;
    cli.better-tools.enable = true;
    cli.nixvim.enable = true;
    stylix.enable = true;
  };

  services.ollama.enable = true;

  services = {
    fprintd.enable = false;
    pipewire.enable = true;
    pipewire.audio.enable = true;
    pipewire.alsa.enable = true;
    pipewire.pulse.enable = true;
  };

  services.mpd = {
    enable = true;
    startWhenNeeded = true;
  };

  nixpkgs.config.allowUnfree = true;

  nix.registry = {
    nixpkgs.to = {
      type = "path";
      path = pkgs.path;
    };
  };

  hardware.bluetooth.enable = true;
  programs.nano.enable = false;

  services.blueman.enable = true;

  # Networking
  networking.firewall.enable = true;
  networking.interfaces.enp34s0.wakeOnLan.enable = true;
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.
  services.tailscale.enable = true;
  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "all" ];
  };
  console = {
    #  font = "Lat2-Terminus16";
    keyMap = "us";
    # useXkbConfig = true; # use xkbOptions in tty.
  };

  # Enable CUPS to print documents.
  virtualisation.docker.enable = true;
  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;
  # for a WiFi printer
  virtualisation.libvirtd.enable = true;
  services.avahi.openFirewall = true;

  # User Account
  users.users.florian = {
    isNormalUser = true;
    uid = 1000;
    initialPassword = "";
    extraGroups = [ "wheel" "networkmanager" "uinput" "input" "docker" ];
    shell = pkgs.fish;
  };
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.florian = import ../../home/florian.nix;
  home-manager.backupCommand = "rm";
  nix.settings.trusted-users = [
    "root"
    "@wheel"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    wget
    makemkv
    vlc
    handbrake
    keepassxc
    sox
    docker-compose
    solaar
    prismlauncher
    lutris
    rpi-imager
    dolphin-emu
  ];

  services.printing.drivers = with pkgs; [
    gutenprint
    epsonscan2
    epson-escpr2
    epson-escpr
  ];


  programs.java.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;

  # List services that you want to enable:
  services.udev.packages = [ pkgs.yubikey-personalization ];
  services.udev.extraRules = ''
    KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
    KERNEL=="uhid", GROUP="udev", MODE="0660"

    # Disable DS4 touchpad acting as mouse
    # USB
    ATTRS{name}=="Sony Interactive Entertainment DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    # Bluetooth
    ATTRS{name}=="DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;


  services.printing.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = true;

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

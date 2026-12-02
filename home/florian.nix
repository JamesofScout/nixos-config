{ config
, pkgs
, services
, stylix
, ...
}: {
  imports = [
    ./editor/intelij.nix
    ./editor/codium.nix
    ./theme.nix
    ./languages/rust.nix
  ];

  home.stateVersion = "23.11";
  home.username = "florian";
  home.homeDirectory = "/home/florian";

  home.packages = with pkgs; [
    texliveFull
    python3
    dunst
    yubioath-flutter
    kitty
  ];

  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "fenv";
        src = pkgs.fishPlugins.foreign-env;
      }
    ];
    shellInit = "
      set -p fish_function_path ${pkgs.fishPlugins.foreign-env}/share/fish/vendor_functions.d\n
      fenv source ${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh > /dev/null
      ";
  };

  programs.diff-so-fancy.enableGitIntegration = true;

  programs.git = {
    enable = true;
    settings = {
      alias = {
        lg = "log --color --graph --date=format:'%Y-%m-%d %H:%M:%S' --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset'";
      };
      user = {
        name = "florian";
        email = "florian.schubert.sg@gmail.com";
      };
      pull.rebase = true;
    };
  };
}

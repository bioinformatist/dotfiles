{ pkgs, ... }:

{
  home = {
    username = "ysun";
    homeDirectory = "/Users/ysun";
    stateVersion = "26.05";
    packages = with pkgs; [
      curl
      jq
      ripgrep
      fd
      less
    ];
  };

  programs = {
    nushell.enable = true;
    zsh.enable = true;
    git.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };

}

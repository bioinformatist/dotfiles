{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./workstation-common.nix
    ../../home/programs/gaming.nix
  ];

  home.packages = [ (import inputs.nur { inherit pkgs; nurpkgs = pkgs; }).repos.so1ve.sunloginclient ];

  dotfiles.hyprland.noHardwareCursors = false;
}

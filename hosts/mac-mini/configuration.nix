{ inputs, ... }:

{
  nixpkgs.hostPlatform = "aarch64-darwin";

  imports = [ ./llm.nix ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.primaryUser = "ysun";
  system.stateVersion = 6;
  system.configurationRevision = inputs.self.rev or null;

  users.users.ysun.home = "/Users/ysun";
  users.users.ysun.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPRzq7CIHxYsrrUIW5TFFdea1MbYfkWZx6fQQM6ZBiAd ysun@116-github"
  ];
  programs.zsh.enable = true;

  power.sleep = {
    computer = "never";
    display = 10;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.ysun = import ../../users/ysun/mac-mini-home.nix;
  };
}

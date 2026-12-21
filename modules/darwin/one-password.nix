{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.dotfiles.onePassword;
in {
  options.dotfiles.onePassword = {
    cli.enable = lib.mkEnableOption "the 1Password command-line interface";
    gui.enable = lib.mkEnableOption "the 1Password desktop application";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.cli.enable {
      # The CLI is distributed as a signed macOS cask rather than a native
      # Nixpkgs package on Darwin.
      homebrew.casks = ["1password-cli"];
    })

    (lib.mkIf cfg.gui.enable {
      # Keep the GUI in the Nix-managed application set. This is also the
      # corporate-approved source used by work Macs during their migration.
      environment.systemPackages = [pkgs._1password-gui];
    })
  ];
}

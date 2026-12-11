{
  config,
  pkgs,
  ...
}: let
  sshAgentStatus = pkgs.writeShellApplication {
    name = "ssh-agent-status";
    runtimeInputs = [pkgs.openssh];
    text = builtins.readFile ../../files/scripts/ssh-agent-status;
  };
in {
  home.packages = [sshAgentStatus];

  # Starship prompt configuration
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    configPath = "${config.xdg.configHome}/starship/starship.toml";
    settings = builtins.fromTOML (builtins.readFile ../../files/configs/starship/starship.toml);
  };

  # Keep the alternate prompt alongside the primary, generated configuration.
  xdg.configFile."starship/starship-compact.toml".source =
    ../../files/configs/starship/starship-compact.toml;
}

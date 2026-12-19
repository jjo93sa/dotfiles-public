{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.dotfiles.cliamp;
  secretspecFile = "${config.xdg.configHome}/cliamp/secrets/secretspec.toml";
in {
  options.dotfiles.cliamp = {
    enable = lib.mkEnableOption "Plex-backed cliamp configuration";

    plexUrl = lib.mkOption {
      type = lib.types.str;
      description = "URL of the Plex server, including its port.";
    };

    secrets = {
      source = lib.mkOption {
        type = lib.types.path;
        description = ''
          SecretSpec project directory containing secretspec.toml and any
          provider-owned, non-plaintext companion files.
        '';
      };

      profile = lib.mkOption {
        type = lib.types.str;
        default = "default";
        description = "SecretSpec profile supplying PLEX_TOKEN.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # The wrapper intentionally has the same name as Homebrew's executable.
    # Put the user-owned wrapper first so an ordinary `cliamp` invocation
    # cannot bypass SecretSpec and launch /opt/homebrew/bin/cliamp directly.
    home.sessionPath = lib.mkBefore ["$HOME/.local/bin"];

    # nix-darwin runs `brew shellenv` from /etc/zshrc after Home Manager has
    # loaded home.sessionPath, which otherwise moves Homebrew's cliamp back in
    # front of the wrapper. Reorder Zsh's tied path/PATH array after that
    # system hook; the unique attribute removes the existing duplicate.
    programs.zsh.initContent = lib.mkAfter ''
      typeset -U path PATH
      path=("$HOME/.local/bin" $path)
    '';

    xdg.configFile."cliamp/config.toml" = {
      # cliamp may replace its config when preferences change. Reclaim the
      # path on every activation so Nix remains the sole source of truth.
      force = true;
      text = ''
        provider = "plex"
        visualizer = "ClassicPeak"

        [plex]
        url = "${cfg.plexUrl}"
        token = "$PLEX_TOKEN"
        libraries = ["Music"]
      '';
    };

    # The private configuration chooses the SecretSpec provider. This public
    # wrapper only requires the provider to expose PLEX_TOKEN through the
    # cliamp scope, preserving the ordinary cliamp command and terminal streams.
    xdg.configFile."cliamp/secrets" = {
      source = cfg.secrets.source;
      recursive = true;
    };

    home.file.".local/bin/cliamp" = {
      executable = true;
      text = ''
        #!/bin/sh
        exec ${lib.getExe pkgs.secretspec} run \
          --file ${lib.escapeShellArg secretspecFile} \
          --profile ${lib.escapeShellArg cfg.secrets.profile} \
          --scope cliamp \
          --reason "Run cliamp with its Plex token" \
          --caller cliamp \
          -- /opt/homebrew/bin/cliamp "$@"
      '';
    };
  };
}

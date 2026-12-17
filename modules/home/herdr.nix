{
  config,
  inputs,
  lib,
  ...
}: {
  xdg.configFile = {
    "herdr/config.toml".source = ../../files/configs/herdr/config.toml;

    # The cliamp plugin runs its player in a separate persistent Herdr session.
    # Its session config replaces, rather than extends, the main config, so
    # suppress onboarding there while retaining the plugin's compact UI and
    # permission to attach a nested Herdr client.
    "herdr/plugins/config/herdr-cliamp/session.toml".text = ''
      onboarding = false

      [ui]
      sidebar_start_collapsed = true
      sidebar_collapsed_mode = "hidden"
      hide_tab_bar_when_single_tab = true

      [experimental]
      allow_nested = true
    '';
  };

  # Herdr bundles the version-matched Codex hook and installs it idempotently.
  # Running its installer during activation keeps the hook, hooks.json, and
  # Codex feature flag synchronized when either application changes format.
  home.activation.installHerdrCodexIntegration = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [[ -x /opt/homebrew/bin/herdr && -d ${lib.escapeShellArg "${config.home.homeDirectory}/.codex"} ]]; then
      $DRY_RUN_CMD /opt/homebrew/bin/herdr integration install codex
    fi
  '';

  # Link the pinned plugin source rather than downloading an unpinned copy at
  # activation time. Re-linking is idempotent and follows flake.lock updates.
  home.activation.linkHerdrCliampPlugin = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [[ -x /opt/homebrew/bin/herdr ]]; then
      $DRY_RUN_CMD /opt/homebrew/bin/herdr plugin link \
        ${lib.escapeShellArg "${inputs.herdr-cliamp}"} --enabled
    fi
  '';

  home.activation.linkHerdrLayoutPlugin = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [[ -x /opt/homebrew/bin/herdr ]]; then
      $DRY_RUN_CMD /opt/homebrew/bin/herdr plugin link \
        ${lib.escapeShellArg "${inputs.herdr-layout}"} --enabled
    fi
  '';
}

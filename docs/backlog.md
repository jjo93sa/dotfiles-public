# Backlog

This file tracks outstanding work owned by the public flake. Host-specific
tasks belong in the corresponding private repository.

## CI/CD and repository tooling

- Run formatting checks and `nix flake check --all-systems` for commits and
  pull requests.
- Add synthetic Darwin and Home Manager configurations to `checks` so exported
  modules are evaluated without publishing private host data.
- Add checking recipes to `examples/private-overlay`, keeping their names and
  behaviour consistent with the private repositories where practical.
- Add a scheduled or manually dispatched workflow that updates flake inputs on
  a branch and subjects the lock-file change to the same checks.

## Shared configuration

- Continue separating portable configuration from platform-specific
  integration now that `nixosModules.baseline` and `nixosModules.development`
  are exported, the latter is verified in work-private `microvm-dev`, and the
  baseline is consumed by Gibson and image-build:
  - Inventory the relocated `modules/home/development.nix` and classify each
    package as cross-platform, interactive-user configuration, Darwin-only,
    or Linux/NixOS-only. Do not silently remove packages from existing Macs
    while moving ownership.
  - Extract shared package lists or narrowly focused modules instead of making
    a single module work by accumulating platform conditionals. Keep system
    services, fonts, Homebrew, macOS defaults, and other Darwin integration in
    `darwinModules`; keep per-user dotfiles and shell configuration in
    `homeModules`; keep Linux system policy in `nixosModules`.
  - Decide whether longer-lived Linux hosts and VMs should consume the shared
    user environment through Home Manager. If so, add it separately from the
    minimal NixOS module so disposable guests are not forced to adopt it.
  - Extend the initial Linux evaluation checks as shared NixOS capabilities
    grow; keep both `aarch64-linux` and `x86_64-linux` covered where the package
    set permits.
  - After consumers have migrated, remove duplicated package declarations and
    verify the Darwin hosts, existing Linux hosts, and MicroVM independently.
- Investigate replacing the Homebrew `1password-cli` package with nixpkgs and
  whether the macOS 1Password GUI from nixpkgs preserves the required browser,
  SSH-agent, biometric, update, and code-signing behaviour. Make this usable by
  private overlays without forcing the same choice on every host.
- Replace the pinned, lightly maintained `softmoth/zsh-vim-mode` plugin with
  `jeffreytse/zsh-vi-mode`. The shared Zsh configuration already uses the
  latter plugin's `ZVM_*` variables, lifecycle hooks and `zvm_bindkey` helper,
  but those settings are inert with the current plugin. After switching, test
  the `jk` insert-mode escape, `vv` external-editor command, FZF Git bindings
  in insert/normal/visual modes, history navigation, autosuggestions and
  syntax highlighting.
- Complete: Just's packaged dynamic Zsh completion works after activation. The
  package already supplies `_just`; the missing integration was the
  nix-darwin Home Manager profile's
  `/etc/profiles/per-user/<user>/share/zsh/site-functions` directory not being
  present in `fpath`. The shared Zsh module now adds it before `compinit`.
  Testing on `GBBRS-0264` confirmed recipe completion through both `just` and
  the `jg` global-Justfile alias without generating a duplicate completion
  file.

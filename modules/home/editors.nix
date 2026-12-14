# modules/home/editors.nix
# Editor config — Neovim (Nix-pinned binary) + Zed (settings.json generated).
# LazyVim manages Neovim plugins via lazy.nvim — not changed by Nix.
#
# Zed settings are a mergeable option (`dotfiles.zed.settings`): shared defaults
# live here, hosts/other repos add keys (e.g. dotfiles-private sets
# `agent_servers` for the work Mac). Rendered to ~/.config/zed/settings.json.
#
# Neovim intentionally does NOT use this pattern: LazyVim writes lazy-lock.json
# into ~/.config/nvim/, which must be writable. Instead ~/.config/nvim is an
# out-of-store symlink to the live checkout ~/dotfiles/config/nvim (writable, and
# lazy-lock.json changes show up in git). Requires the repo at ~/dotfiles on every host.
# One-time migration: an existing real ~/.config/nvim directory blocks the link —
# HM moves it aside via backupFileExtension (NixOS: .hm-backup, darwin: .before-hm);
# if that backup already exists, remove/rename ~/.config/nvim manually first.
_:

{
  flake.modules.homeManager.editors =
    {
      lib,
      pkgs,
      config,
      homeDirectory,
      ...
    }:
    let
      jsonFormat = pkgs.formats.json { };
    in
    {
      options.dotfiles.zed.settings = lib.mkOption {
        inherit (jsonFormat) type;
        default = { };
        description = "Zed settings.json contents; merged across modules.";
      };

      config = {
        # Pin Neovim version via Nix. LazyVim manages plugins independently.
        home.packages = [ pkgs.neovim ];

        # System default is nano (NixOS/nix-darwin), which isn't installed — sops, git etc. use $EDITOR.
        home.sessionVariables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
        };

        xdg.configFile."nvim".source =
          config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/config/nvim";

        # Zed: manage only settings.json — not the whole dir.
        # ~/.config/zed/ contains runtime files (conversations/, prompts-library-db) that must
        # remain writable. Managing the file individually keeps those writable alongside it.
        dotfiles.zed.settings = {
          agent.default_model = {
            provider = "copilot_chat";
            model = "claude-sonnet-4-5";
          };
          ui_font_size = 16;
          buffer_font_size = 15;
          theme = {
            mode = "system";
            light = "One Light";
            dark = "One Dark";
          };
        };
        xdg.configFile."zed/settings.json".source =
          jsonFormat.generate "zed-settings.json" config.dotfiles.zed.settings;
      };
    };
}

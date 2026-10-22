# Repo location: toshy/nix/hm-module.nix
#
# EXPERIMENTAL. Places the Toshy externally-managed-runtime link at:
#     ~/.local/state/toshy/runtime
# pointing at the wrapped Python environment package. Toshy's launcher
# scripts resolve the runtime through this link (via toshy-runtime-env.sh),
# and "setup_toshy.py install-user-files" refuses to run without it.
#
# The link is part of the home-manager generation, which also protects the
# runtime package from Nix garbage collection, and updates the link target
# on every generation switch (including rollbacks).
#
# NOTE: The launcher scripts honor XDG_STATE_HOME when resolving this link,
# but this module currently places it at the default location. If you set a
# non-default XDG_STATE_HOME, adjust accordingly (and report the use case).

{ config, lib, ... }:

let
  cfg = config.services.toshy;
in
{
  options.services.toshy = {
    enable = lib.mkEnableOption
      "the Toshy externally managed Python runtime link";

    runtimePackage = lib.mkOption {
      type = lib.types.package;
      description = ''
        The Toshy runtime environment package (a wrapped Python environment
        containing the xwaykeyz keymapper and all Toshy dependencies). When
        this module is used through the Toshy flake's homeManagerModules
        output, this defaults to the flake's toshy-runtime package (vendored
        keymapper "main" variant). Set it to the toshy-runtime-dev-beta
        package to use the "dev_beta" vendored keymapper instead, or
        toshy-runtime-headless for one without the tray/preferences app
        dependencies (pair it with guiApps = false).
      '';
    };

    guiApps = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether "install-user-files" (and "toshy-reinstall") set up the tray
        icon autostart and the tray/Preferences app launchers. The keymapper
        and its services do not need them. When false, this sets
        TOSHY_NO_GUI_APPS=1 in the session, which makes the installer skip
        them and remove any already installed (same as "--no-gui-apps").
        Takes effect in shells started after the next login.
      '';
    };

    userOverrides = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = lib.literalExpression "./toshy";
      description = ''
        A folder of Toshy user override files (e.g. "kbtype_override.py",
        "user_apps.py"), linked to ~/.config/toshy-user. The Toshy config
        runs each one right after the editable slice it's named after (see
        "Keeping customizations in separate files" in the Toshy README), so
        customizations live in your configuration instead of being edited
        into the generated toshy_config.py. Restart the keymapper
        ("toshy-config-restart") after a switch that changes them.
      '';
    };

    desktopTweaks = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether "install-user-files" (and "toshy-reinstall") apply Toshy's
        desktop tweaks (e.g. on KDE: Meta alone no longer opens the launcher,
        optional task-switcher changes; on GNOME: overlay key, overview
        shortcut). Set to false when the desktop's settings are managed
        declaratively (plasma-manager, home-manager dconf), and declare the
        ones you want there. This sets TOSHY_SKIP_DESKTOP_TWEAKS=1 in the
        session (same as "--skip-desktop-tweaks"). Takes effect in shells
        started after the next login.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.file.".local/state/toshy/runtime".source = cfg.runtimePackage;

    # The Toshy terminal commands are installed into ~/.local/bin. Putting it
    # in PATH declaratively means "install-user-files" finds it already there
    # and never appends PATH lines to shell startup files (which, when those
    # files are managed by home-manager, are read-only links into the store).
    home.sessionPath = [ "$HOME/.local/bin" ];

    xdg.configFile."toshy-user" = lib.mkIf (cfg.userOverrides != null) {
      source = cfg.userOverrides;
    };

    home.sessionVariables = lib.mkMerge [
      (lib.mkIf (!cfg.guiApps) { TOSHY_NO_GUI_APPS = "1"; })
      (lib.mkIf (!cfg.desktopTweaks) { TOSHY_SKIP_DESKTOP_TWEAKS = "1"; })
    ];
  };
}

# End of file #

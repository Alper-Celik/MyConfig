{
  inputs,
  pkgs,
  config,
  my-lib,
  specialArgs,
  system,
  lib,
  ...
}:
let
  current-dir = "Configs/DMS";
  outOfStrore =
    x: config.lib.file.mkOutOfStoreSymlink (my-lib.maybeOutOfStore specialArgs current-dir x);
in
{
  # dms-shell 2.0 reads ~/.config/dms; linking there directly keeps the repo live and
  # avoids the shell's own legacy-DankMaterialShell migration creating a second symlink.
  xdg.configFile.dms.source = outOfStrore ".";
  # DMS treats a gtk.css carrying this import as opted in to its matugen
  # theming: it regenerates dank-colors.css on every theme switch, keeps
  # adw-gtk3 / the GNOME accent color in sync and never rewrites the symlink.
  xdg.configFile."gtk-3.0/gtk.css".text = ''
    @import url("dank-colors.css");
  '';
  xdg.configFile."gtk-4.0/gtk.css".text = ''
    @import url("dank-colors.css");
  '';
  # Third-party plugins are NOT vendored in git: plugins.lock.json pins repo+commit
  # and DMS's `plugins restore` re-clones them. Keep the working tree in sync on
  # every activation, but only when a locked plugin is missing so steady-state
  # rebuilds stay offline and fast. Failures warn instead of aborting activation.
  home.activation.dmsPluginRestore =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      _dmsMissingPlugins() {
        local lock="$HOME/.config/dms/plugins.lock.json" p
        for p in $(${pkgs.jq}/bin/jq -r '.plugins | keys[]' "$lock"); do
          if [ ! -e "$HOME/.config/dms/plugins/$p" ]; then
            printf '%s ' "$p"
          fi
        done
      }
      _dms_missing_plugins=$(_dmsMissingPlugins)
      if [ -n "$_dms_missing_plugins" ]; then
        if [ -n "''${DRY_RUN:-}" ]; then
          echo "would restore DMS plugins:$_dms_missing_plugins" >&2
        else
          echo "restoring DMS plugins from lockfile:$_dms_missing_plugins" >&2
          ${inputs.dms.packages.${system}.default}/bin/dms plugins restore \
            || echo "warning: dms plugins restore failed, continuing" >&2
        fi
      fi
    '';
}

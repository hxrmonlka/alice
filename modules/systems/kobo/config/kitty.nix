{inputs, ...}: {
  flake.custom.kobo.kitty = {
    config,
    lib,
    ...
  }: {
    programs.kitty.enable = true;

    programs.yami = {
      kitty = false;
      settings.themeApps = ["kitty"];
    };

    xdg.configFile."kitty/kitty.conf".enable = lib.mkForce false;

    home.activation.kittyYami = lib.hm.dag.entryAfter ["yami"] ''
      if [[ ! -v DRY_RUN ]]; then
        ${config.programs.yami.package}/bin/yami-shell recolor --kitty || true
      fi
    '';
  };
}

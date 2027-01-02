{
  self,
  inputs,
  ...
}: {
  flake.custom.ekpyrosis.gamingOverride = {
    pkgs,
    lib,
    ...
  }: {
    imports = [self.nixosModules.gamingSettings];

    programs.steam = {
      package = lib.mkForce pkgs.steamWithMillennium;
      # 1.15.1 crashes on Steam appinfo V42 entries with variable-length fields.
      protontricks.package = pkgs.protontricks.overrideAttrs (finalAttrs: _: {
        version = "1.15.2";
        src = pkgs.fetchFromGitHub {
          owner = "Matoking";
          repo = "protontricks";
          tag = finalAttrs.version;
          hash = "sha256-2QGNnKXQtcbW1/WBrfdHBGn8+mjNUem9EePzNo29MMo=";
        };
      });
    };
  };
}

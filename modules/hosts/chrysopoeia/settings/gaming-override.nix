{
  self,
  inputs,
  ...
}: {
  flake.custom.chrysopoeia.gamingOverride = {
    pkgs,
    lib,
    ...
  }: {
    imports = [self.nixosModules.gamingSettings];

    programs.steam = {
      package = lib.mkForce pkgs.steamWithMillennium;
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

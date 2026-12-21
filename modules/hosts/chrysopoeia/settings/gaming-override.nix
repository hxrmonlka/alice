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

    programs.steam.package = lib.mkForce pkgs.steamWithMillennium;
  };
}

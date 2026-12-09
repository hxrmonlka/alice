{
  self,
  inputs,
  ...
}: {
  flake.custom.chrysopoeia.environment = {
    pkgs,
    lib,
    ...
  }: {
    environment = {
      pathsToLink = [
        "share/thumbnailers"
      ];
      shellAliases = {
        at-world = "nh os boot --update";
        nbuild = "nh os switch";
      };
      shells = [
        pkgs.nushell
      ];
    };
  };
}

{
  self,
  inputs,
  ...
}: {
  flake.custom.chrysopoeia.hostConfig = {...}: {
    imports = [
      # Inputs section
      inputs.home-manager.nixosModules.home-manager
      (inputs.lumina.lib.signatures.mkHostSignature "chrysopoeia")

      # Self section
    ];
    system.stateVersion = "26.11";
  };
}

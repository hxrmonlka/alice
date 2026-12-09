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
      self.custom.chrysopoeia.packages
      self.custom.chrysopoeia.fonts
      self.custom.chrysopoeia.userSystemConfig
      self.custom.chrysopoeia.programs
      self.custom.chrysopoeia.networking
      self.custom.chrysopoeia.flatpaks
      self.custom.chrysopoeia.inputMethod
      self.custom.chrysopoeia.gamingOverride
      self.custom.chrysopoeia.locales
      self.custom.chrysopoeia.servicesOverride
      self.custom.chrysopoeia.environment
      self.custom.chrysopoeia.bootOverride
    ];
    system.stateVersion = "26.11";
  };
}

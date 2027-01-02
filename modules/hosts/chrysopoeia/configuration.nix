{
  self,
  inputs,
  ...
}: {
  flake.custom.chrysopoeia.hostConfig = {...}: {
    imports = [
      # Inputs section
      inputs.home-manager.nixosModules.home-manager
      inputs.shoji.nixosModules.default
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

      # Subsection: Gaming modules (under ./modules/gaming)
      self.nixosModules.games

      # Subsection: Common (under ./modules/common)
      self.custom.commonModules.fonts
      self.custom.commonModules.inputRemapperPolkit
      self.custom.commonModules.virtualisation

      # Subsection: Hardware Settings (under ./modules/hardware)
      self.custom.hardwareModules.intelSettings
      self.custom.hardwareModules.noctHardware
      self.custom.hardwareModules.otdSettings

      # Misc
      self.nixosModules.mangoWC
      self.nixosModules.lumina-browser-settings
      self.nixosModules.helium-theme
      self.nixosModules.zsh-sys-level
    ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs self;};
      users.alice.imports = [
        # Inputs section
        (inputs.lumina.lib.signatures.mkUserSignature "chrysopoeia" "alice")
        inputs.nvimdots.homeManagerModules.default
        inputs.spicetify-nix.homeManagerModules.default
        inputs.mangowc.hmModules.mango
        inputs.nixcord.homeModules.nixcord
        inputs.dms.homeModules.dank-material-shell

        # Self section
        self.custom.alice.core
        self.custom.alice.xsettingsd
        self.custom.alice.cursorSettings
        self.custom.alice.cursorThemes
        self.custom.alice.packages
        self.custom.alice.neovim
        self.custom.alice.niri
        self.custom.alice.gitTools
        self.custom.alice.terminals
        self.custom.alice.starship
        self.custom.alice.matugen
        self.custom.alice.browser
        self.custom.alice.spotify
        self.custom.alice.btop
        self.custom.alice.shells
        self.custom.alice.nixcord
        self.custom.alice.zed
        self.custom.alice.yazi
        self.custom.alice.zathura
        self.custom.alice.dms
        self.custom.alice.gtk
        self.custom.alice.mangoConfig
        self.custom.alice.rust
        self.custom.alice.luminaCli
        self.custom.alice.shoji
      ];
    };
    system.stateVersion = "26.11";
  };
}

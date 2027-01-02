{
  self,
  inputs,
  ...
}: {
  flake.homeModules.aria = self.custom.aria.home;

  flake.homeConfigurations."ubuntu@sandbox" =
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        localSystem.system = "aarch64-linux";
      };
      extraSpecialArgs = {
        inherit inputs self;
        hostName = "sandbox";
      };
      modules = [
        self.custom.aria.home
        {
          home = {
            username = "ubuntu";
            homeDirectory = "/home/ubuntu";
            stateVersion = "26.05";
            sessionPath = ["/home/ubuntu/.local/bin"];
          };
        }
      ];
    };
}

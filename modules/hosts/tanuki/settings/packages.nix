{
  self,
  inputs,
  ...
}: {
  flake.custom.tanuki.packages = {
    pkgs,
    lib,
    ...
  }: {
    environment.systemPackages = with pkgs; [
      git
      neovim
      protonup-qt
      lutris
      alejandra
      nixfmt
      self.packages.${pkgs.stdenv.hostPlatform.system}.konoeNoctalia
      inputs.lumina.packages.${pkgs.stdenv.hostPlatform.system}.sklauncher
      pciutils
      quickshell
      zenity
      discord
      proton-vpn
    ];
    nixpkgs.config.allowUnfree = lib.mkForce true;
  };
}

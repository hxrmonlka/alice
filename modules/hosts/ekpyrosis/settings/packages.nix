{
  self,
  inputs,
  ...
}: {
  flake.custom.ekpyrosis.packages = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      self.custom.commonModules.nixSettings
    ];
    environment.systemPackages = with pkgs; [
      opencode-desktop
      wget
      nix-output-monitor
      nix-eval-jobs
      nix-fast-build
      xwayland-satellite
      inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
      self.packages.${pkgs.stdenv.hostPlatform.system}.aliceNiriPkg
      qt5.qtsvg
      qt5.qtimageformats
      qt5.qtmultimedia
      kdePackages.qt5compat
      gcc
      gnumake
      cmake
      pkg-config
      unzip
      lua-language-server
      stylua
      nil
      prettier
      go
      python3
      (rust-bin.stable.latest.default.override {
        extensions = ["rust-src"];
      })
      rust-analyzer
      clippy
      rustPlatform.rustLibSrc
      deadnix
      statix
      nixpkgs-fmt
      wireplumber
      alejandra
      asciinema
      devin-cli
      nodejs_22
      clang-tools
      dux-gop
      ardour
      qbittorrent
      usbutils
      ani-cli
      proton-vpn
      hicolor-icon-theme
      gdk-pixbuf
      ffmpeg-headless
      ffmpegthumbnailer
      librsvg
      webp-pixbuf-loader
      libheif.bin
      libheif.out
      libavif
      libjxl
      loupe
      showtime
      glibc
      sourcekit-lsp
      openssl
      kdePackages.ark
      mpv
      nitch
      kdePackages.qtdeclarative
      brightnessctl
      zenity
      jq
      gammastep
      greetd
      inputs.lumina.packages.${pkgs.stdenv.hostPlatform.system}.coderabbit-cli
      nautilus
      inputs.lumina.packages.${pkgs.stdenv.hostPlatform.system}.darling
      inputs.lumina.packages.${pkgs.stdenv.hostPlatform.system}.sunbird-with-phoenix
      inputs.lumina.packages.${pkgs.stdenv.hostPlatform.system}.discord-phoenix
      file
      sd
      fd
    ];
    nixpkgs = {
      config = {
        allowUnfree = lib.mkForce true;
      };
    };
  };
}

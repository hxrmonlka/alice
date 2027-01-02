{...}: {
  flake.custom.aria.home = {pkgs, ...}: let
    mavenJdk25 = pkgs.maven.override {
      jdk_headless = pkgs.jdk25_headless;
    };

    gradle8 = pkgs.writeShellScriptBin "gradle8" ''
      exec ${pkgs.gradle_8}/bin/gradle "$@"
    '';
  in {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.system == "aarch64-linux";
        message = "Aria requires an aarch64-linux package set.";
      }
    ];

    targets.genericLinux.enable = true;

    home = {
      packages = [
        pkgs.jdk25
        mavenJdk25
        pkgs.gradle_9
        gradle8
        pkgs.clang
        pkgs.llvm
        pkgs.lld
        pkgs.lldb
        pkgs.gdb
        pkgs.ninja
        pkgs.meson
        pkgs.podman
        pkgs.bubblewrap
        pkgs.dpkg
        pkgs.fakeroot
        pkgs.p7zip
        pkgs.ltrace
        pkgs.binutils
        pkgs.nixd
      ];

      sessionVariables = {
        JDK21_HOME = pkgs.jdk21.home;
        JDK25_HOME = pkgs.jdk25.home;
      };
    };
  };
}

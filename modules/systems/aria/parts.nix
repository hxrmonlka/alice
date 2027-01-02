{lib, ...}: {
  options.flake.custom.aria = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.unspecified;
    default = {};
    description = "Aria workstation modules for Ubuntu on aarch64-linux.";
  };
}

{
  self,
  inputs,
  ...
}: {
  flake.custom.ekpyrosis.environment = {
    pkgs,
    lib,
    ...
  }: {
    environment = {
      sessionVariables.GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPath "lib/gstreamer-1.0" (
        with pkgs.gst_all_1; [
          gstreamer
          gst-plugins-base
          gst-plugins-good
          gst-plugins-bad
          gst-plugins-ugly
          gst-libav
        ]
      );
      pathsToLink = [
        "share/thumbnailers"
      ];
      shellAliases = {
        at-world = "nix flake update && nh os boot";
        nbuild = "nh os switch";
      };
      shells = [
        pkgs.nushell
      ];
    };
  };
}

{
  self,
  inputs,
  ...
}: {
  flake.custom.chrysopoeia.networking = _: {
    networking = {
      firewall.trustedInterfaces = ["virbr0"];
      hostName = "chrysopoeia";
      networkmanager = {
        enable = true;
        wifi.macAddress = "random";
      };
    };
  };
}

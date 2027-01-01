{
  self,
  inputs,
  ...
}: {
  flake.custom.commonModules.virtualisation = {pkgs, ...}: {
    imports = [inputs.lumina.nixosModules.waydroid];

    environment.systemPackages = with pkgs; [
      lazydocker
      qemu_kvm
      androidenv.androidPkgs.platform-tools
      scrcpy
      OVMFFull
    ];

    programs.virt-manager.enable = true;

    virtualisation = {
      libvirtd = {
        enable = true;
      };

      spiceUSBRedirection.enable = true;
      docker.enable = true;
    };

    lumina.waydroid = {
      enable = true;
      houdini.enable = true;
    };

    systemd.paths.waydroid-houdini-resync = {
      description = "Watch for Waydroid initialization to schedule a Houdini sync";
      wantedBy = ["multi-user.target"];
      pathConfig = {
        PathExists = "/var/lib/waydroid/waydroid.cfg";
        Unit = "waydroid-houdini-resync.service";
      };
    };

    systemd.services.waydroid-houdini-resync = {
      description = "Restart the Waydroid container so Lumina's Houdini sync runs after initialization";
      serviceConfig.Type = "oneshot";
      serviceConfig.RemainAfterExit = true;
      script = ''
        if ! grep -q 'ro.dalvik.vm.native.bridge' /var/lib/waydroid/waydroid.cfg; then
          if systemctl is-active --quiet waydroid-container.service; then
            echo "waydroid.cfg exists without Houdini properties; restarting waydroid-container to run its sync"
            systemctl restart waydroid-container.service
          else
            echo "waydroid-container is not active; its sync will run when it starts"
          fi
        else
          echo "waydroid.cfg already carries the Houdini properties; nothing to do"
        fi
      '';
    };
  };
}

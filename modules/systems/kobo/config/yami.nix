{inputs, ...}: {
  flake.custom.kobo.yami = {
    config,
    lib,
    pkgs,
    ...
  }: let
    home = config.home.homeDirectory;
    profile = config.home.profileDirectory;
    run = import "${inputs.yami}/nix/runtime.nix" pkgs;
    browser = lib.getExe inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta;
    niri = pkgs.niri.overrideAttrs (old: {
      patches = (old.patches or []) ++ [./niri-software-rendering.patch];
    });

    spawn = args: "spawn ${lib.concatMapStringsSep " " (a: ''"${a}"'') args};";
    msg = name: spawn ["yami-shell" "msg" name];

    binds =
      {
        "Mod+Return" = spawn ["kitty"];
        "Mod+C" = spawn ["code-oss"];
        "Mod+S" = spawn [browser];
        "Mod+I" = msg "settings";
        "Mod+A" = msg "screenshot";
        "Mod+Shift+A" = msg "control";
        "Mod+W" = "close-window;";
        "Mod+B" = "quit;";
        "Mod+Tab" = "focus-column-right-or-first;";
        "Mod+P" = "focus-window-up;";
        "Mod+L" = "focus-column-left;";
        "Mod+Semicolon" = "focus-window-down;";
        "Mod+Apostrophe" = "focus-column-right;";
        "Mod+BracketLeft" = ''set-column-width "-40";'';
        "Mod+BracketRight" = ''set-column-width "+40";'';
        "Mod+Shift+L" = msg "lock";
      }
      // lib.listToAttrs (lib.concatMap (n: let
        key = toString (lib.mod n 10);
      in [
        {
          name = "Mod+${key}";
          value = "focus-workspace ${toString n};";
        }
        {
          name = "Mod+Shift+${key}";
          value = "move-column-to-workspace ${toString n};";
        }
      ]) (lib.range 1 10));

    session = pkgs.writeText "kobo-niri-session" ''
      #!/bin/sh
      [ -r /etc/profile ] && . /etc/profile
      export PATH="${profile}/bin:/nix/var/nix/profiles/default/bin:$PATH"
      [ -r "${profile}/etc/profile.d/hm-session-vars.sh" ] && . "${profile}/etc/profile.d/hm-session-vars.sh"
      export XDG_CURRENT_DESKTOP=niri XDG_SESSION_TYPE=wayland
      if [ -z "$XDG_RUNTIME_DIR" ]; then
        XDG_RUNTIME_DIR=$(mktemp -d "/tmp/runtime-$(id -u).XXXXXX") || exit 1
        export XDG_RUNTIME_DIR
      fi
      exec dbus-run-session ${niri}/bin/niri --session
    '';

    greeterSession = pkgs.writeText "kobo-greet-session" ''
      #!/bin/sh
      export PATH="${niri}/bin:$PATH"
      exec /usr/local/lib/yami/greet-session
    '';

    greetdRun = pkgs.writeText "kobo-greetd-run" ''
      #!/bin/sh
      exec 2>&1
      # elogind's runit service waits for dbus and mounts /run/user and
      # /run/systemd before elogind starts. If greetd opens the first PAM
      # session first, D-Bus activation starts an unsupervised elogind and the
      # runit wrapper later overmounts /run/user, making /run/user/979 vanish
      # while the greeter validates its config and forcing a text login.
      while ! /usr/bin/sv status dbus 2>/dev/null | /usr/bin/grep -q '^run:' ||
            ! /usr/bin/sv status elogind 2>/dev/null | /usr/bin/grep -q '^run:' ||
            [ ! -S /run/dbus/system_bus_socket ] ||
            [ ! -s /run/systemd/seats/seat0 ]; do
        sleep 1
      done
      exec /usr/bin/greetd
    '';

    desktopEntry = pkgs.writeText "niri.desktop" ''
      [Desktop Entry]
      Name=Niri
      Exec=/usr/local/bin/kobo-niri-session
      Type=Application
      DesktopNames=niri
    '';

    pamLink = pkgs.writeText "91-kobo-nix-pam.sh" ''
      mkdir -p /run/wrappers/bin
      ln -sfn /usr/bin/unix_chkpwd /run/wrappers/bin/unix_chkpwd
    '';

    gpuDrivers = config.targets.genericLinux.gpu.drivers;
    gpuLink = pkgs.writeText "92-kobo-opengl-driver.sh" ''
      ln -sfn ${gpuDrivers} /run/opengl-driver
    '';

    nixConf = pkgs.writeText "kobo-nix.conf" (builtins.readFile ./nix.conf);
  in {
    imports = [inputs.yami.homeManagerModules.default];

    options.kobo.wallpaper = lib.mkOption {
      type = lib.types.str;
      default = "${home}/Pictures/Wallpapers/mana.jpg";
    };

    config = {
      programs.yami = {
        enable = true;
        appTheme = false;
        extraPackages = run.base ++ run.tools ++ [niri];
        settings = {
          lang = "en";
          wallpaper = config.kobo.wallpaper;
        };
      };

      xdg.configFile."niri/config.kdl".text = ''
        include optional=true "~/.config/yami/niri/yami.kdl"

        prefer-no-csd

        spawn-at-startup "pipewire"

        binds {
        ${lib.concatStrings (lib.mapAttrsToList (key: action: "    ${key} { ${action} }\n") binds)}}
      '';

      home.activation.checkExistingGpuDrivers = lib.mkForce (lib.hm.dag.entryAnywhere ''
        if [ "$(readlink /run/opengl-driver || true)" != "${gpuDrivers}" ]; then
          echo "kobo: /run/opengl-driver is not set to the current Nix GPU drivers; run: sudo kobo-yami-setup base" >&2
        fi
      '');

      home.activation.koboNixConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
        if ! ${pkgs.diffutils}/bin/cmp -s ${nixConf} /etc/nix/nix.conf; then
          echo "kobo: /etc/nix/nix.conf differs from the repository config; run: sudo kobo-yami-setup nix" >&2
        fi
      '';

      home.activation.koboGreetdRun = lib.hm.dag.entryAfter ["writeBoundary"] ''
        if ! ${pkgs.diffutils}/bin/cmp -s ${greetdRun} /etc/sv/greetd/run; then
          echo "kobo: /etc/sv/greetd/run differs from the repository service; run: sudo kobo-yami-setup greeter" >&2
        fi
      '';

      home.file.".local/bin/kobo-yami-setup" = {
        executable = true;
        text = ''
          #!/bin/bash
          set -euo pipefail

          if [ "$(id -u)" -ne 0 ] || [ -z "''${SUDO_USER:-}" ]; then
            echo "usage: sudo $0 base|greeter|nix" >&2
            exit 1
          fi
          case "''${1:-}" in
            base|greeter|nix) ;;
            *)
              echo "usage: sudo $0 base|greeter|nix" >&2
              exit 1
              ;;
          esac

          # Nix-built Mesa/GBM looks for drivers under /run/opengl-driver, which
          # non-nixos-gpu normally creates with systemd-tmpfiles. Void is runit,
          # so set it up here and at boot.
          install -Dm644 ${gpuLink} /etc/runit/core-services/92-kobo-opengl-driver.sh
          . /etc/runit/core-services/92-kobo-opengl-driver.sh
          ln -sfn ${gpuDrivers} /nix/var/nix/gcroots/kobo-opengl-driver

          case "''${1:-}" in
            base)
              xbps-install -Sy niri xwayland-satellite xdg-desktop-portal xdg-desktop-portal-gnome xdg-desktop-portal-gtk gnome-keyring greetd dbus polkit pipewire wireplumber kitty
              test -u /usr/bin/unix_chkpwd
              install -Dm644 ${pamLink} /etc/runit/core-services/91-kobo-nix-pam.sh
              . /etc/runit/core-services/91-kobo-nix-pam.sh
              install -Dm755 ${session} /usr/local/bin/kobo-niri-session
              ln -sfn ${niri} /nix/var/nix/gcroots/kobo-niri-session
              install -Dm644 ${desktopEntry} /usr/local/share/wayland-sessions/niri.desktop
              mkdir -p /etc/pipewire/pipewire.conf.d
              ln -sfn /usr/share/examples/wireplumber/10-wireplumber.conf /etc/pipewire/pipewire.conf.d/
              ln -sfn /usr/share/examples/pipewire/20-pipewire-pulse.conf /etc/pipewire/pipewire.conf.d/
              [ -e /var/service/dbus ] || ln -s /etc/sv/dbus /var/service/
              ;;
            greeter)
              ln -sfn ${config.programs.yami.package} /nix/var/nix/gcroots/kobo-yami-greet
              ${inputs.yami.inputs.yami-greet}/install-system.sh --system "$SUDO_USER" --bin ${config.programs.yami.package}/bin/yami-greet
              install -Dm755 ${greeterSession} /usr/local/lib/yami/kobo-greet-session
              sed -i 's|^command = .*|command = "/usr/local/lib/yami/kobo-greet-session"|' /etc/greetd/config.toml
              install -Dm755 ${greetdRun} /etc/sv/greetd/run
              ln -sfn ${niri} /nix/var/nix/gcroots/kobo-niri
              ;;
            nix)
              install -Dm644 ${nixConf} /etc/nix/nix.conf
              sv restart nix-daemon
              ;;
            *)
              echo "usage: sudo $0 base|greeter|nix" >&2
              exit 1
              ;;
          esac
        '';
      };
    };
  };
}

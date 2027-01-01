{
  self,
  inputs,
  ...
}: {
  flake.custom.commonModules.nixSettings = {pkgs, ...}: {
    nixpkgs = {
      config = {
        allowUnfree = false;
        permittedInsecurePackages = [
          "electron-39.8.10"
        ];
      };
      overlays = [
        inputs.nix-cachyos-kernel.overlays.pinned
        inputs.rust-overlay.overlays.default
        (_: prev: {
          openldap = prev.openldap.overrideAttrs {doCheck = false;};
        })
        (_: prev: {
          breakpad = inputs.lumina.lib.patches.breakpad prev.breakpad;
        })
        (_: prev: {
          xdg-desktop-portal = prev.xdg-desktop-portal.overrideAttrs (old: {
            preCheck =
              (old.preCheck or "")
              + ''
                # Nested Bubblewrap cannot configure loopback inside the Nix
                # build sandbox. Upstream provides test-only opt-outs; runtime
                # validation remains sandboxed.
                export XDP_VALIDATE_ICON_INSECURE=1
                export XDP_VALIDATE_SOUND_INSECURE=1
              '';
          });
        })
        (_: prev: {
          millennium = prev.millennium.overrideAttrs (finalAttrs: old: {
            version = "3.7.0";
            src = prev.fetchFromGitHub {
              owner = "SteamClientHomebrew";
              repo = "Millennium";
              tag = "v${finalAttrs.version}";
              hash = "sha256-W7QYDRVxsAAxHIDlwDmDrpIiS3jAGiDT52vkL9Ji1pY=";
            };
            cargoDeps = prev.rustPlatform.fetchCargoVendor {
              inherit (finalAttrs) src;
              inherit (old) cargoRoot;
              hash = "sha256-S3ScLyZQiCFE6oOG83x8HH/OShhOby3z29e9xgvVcdw=";
            };
          });
        })
        (_: prev: {
          opencode-desktop = prev.opencode-desktop.overrideAttrs (old: {
            # packages/desktop/crates/terminal/build.rs builds libghostty-vt
            # with a hard-coded 600s Zig timeout, which CI builders exceed.
            # Build it in preBuild from nixpkgs' staged source/cache and let
            # build.rs link the archive via GHOSTTY_VT_LIB instead.
            preBuild =
              (old.preBuild or "")
              + ''
                ghostty_prefix="$TMPDIR/ghostty-vt-prefix"
                ${prev.lib.optionalString prev.stdenv.hostPlatform.isLinux ''
                  substituteInPlace "$TMPDIR/ghostty-src/src/build/GhosttyLibVt.zig" \
                    --replace-fail 'lib.bundle_compiler_rt = true;' 'lib.bundle_compiler_rt = false;' \
                    --replace-fail 'lib.bundle_ubsan_rt = true;' 'lib.bundle_ubsan_rt = false;'
                ''}
                (
                  cd "$TMPDIR/ghostty-src"
                  ZIG_GLOBAL_CACHE_DIR="$TMPDIR/ghostty-vt-cache/zig-pkg-cache" \
                    zig build \
                      -j"$NIX_BUILD_CORES" \
                      -Demit-lib-vt=true \
                      -Doptimize=ReleaseFast \
                      -Dsimd=true \
                      -Dcpu=baseline \
                      -Dversion-string="$(cat VERSION)" \
                      -Dapp-runtime=none \
                      -Demit-xcframework=false \
                      -Demit-themes=false \
                      --cache-dir "$TMPDIR/ghostty-vt-build-cache" \
                      --prefix "$ghostty_prefix"
                )
                export GHOSTTY_VT_LIB="$ghostty_prefix/lib/libghostty-vt.a"
              '';
          });
        })
        (_: prev: {
          lazarus-qt6 = prev.lazarus-qt6.overrideAttrs (_: {
            postInstall = let
              ldFlags = ''$(echo "$NIX_LDFLAGS" | sed -re 's/-rpath [^ ]+//g' | tr -s ' ' | sed -re 's/(^ *| *$)//g')'';
            in ''
              wrapProgram $out/bin/startlazarus \
                --prefix NIX_LDFLAGS ' ' "${ldFlags}" \
                --prefix NIX_LDFLAGS_${prev.binutils.suffixSalt} ' ' "${ldFlags}" \
                --prefix LCL_PLATFORM ' ' "$LCL_PLATFORM" \
                --prefix PATH ':' "${prev.lib.makeBinPath [prev.fpc prev.gdb prev.gnumake prev.binutils]}"
            '';
          });
        })
      ];
    };
    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        fallback = true;
        substituters = [
          "https://cache.lantian.pub/lantian"
          "https://noctalia.cachix.org"
          "https://cache.manic.systems"
        ];
        trusted-public-keys = [
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };
  };
}

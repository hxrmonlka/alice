#!/usr/bin/env bash
# Bootstrap a fresh Void Linux install for the kobo yami/Niri Home Manager setup.
#
# Run as the target user (default: yianyi) with sudo access:
#   ./scripts/setup-void.sh [flake-target]
#
# The script can also be run with curl; if it is not already inside the Alice
# checkout it clones it to ~/alice (override with ALICE_DIR/ALICE_REPO/ALICE_BRANCH).
set -euo pipefail

TARGET="${1:-${ALICE_TARGET:-yianyi@kobo}}"
TARGET_USER="${TARGET%@*}"
REPO_URL="${ALICE_REPO:-https://github.com/hxrmonlka/alice.git}"
REPO_BRANCH="${ALICE_BRANCH:-test-den}"

say() { printf '\n==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
usage() {
  cat <<EOF
Usage: $(basename "$0") [flake-target]

  flake-target  Home Manager configuration (default: yianyi@kobo)
  environment   ALICE_DIR, ALICE_REPO, ALICE_BRANCH, ALICE_TARGET
EOF
}
case "${1:-}" in
  -h | --help) usage; exit 0 ;;
esac
[[ $# -le 1 ]] || { usage >&2; exit 2; }

[[ -r /etc/os-release ]] || die "/etc/os-release not found"
# shellcheck disable=SC1091
. /etc/os-release
[[ ${ID:-} == void ]] || die "this script is for Void Linux (found: ${ID:-unknown})"
command -v xbps-install >/dev/null || die "xbps-install not found"
[[ ${EUID} -ne 0 ]] || die "run as ${TARGET_USER}, not root (the script uses sudo)"
[[ $(id -un) == "$TARGET_USER" ]] || die "run as ${TARGET_USER} (flake target ${TARGET}), not $(id -un)"

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
[[ -n $TARGET_HOME ]] || die "no such user: ${TARGET_USER}"
[[ $HOME == "$TARGET_HOME" ]] || die "flake target expects HOME=${TARGET_HOME}, current HOME=${HOME}"
command -v sudo >/dev/null || die "sudo not found (install sudo and add ${TARGET_USER} to wheel)"

say "Authenticating sudo"
sudo -v

say "Installing Void bootstrap packages"
sudo xbps-install -Sy git curl ca-certificates sudo nix dbus elogind

script_path="${BASH_SOURCE[0]:-}"
script_dir=""
if [[ -n $script_path && -f $script_path ]]; then
  script_dir="$(cd -- "$(dirname -- "$script_path")" && pwd)"
fi
repo_root=""
if [[ -n $script_dir && -f "$script_dir/../flake.nix" ]]; then
  repo_root="$(cd -- "$script_dir/.." && pwd)"
else
  repo_root="${ALICE_DIR:-$HOME/alice}"
fi

if [[ ! -f "$repo_root/flake.nix" ]]; then
  say "Cloning Alice into $repo_root"
  mkdir -p "$(dirname -- "$repo_root")"
  git clone --branch "$REPO_BRANCH" "$REPO_URL" "$repo_root"
fi
[[ -f "$repo_root/flake.nix" ]] || die "no flake.nix found in $repo_root"

nix_conf="$repo_root/modules/systems/kobo/config/nix.conf"
[[ -r $nix_conf ]] || die "missing $nix_conf"
grep -Eq "^trusted-users = (.* )?${TARGET_USER}( .*)?$" "$nix_conf" ||
  die "repo nix.conf does not trust ${TARGET_USER}; add it to trusted-users"

say "Enabling dbus, elogind, and nix-daemon"
service_dir=""
for dir in /var/service /etc/runit/runsvdir/default /run/runit/service; do
  if [[ -d $dir ]]; then
    service_dir="$dir"
    break
  fi
done
[[ -n $service_dir ]] || die "runit service directory not found"
enable_service() {
  local svc="$1"
  [[ -d "/etc/sv/$svc" ]] || die "missing runit service: /etc/sv/$svc"
  if [[ ! -e "$service_dir/$svc" ]]; then
    sudo ln -s "/etc/sv/$svc" "$service_dir/$svc"
  fi
  sudo sv up "$svc" >/dev/null 2>&1 || true
}
enable_service dbus
enable_service elogind

say "Installing canonical Nix daemon config"
sudo install -Dm644 "$nix_conf" /etc/nix/nix.conf
enable_service nix-daemon
sudo sv restart nix-daemon >/dev/null 2>&1 || sudo sv up nix-daemon
sleep 1

export PATH="$HOME/.nix-profile/bin:$HOME/.local/bin:$PATH"
for _ in $(seq 1 30); do
  nix show-config >/dev/null 2>&1 && break
  sleep 0.5
done
nix_config="$(nix show-config 2>/dev/null || true)"
grep -q '^http2 = false$' <<<"$nix_config" ||
  die "nix-daemon did not pick up /etc/nix/nix.conf"

say "Applying Home Manager configuration ${TARGET} from ${repo_root}"
if command -v home-manager >/dev/null 2>&1; then
  home-manager switch --flake "$repo_root#$TARGET"
else
  nix run github:nix-community/home-manager -- switch --flake "$repo_root#$TARGET"
fi

setup="$HOME/.local/bin/kobo-yami-setup"
[[ -x $setup ]] || die "Home Manager did not install $setup"

say "Applying Nix config, Void packages, and yami greeter"
sudo "$setup" nix
sudo "$setup" base
sudo "$setup" greeter

cat <<EOF

Setup complete.

Reboot to switch to the yami login screen (greetd starts on the next boot):
  sudo reboot
EOF

<h1 align="center">
⏾ Alice .✦ ݁˖
</h1>

<p align="center">
  <img src="https://img.shields.io/github/last-commit/hxrmonlka/alice?style=for-the-badge&color=E8E8E8&logo=git&logoColor=ffffff&labelColor=1a1a1a" alt="Last Commit">
  <img src="https://img.shields.io/github/repo-size/hxrmonlka/alice?style=for-the-badge&color=E8E8E8&label=SIZE&logo=protondrive&logoColor=ffffff&labelColor=1a1a1a" alt="Repo Size">
  <img src="https://img.shields.io/github/license/hxrmonlka/alice?style=for-the-badge&color=E8E8E8&logo=opensourceinitiative&logoColor=ffffff&labelColor=1a1a1a" alt="License">
</p>
<details>
<summary><b>What is this?</b></summary>
<ul>
<li> It's my NixOS dotfiles. It's not really focused on ricing since it's genuinely just a NixOS dotfiles. </li>
<li>This one's more focused on functionality than aesthetics, though, I <i>could</i> maybe think of that soon. (Maybe that's already happening.) </li>
</ul>
</details>
<details>
<summary><b>Where is Epsilon?</b></summary>
As of now, Epsilon is still in development (it's still in a local repository lol). It's not ready to be applied in Alice yet. :(
</details>
<details>
<summary><b>Where can I learn more about it?</b></summary>
You can learn more about it by going through the <a href="https://github.com/hxrmonlka/alice/wiki">documentation</a>.
</details>

## Introduction

Alice is built upon the [Dendritic pattern](https://discourse.nixos.org/t/the-dendritic-pattern/61271); it uses vic's import-tree to practically autoload whatever Nix modules is inside the `modules` directory. flake-parts is used to break my Nix dotfiles into small flakes, basically.

Each hosts are managed by collaborators who use Alice's dotfiles:

- `tanuki` is managed by [seiryouden](https://github.com/seiryouden).
- `ekpyrosis` and other systems are managed by [hxrmonlka](https://github.com/hxrmonlka), and [yixanni](https://github.com/yixanni).

### Branches

`tanu` and `test-den` merges together daily, but most of the time `test-den` updates `tanu` while `main` can only accept when the dotfiles are stable. (Which takes a while.)

`test-den` still needs to be clean without any force pushes resulting into conflicts, mostly. That's why `tanu` receives them instead, it's a clear ground between the two.

### Gallery

Current look of each hosts in Alice:

<table align="center">
  <tr>
    <td align="center" width="50%">
      <a href="previews/preview_1.png">
        <img src="previews/preview_1.png" width="100%" alt="Ekpyrosis screenshot"/>
      </a>
      <br/>
      <sub><b>Ekpyrosis/Chrysopoeia</b></sub>
    </td>
    <td align="center" width="50%">
      <a href="previews/preview_2.png">
        <img src="previews/preview_2.png" width="100%" alt="Tanuki screenshot"/>
      </a>
      <br/>
      <sub><b>Tanuki</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2" width="100%">
      <a href="previews/preview_3.png">
        <img src="previews/preview_3.png" width="50%" alt="Kobo screenshot"/>
      </a>
      <br/>
      <sub><b>Kobo</b></sub>
    </td>
  </tr>
</table>

Each hosts have their kind of aesthetics, hardware settings, etc. Depending on the set up, they are also used for specific fields. `ekpyrosis`/`chrysopoeia` is made entirely for daily-basis activities, `tanuki` is slightly more for the gaming side.

## Structure

This is a basic example of what Alice currently contains, preferably focusing on the important part.

```
.
├── flake.nix              # mkFlake + import-tree ./modules
├── flake.lock
├── modules/
│   ├── systems/           # Nix declarations for other systems
│   │   └── parts.nix        # flake.custom.system-modules + flake.custom.kobo
│   ├── parts.nix          # Supported systems declaration
│   ├── common/             # Shared NixOS config (boot, fonts, services, nix settings)
│   │   ├── parts.nix        # flake.custom.commonModules
│   │   └── home/            # Shared Home Manager config
│   ├── cursor-themes.nix
│   ├── gaming/              # Gaming packages and settings
│   ├── hardware/            # Hardware, driver, and hardware-profile modules
│   │   └── parts.nix        # flake.custom.hardwareModules
│   ├── home/
│   │   ├── parts.nix        # flake.custom.alice + flake.custom.konoe + flake.custom.home-common
│   │   ├── alice/            # Home Manager modules for user alice
│   │   └── konoe/            # Home Manager modules for user konoe
│   └── hosts/
│       ├── parts.nix         # flake.custom.ekpyrosis + flake.custom.chrysopoeia + flake.custom.tanuki
│       ├── ekpyrosis/        # hxrmonlka, yixanni
│       ├── tanuki/           # seiryouden
│       └── dev-shell.nix     # `nix develop` VM testing shell
└── scripts/                  # Git hook install script
```

Each area declares the namespace its modules write into in its own `parts.nix` (`modules/parts.nix` only declares the supported systems):

| Namespace                      | Declared in                  | Source                      | Description                                     |
| :----------------------------- | :--------------------------- | :-------------------------- | :---------------------------------------------- |
| `flake.custom.ekpyrosis`       | `modules/hosts/parts.nix`    | `modules/hosts/ekpyrosis`   | System-level config for Ekpyrosis               |
| `flake.custom.chrysopoeia`     | `modules/hosts/parts.nix`    | `modules/hosts/chrysopoeia` | System-level config for Chrysopoeia             |
| `flake.custom.tanuki`          | `modules/hosts/parts.nix`    | `modules/hosts/tanuki`      | System-level config for Tanuki                  |
| `flake.custom.alice`           | `modules/home/parts.nix`     | `modules/home/alice`        | Home Manager modules for user alice             |
| `flake.custom.konoe`           | `modules/home/parts.nix`     | `modules/home/konoe`        | Home Manager modules for user konoe             |
| `flake.custom.home-common`     | `modules/home/parts.nix`     | `modules/common/home`       | Shared Home Manager config                      |
| `flake.custom.commonModules`   | `modules/common/parts.nix`   | `modules/common`            | Shared NixOS config                             |
| `flake.custom.hardwareModules` | `modules/hardware/parts.nix` | `modules/hardware`          | Hardware and driver modules                     |
| `flake.custom.system-modules`  | `modules/systems/parts.nix`  | `modules/systems`           | Other systems that doesn't revolve around NixOS |
| `flake.custom.kobo`            | `modules/systems/parts.nix`  | `modules/systems/kobo`      | Dedicated modules in kobo                       |

## Getting Started

Prerequisites:

- Nix with the `flakes` and `nix-command` experimental features enabled.
- [`nh`](https://github.com/nix-community/nh), used for rebuilds.

Clone the repo and rebuild your system:

```bash
git clone --branch test-den https://github.com/hxrmonlka/alice.git ~/alice-project/alice
cd ~/alice-project/alice
nh os switch
```

Test a host in a disposable VM:

```bash
nix develop
build-vm <host>   # ekpyrosis, tanuki
```

## For other systems...

Use this command to switch to a home-manager configuration with `nix run` if it's your system's first time using it:

```bash
nix run github:nix-community/home-manager -- switch --flake /path/to/alice#myuser@hostname
```

You might want to also set `programs.home-manager.enable` to `true` on the way.

### Void Linux (kobo / yami + Niri)

On a fresh Void Linux install, log in as `yianyi` (a `wheel` user with sudo) and run:

```bash
git clone --branch test-den https://github.com/hxrmonlka/alice.git
cd alice
./scripts/setup-void.sh
sudo reboot
```

The script can also be run without a checkout (`curl -fsSL https://raw.githubusercontent.com/hxrmonlka/alice/test-den/scripts/setup-void.sh | bash`); it will clone the repo to `~/alice`. It installs the Void bootstrap packages, enables `dbus`, `elogind`, and `nix-daemon`, installs the kobo Nix config, applies `yianyi@kobo` with Home Manager, runs `kobo-yami-setup` for the desktop/greeter, and sets up the boot-time `/run/opengl-driver` link. The yami login screen starts on the next boot.

## License

Alice is licensed under the [BSD 3-Clause License](LICENSE).

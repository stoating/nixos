# nixos

Personal NixOS flake configuration for two hosts: a Framework laptop and a DigitalOcean droplet.

## Screenshots

![desktop](assets/screenshot.png)

| greeter | boot | splash |
|---------|-------------|-----------------|
| ![Greeter](assets/greeter.png) | ![Boot](assets/boot.PNG) | ![Loading screen](assets/loading-screen.png) |

## Hosts

| Host | Machine | User | Purpose |
|------|---------|------|---------|
| `framework` | Framework laptop | `zack` | Daily driver — Wayland (niri) + noctalia shell |
| `fra1-01` | DigitalOcean droplet (FRA1) | `admin` / `deploy` / `release` | nginx + ACME in front of stoating.com and zacharyrslade.com (`web-apps`) |

## Rebuild

```bash
# From /home/zack/nixos
sudo nixos-rebuild switch --flake .#framework

# Droplets: deploy-rs from this machine (or the deploy workflow)
nix run --inputs-from . deploy-rs -- .#fra1-01
```

> **Important:** any new `.nix` file must be staged (`git add`) before rebuilding. `import-tree` uses git to enumerate files — unstaged files are invisible to Nix.

## Architecture

All `.nix` files under `modules/` are auto-imported via [`import-tree`](https://github.com/vic/import-tree). There is no manual module registration.

```
modules/
  parts.nix                      # systems + pkgs (allowUnfree = true)
  deploy.nix                     # flake.deploy option + deploy-rs checks
  hosts/
    framework/                   # nixosConfigurations.framework
    digital-ocean/
      common/                    # digital-ocean-{hardware,configuration}: shared by droplets
      fra1-01/                   # nixosConfigurations.fra1-01 + deploy.nodes.fra1-01
  home/
    common/config/               # shared defaults exported as flake.lib.*
    zack/                        # user modules + per-tool overrides
    vps/                         # VPS admin user module
  module/<category>/
    <category>.nix               # root: options + imports all tools
    packages/<tool>.nix          # tool sub-module gated on its enable option
  peripherals/                   # keyboard, monitors, NAS, printer
```

### Key inputs

| Input | Purpose |
|-------|---------|
| `nixpkgs` | nixos-unstable |
| `flake-parts` | Structures flake outputs |
| `import-tree` | Auto-discovers `modules/**/*.nix` |
| `home-manager` | Integrated (follows nixpkgs) |
| `wrapper-modules` | Wraps niri with custom settings |
| `claude-desktop` | Claude Desktop Linux build |
| `vscode` | Follows nixpkgs by default; pin by changing URL |
| `disko` | Declarative disk layout for DigitalOcean droplets (nixos-anywhere installs) |
| `sops-nix` | Secrets encrypted in git, decrypted on the host (`.sops.yaml`, `secrets/`) |
| `deploy-rs` | Remote deploys with magic rollback (`flake.deploy.nodes`) |

### Binary caches

| Cache | Where configured |
|-------|-----------------|
| `cache.nixos.org` | `configuration.nix` nix.settings |
| `devenv.cachix.org` | `configuration.nix` nix.settings |

## Module system

Options live under `config.<category>.programs.<tool>.enable`. Enable them in `modules/home/zack/home.nix`.

| Category | Tools |
|----------|-------|
| `ai` | claude-code, claude-desktop, codex, whisper-cpp |
| `backup` | restic |
| `browser` | chrome, chromium, firefox |
| `containers` | podman-desktop (docker/podman engines are system-level `virtualisation.*`) |
| `data` | jq, yq |
| `development` | git, gh, lazygit, direnv, devenv, delta, nvd, nh |
| `development.languages` | python, clojure, nodejs, jdk |
| `development.language-tools` | uv, clj-kondo |
| `editor` | vscode, vim, neovim, emacs |
| `files` | fd, ripgrep, yazi, mc, eza, dust |
| `media` | asciinema, auto-editor, ffmpeg, discord, kdenlive, mpv, obs-studio, pear-desktop, rapid-photo-downloader, grim, slurp, wl-clipboard |
| `monitoring` | btop, bandwhich, gping, fastfetch |
| `passwords` | keepassxc |
| `productivity` | libreoffice, onlyoffice, wpsoffice |
| `shell-cli` | zsh, fish, nushell |
| `shell-tools` | atuin, fzf, zoxide, navi, tldr, starship |
| `database` | nix-index (+ comma with prebuilt index, via nix-index-database) |
| `terminal` | tmux, ghostty, rex, rex-rune |
| `theming` | bat, cursor, gtk |
| `compositor` | nixosModule — `compositor.type = "niri"` |
| `shell-desktop` | nixosModule — `shell-desktop.type = "noctalia"` |

### Common defaults

Shared settings are exported as `flake.lib.*` from `modules/home/common/config/`:

- `self.lib.monitors` — connector names for HP external (`DP-1`) and built-in (`eDP-2`)
- `self.lib.theme` — active theme (Ayu; Nord also defined): palette, cursor, opacity, per-app theme names

User configs overlay them with `lib.recursiveUpdate`.

## Adding a new program

1. Create `modules/module/<category>/packages/<tool>.nix` — gate config with `lib.mkIf config.<category>.programs.<tool>.enable`
2. Add `self.homeModules.<tool>` to imports in the category root module
3. Add `<tool>.enable = lib.mkEnableOption "..."` to the root module's options
4. Enable in `modules/home/zack/home.nix`
5. If user config needed: create `modules/home/zack/config/<tool>.nix` and import it in `home.nix`
6. `git add` every new file
7. Rebuild

## Running unavailable tools

Prefix any command with `,` to run a nixpkg on the fly without installing it:

```bash
, alejandra .
, nix-tree
```

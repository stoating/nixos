# AGENTS.md

Guidance for coding agents (Claude Code, Codex, and others) working in this
repository. This is the only instruction file: Claude Code reads AGENTS.md
when no CLAUDE.md exists, so do not add one.

## NixOS Management Skill

The `.claude/skills/nixos-managing/` directory contains a structured skill
for managing NixOS systems. It is placed there by Nix (pinned via `flake.lock`,
sourced from `michalzubkowicz/nixos-management-skill`) and is gitignored.

1. Treat `.claude/skills/nixos-managing/SKILL.md` as the entry point — it contains a decision
   table pointing to the right reference file for the task.
2. Load reference files on demand based on that table:
   - `configuration.md` — flakes, modules, packages, services, secrets
   - `vm-management.md` — `nixos-rebuild`, generations, rollback, remote deploy
   - `installation.md` — initial install, disko, hardware configuration
   - `image-building.md` — ISO, VM, disk images
   - `impermanence.md` — ephemeral root, wipe-on-boot
   - `luks.md` — disk encryption, remote unlock (SSH, Tailscale)
   - `monitoring.md` — health checks and alerting
   - `anti-patterns.md` — common mistakes
3. Verify every NixOS option before suggesting it.
4. Ask about execution context (local vs. remote deploy) before suggesting
   commands.

## Rebuild

```bash
sudo nixos-rebuild switch --flake .#framework
```

Run from `/home/zack/nixos`. **Any new `.nix` file must be staged (`git add`) before rebuilding** — `import-tree` uses git to enumerate files; unstaged files are invisible to Nix.

## Architecture

This is a NixOS flake with two hosts: `framework` (laptop, user `zack`) and `fra1-01` (DigitalOcean droplet: stoating.com, zacharyrslade.com). All `.nix` files under `modules/` are auto-imported via `import-tree`. There is no manual module registration.

### Key inputs

| Input | Purpose |
| ------- | --------- |
| `nixpkgs` | nixos-unstable channel |
| `flake-parts` | Structures flake outputs |
| `import-tree` | Auto-discovers `modules/**/*.nix` |
| `home-manager` | Integrated (not standalone) via `nixosModules.home-manager`; follows nixpkgs |
| `wrapper-modules` | Used to wrap niri with custom settings |
| `claude-desktop` | Claude Desktop Linux build |
| `vscode` | Follows nixpkgs by default; pin by changing URL |
| `disko` | Declarative disk layout for DigitalOcean droplets (nixos-anywhere installs) |
| `sops-nix` | Secrets encrypted in git, decrypted on the host (`.sops.yaml`, `secrets/`) |
| `deploy-rs` | Remote deploys with magic rollback (`flake.deploy.nodes`) |

### Binary caches

| Cache | Where configured |
| ------- | ----------------- |
| `cache.nixos.org` | `configuration.nix` nix.settings |
| `devenv.cachix.org` | `configuration.nix` nix.settings |
| `rex-rune.cachix.org` | `configuration.nix` nix.settings |

### Directory layout

``` bash
modules/
  parts.nix                            # systems + pkgs (allowUnfree = true)
  deploy.nix                           # flake.deploy.nodes option + deploy-rs checks
  hosts/
    framework/
      default.nix                      # nixosConfigurations.framework
      configuration.nix                # system config (boot, networking, nix.settings)
      hardware.nix                     # nixos-generate-config output
    digital-ocean/
      common/hardware.nix              # digital-ocean-hardware: DO module + disko layout
      common/configuration.nix         # digital-ocean-configuration: ssh, users, nix, nginx, acme, sops
      hosts.json                       # every droplet's data: domain, static address, prefix, gateway
      hosts.nix                        # from hosts.json: nixosConfigurations.<host> + deploy.nodes.<host>
      fra1-01/configuration.nix        # nixosModules.fra1-01-configuration: web-apps.instances
  home/
    common/config/
      monitors.nix                     # flake.lib.monitors = {hp, fw} connector names
      theme.nix                        # flake.lib.theme = {colors, cursor, opacity, ...} (active: Ayu)
    zack/
      home.nix                         # wires all nixosModules + homeModules for user zack
      config/<tool>.nix                # user overrides (flake.homeModules.zacks-<tool>)
      peripherals/<item>.nix           # hardware overrides (flake.nixosModules.zacks-<item>)
    vps/
      admin.nix                        # nixosModule for VPS admin user
  module/<category>/
    <category>.nix                     # root module: options interface + imports all tools
    packages/<tool>.nix                # tool sub-module: package + default config
  peripherals/
    peripherals.nix                    # aggregates keyboard, monitors, nas, printer, iphone, wally-cli
    keyboard/keyboard.nix              # config.keyboard.xkb.{layout,variant} options
    monitors/monitors.nix              # config.monitors[] schema
    nas/nas.nix                        # SMB mount options
    printer/printer.nix                # CUPS options
```

### Module categories

All homeModules unless noted. Options live under `config.<category>.programs.<tool>.enable` (or `config.<category>.languages.<tool>.enable` for development languages, `config.development."language-tools".<tool>.enable` for language-adjacent tools like uv and clj-kondo).

| Category | Programs / options |
| ---------- | -------------------- |
| `ai` | claude-code, claude-desktop, codex, whisper-cpp |
| `backup` | restic |
| `browser` | chrome, chromium, firefox |
| `containers` | podman-desktop (docker/podman engines are system-level `virtualisation.*`) |
| `data` | jq, yq |
| `development` | **programs:** git, gh, lazygit, direnv, devenv, delta, nvd, nh — **languages:** python, clojure, nodejs, jdk — **language-tools:** uv, clj-kondo |
| `editor` | vscode, vim, neovim, emacs |
| `files` | fd, ripgrep, yazi, mc, eza, dust |
| `media` | asciinema, auto-editor, ffmpeg, discord, kdenlive, mpv, obs-studio, pear-desktop, rapid-photo-downloader, grim, slurp, wl-clipboard |
| `monitoring` | btop, bandwhich, gping, fastfetch |
| `passwords` | keepassxc |
| `productivity` | libreoffice, onlyoffice, wpsoffice |
| `shell-cli` | zsh, fish, nushell |
| `shell-tools` | atuin, fzf, zoxide, navi, tldr, starship |
| `database` | nix-index (+ comma with prebuilt index, via nix-index-database) |
| `terminal` | tmux, ghostty, rex (server + CLI, user service), rex-rune (GUI client; `Mod+Return`) |
| `theming` | bat, cursor, gtk (self-contained; see below) |
| `compositor` | **nixosModule** — `config.compositor.type` enum (currently: "niri") |
| `shell-desktop` | **nixosModule** — `config.shell-desktop.type` string (currently: "noctalia") |
| `networking` | **nixosModule** — tailscale, ausweisapp (opens UDP 24727 for phone-as-card-reader) |
| `secrets` | **nixosModule** — sops (sops-nix; recipients in `.sops.yaml`) |
| `web-apps` | **nixosModule**, self-contained — `web-apps.instances.<name>` (jar or static app: user, systemd, nginx vhost + ACME, release dirs) |
| `startup` | **nixosModule** — elegant-grub2, plymouth, nwg-hello (greetd); host values in `hosts/framework/startup/` |

### Module wrapper pattern

Every `.nix` file wraps its module via flake-parts:

```nix
{ self, inputs, ... }: {
  flake.nixosModules.<name> = { pkgs, lib, config, ... }: {
    # NixOS module body
  };
}
```

For home-manager modules use `flake.homeModules.<name>`. Only include `self`/`inputs` in the outer args if actually used.

**When a file declares `options` at the top level**, all `flake.*` assignments must move into an explicit `config = {}` block (bare assignments and `options` cannot coexist at the top level):

```nix
{ self, lib, ... }: {
  config.flake.homeModules.foo = { ... }: { };  # moved into config
  options.flake.foo.bar = lib.mkOption { type = lib.types.str; };
}
```

### Root module pattern

Each category's root module (`<category>.nix`) imports all tool sub-modules and declares `options.<category>.programs.<tool>.enable` options. It has **no `config` block** — each sub-module gates itself.

### Tool sub-module pattern

Each sub-module reads the enable option and gates itself with `lib.mkIf`. Always use the block form:

```nix
{ ... }: {
  flake.homeModules.<tool> = { lib, config, pkgs, ... }: {
    home.packages = lib.mkIf config.<category>.programs.<tool>.enable [
      pkgs.<tool>
    ];
  };
}
```

Tools with a home-manager `programs.<tool>` module use that instead of `home.packages`:

```nix
programs.<tool> = lib.mkIf config.<category>.programs.<tool>.enable {
  enable = true;
};
```

**Self-contained variant** (used by theming sub-modules): the sub-module declares its own option and a `config = lib.mkIf` block, skipping the root module's option list entirely.

### System-level modules with type selectors

`compositor` and `shell-desktop` are nixosModules with an enum/string `type` option. They are imported in `home/zack/home.nix` **outside** the `home-manager.users.zack` block, and their `type` is set there:

```nix
compositor.type = "niri";
shell-desktop.type = "noctalia";
```

### Niri wrapper pattern

The niri sub-module uses `wrapper-modules` to compose settings without patching:

```nix
package = inputs.wrapper-modules.wrappers.niri.wrap { inherit pkgs; settings = { ... }; };
```

### Common defaults pattern

Shared settings live in `home/common/config/<tool>.nix` and are exported as `flake.lib.*`. User configs overlay them with `lib.recursiveUpdate`:

```nix
programs.<tool>.settings = lib.recursiveUpdate self.lib.<tool>.commonSettings {
  # user-specific overrides
};
```

Current lib exports: `self.lib.monitors`, `self.lib.theme`.

### Naming conventions

- NixOS modules: `flake.nixosModules.<kebab-case>`, referenced as `self.nixosModules.<name>`
- Home-manager modules: `flake.homeModules.<kebab-case>`, referenced as `self.homeModules.<name>`
- User override modules: named `zacks-<tool>` (e.g. `zacks-vscode`)
- Common defaults exported as: `flake.lib.<tool>.commonSettings`

## Droplets (DigitalOcean)

- Shared by every droplet: `hosts/digital-ocean/common/hardware.nix`
  (DO module + disko layout) and `common/configuration.nix` (ssh, users, nix,
  nginx, ACME, sops). A droplet is an entry in `hosts.json` (data only, no
  Nix: its address is static, DO has no DHCP); `hosts.nix` makes its
  nixosConfiguration and `deploy.nodes` entry. Its folder only adds
  `nixosModules.<host>-configuration` (`web-apps.instances`), if it runs sites.
- Deploy from the laptop: `nix run --inputs-from . deploy-rs -- .#fra1-01`
  (magic rollback). First install: nixos-anywhere with `--flake .#<host>`.
- SSH: only the passphrase-protected `~/.ssh/id_ed25519_protected` is
  authorized (`admin`, `deploy`); CI keys get their own entries.
- Secrets: sops-nix. Recipients in `.sops.yaml`; never commit plaintext
  secrets, private keys, or droplet IPs (the repo is public).
- Garbage collection: `programs.nh.clean --keep 5` (framework:
  `--keep 20 --keep-since 7d --keep-one`). Do not also enable `nix.gc`.

## Adding a new program — checklist

1. Create `modules/module/<category>/packages/<tool>.nix` — gate its config with `lib.mkIf config.<category>.programs.<tool>.enable`
2. Add `self.homeModules.<tool>` to imports in the category root module
3. Add `<tool>.enable = lib.mkEnableOption "..."` to the root module's options
4. Enable in `modules/home/zack/home.nix`: `<category>.programs.<tool>.enable = true`
5. If user config needed: create `modules/home/zack/config/<tool>.nix` and import it in `home.nix`
6. If shared defaults needed: add `modules/home/common/config/<tool>.nix`
7. `git add` every new file
8. Rebuild

## Running unavailable tools

If a CLI tool is not found during a task, try prefixing the command with `,` (comma) before giving up or asking the user to install it. Comma runs any nixpkg on the fly without permanently installing it:

```bash
, <tool> [args...]   # e.g. ", alejandra ." or ", nix-tree"
```

This avoids the need for `nix shell -p <pkg> --command <tool>` boilerplate.

## Host facts

| Key | Value |
| ----- | ------- |
| Host | `framework` |
| User | `zack` |
| Shell | `zsh` |
| Compositor | `niri` (Wayland) |
| Desktop shell | `noctalia` |
| Display manager | greetd + nwg-hello |
| Audio | PipeWire (ALSA + Pulse) |
| Keyboard layout | `de` |
| Monitors | `DP-1` (HP external) + `eDP-2` (built-in, scale 1.5) |
| NAS | 192.168.178.145 — SMB share "homes" + Synology Drive |
| Printer | Brother MFC-J4340DW at 192.168.178.50 |
| Timezone | `Europe/Berlin` |
| State version | `25.11` — do not change unless intentionally migrating |
| Theme | Ayu Mirage (switch via `name` in `home/common/config/theme.nix`; Nord also defined) |

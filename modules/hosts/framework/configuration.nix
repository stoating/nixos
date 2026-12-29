{ self, ... }: {

  flake.nixosModules.framework-configuration = { pkgs, lib, config, ... }: {
    imports = [
      self.nixosModules.framework-hardware
      self.nixosModules.framework-startup
      self.nixosModules.home-zack
    ];

    boot = {
      kernelParams = [ "quiet" "udev.log_level=3" "systemd.show_status=auto" ];
      consoleLogLevel = 3;
      # Unlock via TPM2 (enrolled with systemd-cryptenroll); falls back to the
      # passphrase if the TPM refuses, e.g. after a firmware update.
      initrd.luks.devices = {
        "luks-fc9114b1-0781-498c-90ba-02ca49773a28".crypttabExtraOpts = [ "tpm2-device=auto" ];  # root; device in hardware.nix
        "luks-e13d7e39-2fc5-4ce4-8f3c-420e2197a26b" = {                                       # swap
          device            = "/dev/disk/by-uuid/e13d7e39-2fc5-4ce4-8f3c-420e2197a26b";
          crypttabExtraOpts = [ "tpm2-device=auto" ];
        };
      };
    };

    networking = {
      firewall.enable = true;
      hostName = "fw";
      networkmanager.enable = true;
    };

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "root" "zack" ];
      substituters = [
        "https://cache.nixos.org"
        "https://devenv.cachix.org"
        "https://rex-rune.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="
      ];
    };

    time.timeZone = "Europe/Berlin";

    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS        = "de_DE.UTF-8";
        LC_IDENTIFICATION = "de_DE.UTF-8";
        LC_MEASUREMENT    = "de_DE.UTF-8";
        LC_MONETARY       = "de_DE.UTF-8";
        LC_NAME           = "de_DE.UTF-8";
        LC_NUMERIC        = "de_DE.UTF-8";
        LC_PAPER          = "de_DE.UTF-8";
        LC_TELEPHONE      = "de_DE.UTF-8";
        LC_TIME           = "de_DE.UTF-8";
      };
    };

    hardware.bluetooth = {
      enable       = true;
      powerOnBoot  = false;
    };

    # Keep xdg-desktop-portal from activating the GTK backend under niri.
    # It times out during startup and blocks first app launches, including Ghostty.
    xdg.portal.config.niri = {
      default = lib.mkForce [ "gnome" ];
      "org.freedesktop.impl.portal.Access" = lib.mkForce [ "gnome" ];
      "org.freedesktop.impl.portal.Notification" = lib.mkForce [ "gnome" ];
      "org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ "none" ];
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };

    users.users.zack = {
      isNormalUser = true;
      description  = "zack";
      extraGroups  = [ "networkmanager" "wheel" "video" "docker" ];
      linger       = true;  # user services keep running without a login session
      shell        = pkgs.zsh;
    };

    services = {
      # Stay up on AC for remote work over Tailscale; still sleep on battery.
      logind.settings.Login = {
        HandleLidSwitch              = "suspend";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked        = "ignore";
      };
      openssh = {
        enable = true;
        settings = {
          PasswordAuthentication        = true;   # TODO: flip to false once iPhone public key is in users.users.zack.openssh.authorizedKeys.keys
          KbdInteractiveAuthentication  = false;
          PermitRootLogin               = "no";
          UseDns                        = false;
        };
      };
      libinput.touchpad.naturalScrolling = true;
      xserver = {
        enable = true;
        xkb = {
          layout  = config.keyboard.xkb.layout;
          variant = config.keyboard.xkb.variant;
        };
      };
      desktopManager.gnome.enable = true;  # provides xdg-desktop-portal-gnome
      pulseaudio.enable = false;
      pipewire = {
        enable            = true;
        alsa.enable       = true;
        alsa.support32Bit = true;
        pulse.enable      = true;
      };
    };

    console = {
      keyMap = config.keyboard.xkb.layout;
      font = "ter-v32n";
      packages = [ pkgs.terminus_font ];
      earlySetup = true;
    };

    security = {
      rtkit.enable = true;
      sudo = {
        wheelNeedsPassword = true;
        extraConfig = "Defaults pwfeedback";
      };
    };

    virtualisation = {
      docker.enable = true;
      podman.enable = true;
    };

    systemd.settings.Manager.DefaultTimeoutStopSec = "5s";

    # Must be system-level: registers zsh in /etc/shells for the login shell.
    # Plugins and config stay in the home-manager zsh module.
    programs.zsh.enable = true;

    # keep by count, not age: rebuilds are irregular, so an age window can
    # leave only 1–2 generations. nix-collect-garbage has no "keep N", so
    # trim the system profile first, then collect unreferenced paths.
    #
    # TODO: switch to nh clean, as the droplets already do
    # (hosts/digital-ocean/common/configuration.nix). nh also trims user
    # profiles and removes stale gcroots (`result` links, old direnv/devenv
    # shells), which this setup never collects. Recommended replacement:
    #
    #   programs.nh.clean = {
    #     enable    = true;
    #     dates     = "weekly";
    #     extraArgs = "--keep 20 --keep-since 7d --keep-one";  # --keep-one: keep current dev shells
    #   };
    #
    # and remove nix.gc + the nix-gc preStart below (NixOS refuses both).
    # Check first: nh clean all --dry --keep 20 --keep-since 7d --keep-one
    nix.gc = {
      automatic = true;
      dates     = "weekly";
    };
    systemd.services.nix-gc.preStart = ''
      ${config.nix.package}/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +20
    '';

    nixpkgs.config.allowUnfree = true;

    system.stateVersion = "25.11";
  };
}

{ self, ... }: {

  # Shared by every DigitalOcean droplet. A host imports this plus
  # digital-ocean-hardware and adds its hostName and web-apps.instances.

  flake.nixosModules.digital-ocean-configuration = { pkgs, ... }:
    let
      # passphrase-protected key (~/.ssh/id_ed25519_protected);
      zack = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKlLfWRAlcZVZ6yUUTog3nC19/AoELCWBI0WjQeQynJC";
      # CI's key, no passphrase (GitHub's production environment: PROVISION_SSH_KEY; DigitalOcean: ci-provision):
      # the provision workflow logs in as deploy with it to check a new host. deploy has sudo: treat it as root.
      ci = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL1vomCFT8jjA1QOOgBNngtF5X06fGnrqZ31GdbcNxmD ci-provision";
      # The app repositories' release key, no passphrase (~/.ssh/id_ed25519_release; stoating-around's production
      # environment: RELEASE_SSH_KEY): logs in as release, which may only write the releases and restart app services.
      release = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDy6cT/qeHeS8gUu2vn8SRohjB8x9nAZxmfv8Aw92CZF ci-release";
    in {
      imports = [
        self.nixosModules.secrets
        self.nixosModules.web-apps
        self.nixosModules.home-vps-admin
      ];

      secrets.programs.sops.enable = true;

      web-apps.releaseKeys = [ release ];

      # DO has no DHCP on the public interface; each host sets its static
      # address in its own configuration.nix.
      networking = {
        useDHCP     = false;
        # DO's resolvers first, Quad9 as fallback if they are unavailable.
        nameservers = [ "67.207.67.2" "67.207.67.3" "9.9.9.9" ];
        firewall = {
          enable          = true;
          allowedTCPPorts = [ 22 80 443 ];
        };
      };

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication       = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin              = "no";
        };
      };

      # admin: interactive.  deploy: deploy-rs target (root via sudo).
      users.users = {
        admin = {
          isNormalUser = true;
          extraGroups  = [ "wheel" ];
          shell        = pkgs.zsh;
          openssh.authorizedKeys.keys = [ zack ];
        };
        deploy = {
          isNormalUser = true;
          extraGroups  = [ "wheel" ];
          openssh.authorizedKeys.keys = [ zack ci ];
        };
      };
      security.sudo.wheelNeedsPassword = false;
      programs.zsh.enable = true;
      home-manager.users.admin.home.stateVersion = "25.11";

      nix = {
        settings = {
          experimental-features = [ "nix-command" "flakes" ];
          trusted-users         = [ "root" "deploy" ];
        };
        optimise.automatic = true;
      };

      # Don't pin a nixpkgs source copy (~200 MB) into the system for the
      # registry / NIX_PATH; `nix shell nixpkgs#…` on the box fetches instead.
      nixpkgs.flake = {
        setFlakeRegistry = false;
        setNixPath       = false;
      };

      # keep by count, not age: the last 5 generations of every profile stay
      # as rollback targets, whatever their age. (nh clean replaces nix.gc;
      # NixOS refuses both.)
      programs.nh.clean = {
        enable    = true;
        dates     = "weekly";
        extraArgs = "--keep 5";
      };
      boot.loader.grub.configurationLimit = 5;

      services.nginx = {
        enable                   = true;
        recommendedGzipSettings  = true;
        recommendedOptimisation  = true;
        recommendedProxySettings = true;
        recommendedTlsSettings   = true;
        # Requests for unknown hosts (e.g. the bare IP) get dropped.
        virtualHosts."_" = {
          default   = true;
          rejectSSL = true;
          locations."/".return = "444";
        };
      };

      security.acme = {
        acceptTerms    = true;
        defaults.email = "zack.slade@gmail.com";
      };

      zramSwap.enable = true;
      services.journald.settings.Journal.SystemMaxUse = "500M";
      time.timeZone       = "UTC";
      i18n.defaultLocale  = "en_US.UTF-8";
      system.stateVersion = "25.11";
    };

}

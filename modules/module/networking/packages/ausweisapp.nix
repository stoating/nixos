{ ... }: {
  flake.nixosModules.ausweisapp = { lib, config, ... }: {
    # System-level so it can open UDP 24727 for "Smartphone as Card Reader".
    config = lib.mkIf config.networking.programs.ausweisapp.enable {
      programs.ausweisapp = {
        enable = true;
        openFirewall = true;
      };
    };
  };
}

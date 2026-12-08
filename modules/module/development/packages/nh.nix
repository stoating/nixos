{ ... }: {
  flake.homeModules.nh = { lib, config, ... }: {
    programs.nh = lib.mkIf config.development.programs.nh.enable {
      enable = true;
      # Generation cleanup stays in the host's nix.gc: pruning the system
      # profile needs root, which a home-manager user service doesn't have.
    };
  };
}

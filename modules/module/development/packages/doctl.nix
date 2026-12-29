{ ... }: {
  flake.homeModules.doctl = { lib, config, pkgs, ... }: {
    home.packages = lib.mkIf config.development.programs.doctl.enable [
      pkgs.doctl
    ];
  };
}

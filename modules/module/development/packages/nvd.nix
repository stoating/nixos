{ ... }: {
  flake.homeModules.nvd = { pkgs, lib, config, ... }: {
    home.packages = lib.mkIf config.development.programs.nvd.enable [ pkgs.nvd ];
  };
}

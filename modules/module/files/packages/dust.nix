{ ... }: {
  flake.homeModules.dust = { pkgs, lib, config, ... }: {
    home.packages = lib.mkIf config.files.programs.dust.enable [ pkgs.dust ];
  };
}

{ ... }: {
  flake.homeModules.eza = { lib, config, ... }: {
    programs.eza = lib.mkIf config.files.programs.eza.enable {
      enable = true;
      enableZshIntegration = true;  # ls/ll/la/lt aliases
      git   = true;
      icons = "auto";
    };
  };
}

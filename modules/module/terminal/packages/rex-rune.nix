{ inputs, ... }: {
  flake.homeModules.rex-rune = { pkgs, lib, config, ... }: {
    home.packages = lib.mkIf config.terminal.programs.rex-rune.enable [
      inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.rex-rune
    ];
  };
}

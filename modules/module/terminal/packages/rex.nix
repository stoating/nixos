{ inputs, ... }: {
  flake.homeModules.rex = { lib, config, ... }: {
    imports = [ inputs.rex.homeManagerModules.default ];

    config = lib.mkIf config.terminal.programs.rex.enable {
      programs.rex.enable  = true;
      # Personal server as a systemd user service (socket in $XDG_RUNTIME_DIR/rex).
      services.rex.enable  = true;
    };
  };
}

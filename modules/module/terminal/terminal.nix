{ self, ... }: {
  flake.homeModules.terminal = { lib, ... }: {
    imports = [
      self.homeModules.tmux
      self.homeModules.ghostty
      self.homeModules.rex
      self.homeModules.rex-rune
    ];

    options.terminal.programs = {
      tmux.enable    = lib.mkEnableOption "tmux";
      ghostty.enable  = lib.mkEnableOption "Ghostty";
      rex.enable      = lib.mkEnableOption "Rex server + CLI";
      rex-rune.enable = lib.mkEnableOption "Rex Rune (Linux GUI client for Rex)";
    };
  };
}

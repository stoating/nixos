{ self, ... }: {
  flake.homeModules.theming = { ... }: {
    imports = [
      self.homeModules.theming-gtk
      self.homeModules.theming-cursor
      self.homeModules.theming-bat
    ];
  };
}

{ self, ... }: {
  flake.homeModules.zacks-cursor = { ... }: {
    theming.cursor = self.lib.theme.cursor;
  };
}

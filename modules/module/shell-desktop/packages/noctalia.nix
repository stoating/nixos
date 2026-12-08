{ ... }: {
  flake.nixosModules.noctalia = { ... }: {
    home-manager.users.zack.programs.noctalia.enable = true;
  };
}

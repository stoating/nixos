{ ... }: {
  flake.nixosModules.zacks-nas = { ... }: {
    nas = {
      enable        = true;
      user          = "zack";
      uid           = 1000;
      gid           = 100;
      host          = "DS220j.local";
      share         = "homes";
      synologyDrive = true;
    };
  };
}

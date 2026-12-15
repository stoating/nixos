{ self, ... }: {
  flake.nixosModules.networking = { lib, ... }: {
    imports = [
      self.nixosModules.ausweisapp
      self.nixosModules.tailscale
    ];

    options.networking.programs = {
      ausweisapp.enable = lib.mkEnableOption "AusweisApp (German eID)";
      tailscale.enable  = lib.mkEnableOption "tailscale";
    };
  };
}

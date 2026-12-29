{ self, ... }: {
  flake.nixosModules.secrets = { lib, ... }: {
    imports = [
      self.nixosModules.sops
    ];

    options.secrets.programs = {
      sops.enable = lib.mkEnableOption "sops-nix (secrets decrypted with the host's SSH key)";
    };
  };
}

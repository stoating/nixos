{ inputs, ... }: {
  flake.nixosModules.sops = { lib, config, ... }: {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    # Secrets live in secrets/<host>.yaml, encrypted to the recipients in
    # .sops.yaml. A host sets sops.defaultSopsFile once it has secrets.
    # Secrets are edited on a workstation (`, sops secrets/<host>.yaml`);
    # the host only decrypts them, so it needs no sops CLI.
    config = lib.mkIf config.secrets.programs.sops.enable {
      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };
  };
}

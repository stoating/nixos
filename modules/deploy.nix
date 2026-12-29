{ self, inputs, lib, ... }: {

  # deploy-rs: hosts add `flake.deploy.nodes.<name>`; `nix flake check`
  # validates every node.

  options.flake.deploy.nodes = lib.mkOption {
    type    = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };

  config.perSystem = { system, ... }: {
    checks = inputs.deploy-rs.lib.${system}.deployChecks self.deploy;
  };

}

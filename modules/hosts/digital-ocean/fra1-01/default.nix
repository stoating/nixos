{ self, inputs, ... }: {

  flake.nixosConfigurations.fra1-01 = inputs.nixpkgs.lib.nixosSystem {
    system  = "x86_64-linux";
    modules = [ self.nixosModules.fra1-01-configuration ];
  };

  flake.deploy.nodes.fra1-01 = {
    hostname = "fra1-01.stoating.com";
    sshUser  = "deploy";
    profiles.system = {
      user = "root";
      path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos
        self.nixosConfigurations.fra1-01;
    };
  };

}

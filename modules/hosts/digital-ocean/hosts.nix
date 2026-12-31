{ self, inputs, lib, ... }:

# Every DigitalOcean droplet, from hosts.json: its nixosConfiguration and its
# deploy-rs node. hosts.json holds only data (written by hand or by the
# nixos-provision flow, never generated Nix):
#
#   "<name>": { "domain": "stoating.com", "address": "...", "prefixLength": 20, "gateway": "..." }
#
# The address, prefix and gateway come from the DO API (fb digitalocean
# droplet ipv4 <id>): DO has no DHCP, so each droplet's address is static.
# A host's own choices (which web-apps it runs) go in the optional module
# nixosModules.<name>-configuration, in its folder.

let
  hosts = builtins.fromJSON (builtins.readFile ./hosts.json);

  network = name: host: {
    networking = {
      hostName = name;
      interfaces.eth0.ipv4.addresses = [{ inherit (host) address prefixLength; }];
      defaultGateway = { address = host.gateway; interface = "eth0"; };
    };
  };

  own = name: lib.optional (self.nixosModules ? "${name}-configuration") self.nixosModules."${name}-configuration";
in {

  flake.nixosConfigurations = lib.mapAttrs (name: host:
    inputs.nixpkgs.lib.nixosSystem {
      system  = "x86_64-linux";
      modules = [
        self.nixosModules.digital-ocean-hardware
        self.nixosModules.digital-ocean-configuration
        (network name host)
      ] ++ own name;
    }) hosts;

  flake.deploy.nodes = lib.mapAttrs (name: host: {
    hostname = "${name}.${host.domain}";
    sshUser  = "deploy";
    profiles.system = {
      user = "root";
      path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos
        self.nixosConfigurations.${name};
    };
  }) hosts;

}

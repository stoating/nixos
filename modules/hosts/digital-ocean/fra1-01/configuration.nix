{ self, ... }: {

  # DigitalOcean droplet in FRA1: stoating.com and zacharyrslade.com.
  # Domains are the staging names until each site's cutover.

  flake.nixosModules.fra1-01-configuration = { ... }: {
    imports = [
      self.nixosModules.digital-ocean-hardware
      self.nixosModules.digital-ocean-configuration
    ];

    # Static, from the DO API (`doctl compute droplet get fra1-01 -o json`).
    # The address is public anyway: fra1-01.stoating.com resolves to it.
    networking = {
      hostName = "fra1-01";
      interfaces.eth0.ipv4.addresses = [{ address = "164.92.237.226"; prefixLength = 20; }];
      defaultGateway = { address = "164.92.224.1"; interface = "eth0"; };
    };

    web-apps.instances = {
      stoating = {
        kind   = "jar";
        domain = "staging.stoating.com";
        port   = 3010;
        heapMb = 384; # 1 GB droplet: JVM ~650 MB RSS total, rest for nginx + system
      };
      zacharyrslade = {
        kind   = "static";
        domain = "staging.zacharyrslade.com";
      };
    };
  };

}

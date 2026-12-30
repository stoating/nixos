{ self, ... }: {

  # DigitalOcean droplet in FRA1: stoating.com and zacharyrslade.com.
  # Domains are the staging names until each site's cutover.

  flake.nixosModules.fra1-01-configuration = { ... }: {
    imports = [
      self.nixosModules.digital-ocean-hardware
      self.nixosModules.digital-ocean-configuration
    ];

    networking.hostName = "fra1-01";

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

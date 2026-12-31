{ ... }: {

  # DigitalOcean droplet in FRA1: stoating.com and zacharyrslade.com.
  # Domains are the staging names until each site's cutover. Its address
  # and deploy node come from ../hosts.json (../hosts.nix).

  flake.nixosModules.fra1-01-configuration = { ... }: {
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

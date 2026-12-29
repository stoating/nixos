{ inputs, ... }: {

  # Hardware for every DigitalOcean droplet: the DO virtualisation module and
  # a BIOS-boot disk layout on /dev/vda. disko generates fileSystems and is
  # what nixos-anywhere partitions with on install.

  flake.nixosModules.digital-ocean-hardware = { lib, modulesPath, ... }: {
    imports = [
      (modulesPath + "/virtualisation/digital-ocean-config.nix")
      inputs.disko.nixosModules.disko
    ];

    # Flake-managed: never rebuild from droplet user data, never take root
    # keys from DO metadata.
    virtualisation.digitalOcean = {
      rebuildFromUserData = false;
      setSshKeys          = false;
    };

    disko.devices.disk.main = {
      device = "/dev/vda";
      type   = "disk";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            size = "1M";
            type = "EF02"; # BIOS boot partition for GRUB
          };
          root = {
            size = "100%";
            content = {
              type       = "filesystem";
              format     = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };

    # The DO module and disko's BIOS-boot partition both add /dev/vda.
    boot.loader.grub.devices = lib.mkForce [ "/dev/vda" ];
  };

}

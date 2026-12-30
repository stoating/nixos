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
            # By path, not by-partlabel: in the nixos-anywhere installer the
            # by-partlabel link appears only after disko's udev settle, so
            # mkfs fails. A droplet has exactly one disk, so vda2 is stable.
            device = "/dev/vda2";
            size   = "100%";
            content = {
              type       = "filesystem";
              format     = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };

    # DO has no DHCP on the public interface; each host sets its static
    # address (see the host's configuration.nix). eth0 = public, eth1 = VPC.
    networking = {
      useDHCP                      = false;
      usePredictableInterfaceNames = false;
      nameservers                  = [ "67.207.67.2" "67.207.67.3" ]; # DO resolvers
    };

    # The DO module and disko's BIOS-boot partition both add /dev/vda.
    boot.loader.grub.devices = lib.mkForce [ "/dev/vda" ];
  };

}

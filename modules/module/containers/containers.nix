{ self, ... }: {
  flake.homeModules.containers = { lib, ... }: {
    imports = [
      self.homeModules.podman-desktop
    ];

    options.containers.programs = {
      podman-desktop.enable = lib.mkEnableOption "Podman Desktop";
    };
  };
}

{
  description = "nixos config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Rex terminal multiplexer (Superlogical): server + CLI, prebuilt binary
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Unofficial Linux GUI client for Rex. Keeps its own nixpkgs pin so
    # rex-rune.cachix.org hits; following ours would force a Rust source build.
    rex-rune.url = "github:shuv1337/rex-rune";

    # Servers: declarative disks (nixos-anywhere installs), secrets, remote deploys
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop.url = "github:k3d3/claude-desktop-linux-flake";
    nixos-management-skill.url = "github:michalzubkowicz/nixos-management-skill";
    nixos-management-skill.flake = false;

    # To pin VSCode: replace with url = "github:nixos/nixpkgs/<commit>";
    vscode.follows = "nixpkgs";
  };

  # import modules/ automatically
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; }
      (inputs.import-tree ./modules);
}

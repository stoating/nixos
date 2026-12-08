{ ... }: {
  flake.homeModules.zacks-nh = { config, ... }: {
    # Lets `nh os switch` run with no arguments. The #framework suffix is
    # needed because nh otherwise picks the config by hostname, which is "fw".
    programs.nh.osFlake = "${config.home.homeDirectory}/nixos#framework";
  };
}

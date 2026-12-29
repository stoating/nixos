{ ... }: {
  flake.homeModules.zacks-ssh = { ... }: {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        "*" = {
          AddKeysToAgent = "yes";
          ServerAliveInterval = 60;
        };
        # Each host is offered only its own key (IdentitiesOnly).
        "github.com" = {
          User           = "git";
          IdentityFile   = "~/.ssh/id_ed25519";
          IdentitiesOnly = "yes";
        };
        # Passphrase-protected key, unlocked once per session by the agent.
        "fra1-01 fra1-01.stoating.com" = {
          HostName       = "fra1-01.stoating.com";
          User           = "admin";
          IdentityFile   = "~/.ssh/id_ed25519_protected";
          IdentitiesOnly = "yes";
        };
      };
    };
  };
}

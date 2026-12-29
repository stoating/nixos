{ self, inputs, ... }: {

  flake.nixosModules.home-zack = { ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.compositor
      self.nixosModules.shell-desktop
      self.nixosModules.networking
      self.nixosModules.zacks-niri
      self.nixosModules.zacks-monitors
      self.nixosModules.zacks-keyboard
      self.nixosModules.zacks-printer
      self.nixosModules.zacks-nas
      self.nixosModules.zacks-iphone
    ];

    # User chooses compositor
    compositor.type = "niri";

    # User chooses desktop shell
    shell-desktop.type = "noctalia";

    # System-level networking services
    networking.programs.tailscale.enable  = true;
    networking.programs.ausweisapp.enable = true;

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;

      # Apps rewriting HM-owned files (e.g. Chrome claiming default browser)
      # replace its symlinks with plain files and abort activation.
      backupFileExtension = "hm-bak";
      users.zack = {
        imports = [
          self.homeModules.ai
          self.homeModules.backup
          self.homeModules.browser
          self.homeModules.containers
          self.homeModules.data
          self.homeModules.database
          self.homeModules.development
          self.homeModules.editor
          self.homeModules.files
          self.homeModules.media
          self.homeModules.monitoring
          self.homeModules.passwords
          self.homeModules.productivity
          self.homeModules.shell-cli
          self.homeModules.shell-tools
          self.homeModules.terminal
          self.homeModules.theming
          self.homeModules.zacks-chromium
          self.homeModules.zacks-cursor
          self.homeModules.zacks-mimeapps
          self.homeModules.zacks-noctalia
          self.homeModules.zacks-restic
          self.homeModules.zacks-vscode
          self.homeModules.zacks-xdg
          self.homeModules.zacks-fzf
          self.homeModules.zacks-zsh
          self.homeModules.zacks-ssh
          self.homeModules.zacks-nh
        ];

        backup.programs.restic.enable = true;

        ai.programs = {
          claude-code.enable    = true;
          claude-desktop.enable = true;
          codex.enable          = true;
          whisper-cpp.enable    = true;
        };

        browser.programs = {
          chrome.enable   = true;
          chromium.enable = true;
          firefox.enable  = true;
        };

        containers.programs = {
          podman-desktop.enable = true;
        };

        development.programs = {
          git.enable     = true;
          gh.enable      = true;
          doctl.enable   = true;
          lazygit.enable = true;
          direnv.enable  = true;
          devenv.enable  = true;
          delta.enable   = true;
          nvd.enable     = true;
          nh.enable      = true;
        };

        development.languages = {
          python.enable  = true;
          clojure.enable = true;
          nodejs.enable  = true;
          jdk.enable     = true;
        };

        development."language-tools" = {
          uv.enable          = true;
          "clj-kondo".enable = true;
        };

        editor.programs = {
          vscode.enable = true;
          vim.enable    = true;
          neovim.enable = true;
          emacs.enable  = true;
        };

        passwords.programs = {
          keepassxc.enable = true;
        };

        productivity.programs = {
          libreoffice.enable = true;
          onlyoffice.enable  = true;
          wpsoffice.enable   = true;
        };

        data.programs = {
          jq.enable = true;
          yq.enable = true;
        };

        database.programs = {
          nix-index.enable = true;
        };

        files.programs = {
          fd.enable      = true;
          ripgrep.enable = true;
          eza.enable     = true;
          dust.enable    = true;
          yazi.enable    = true;
          mc.enable      = true;
        };

        monitoring.programs = {
          btop.enable      = true;
          bandwhich.enable = true;
          gping.enable     = true;
          fastfetch.enable = true;
        };

        shell-cli.programs = {
          zsh.enable     = true;
          fish.enable    = true;
          nushell.enable = true;
        };

        shell-tools.programs = {
          atuin.enable         = true;
          fzf.enable           = true;
          navi.enable          = true;
          starship.enable      = true;
          tldr.enable          = true;
          zoxide.enable        = true;
        };

        terminal.programs = {
          tmux.enable     = true;
          ghostty.enable  = true;
          rex.enable      = true;
          rex-rune.enable = true;
        };

        media.programs = {
          asciinema.enable    = true;
          auto-editor.enable  = true;
          discord.enable      = true;
          ffmpeg.enable       = true;
          kdenlive.enable     = true;
          mpv.enable          = true;
          obs-studio.enable   = true;
          pear-desktop.enable = true;
          rapid-photo-downloader.enable = true;
          grim.enable         = true;
          slurp.enable        = true;
          wl-clipboard.enable = true;
        };

        theming = {
          bat.enable = true;
          gtk.enable = true;
        };

        home.stateVersion = "25.11";
      };
    };
  };
}

{ self, ... }: {
  flake.homeModules.zacks-noctalia = { pkgs, ... }: {
    programs.noctalia.settings = {
      shell = {
        avatar_path = "/home/zack/pictures/profile/stoat.png";
        font_family = "Adwaita Sans";
      };

      accessibility.font_scale = 0.85;

      bar.default = {
        margin_ends       = 0;
        radius_top_left   = 0;
        radius_top_right  = 0;
      };

      location.address = "Stuttgart, DE";

      theme = {
        source  = "builtin";
        builtin = self.lib.theme.noctalia;
      };

      wallpaper = {
        directory    = "/home/zack/pictures/wallpapers";
        default.path = "/home/zack/pictures/wallpapers/wallpaper.jpg";
        automation = {
          enabled          = true;
          interval_seconds = 600;
        };
      };

      hooks.started = [ "${pkgs.brightnessctl}/bin/brightnessctl set 60%" ];
    };
  };
}

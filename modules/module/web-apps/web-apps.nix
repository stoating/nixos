{ ... }: {

  # Generic web apps on a server, one attribute per app:
  #
  #   web-apps.instances.<name> = { kind = "jar" | "static"; domain = "..."; ... };
  #
  # Release layout (filled by CI through the `release` user, never by Nix):
  #
  #   /var/lib/<name>/releases/<sha>/...      one dir per deployed release
  #   /var/lib/<name>/releases/current        symlink to the live release
  #   /var/lib/<name>/data                    app state (jar apps only)
  #
  # A jar app runs   releases/current/<name>.jar   as user <name>.
  # A static app is served from   releases/current/   by nginx.
  # Until CI ships a first release, `current` points at a placeholder page
  # (static) or the service stays down (jar).
  #
  # Clojure and every library ship inside the uberjar, so apps with different
  # Clojure versions never meet. What lives outside the jar comes from Nix,
  # per app: the JDK (`java`) and anything it shells out to (`runtimePackages`).

  flake.nixosModules.web-apps = { lib, config, pkgs, ... }:
    let
      cfg  = config.web-apps;
      jars = lib.filterAttrs (_: app: app.kind == "jar") cfg.instances;

      releases = name: "/var/lib/${name}/releases";
      current  = name: "${releases name}/current";

      comingSoon = app: pkgs.writeTextDir "index.html" ''
        <!doctype html>
        <meta charset="utf-8">
        <title>${app.domain}</title>
        <p>${app.domain} is coming soon.</p>
      '';

      instanceOptions = {
        options = {
          kind = lib.mkOption {
            type        = lib.types.enum [ "jar" "static" ];
            description = "A JVM uberjar behind nginx, or files served by nginx.";
          };
          domain = lib.mkOption {
            type        = lib.types.str;
            description = "Primary domain; gets an ACME certificate.";
          };
          aliases = lib.mkOption {
            type    = lib.types.listOf lib.types.str;
            default = [ ];
            example = [ "www.example.com" ];
          };
          port = lib.mkOption {
            type        = lib.types.nullOr lib.types.port;
            default     = null;
            description = "Local port the jar listens on (passed as PORT).";
          };
          heapMb = lib.mkOption {
            type    = lib.types.ints.positive;
            default = 512;
          };
          java = lib.mkOption {
            type    = lib.types.package;
            default = pkgs.jdk25_headless;
          };
          javaArgs = lib.mkOption {
            type    = lib.types.listOf lib.types.str;
            default = [ ];
          };
          runtimePackages = lib.mkOption {
            type        = lib.types.listOf lib.types.package;
            default     = [ ];
            example     = lib.literalExpression "[ pkgs.chromium ]";
            description = "Programs the app shells out to; put on the service's PATH.";
          };
          environment = lib.mkOption {
            type    = lib.types.attrsOf lib.types.str;
            default = { };
          };
          environmentFile = lib.mkOption {
            type        = lib.types.nullOr lib.types.path;
            default     = null;
            description = "Secrets as KEY=value lines, e.g. a sops-nix template path.";
          };
          websockets = lib.mkOption {
            type    = lib.types.bool;
            default = false;
          };
          sse = lib.mkOption {
            type        = lib.types.bool;
            default     = false;
            description = "Disable proxy buffering so server-sent events stream.";
          };
        };
      };

      vhost = name: app: {
        serverAliases = app.aliases;
        enableACME    = true;
        forceSSL      = true;
        extraConfig   = ''
          add_header Strict-Transport-Security "max-age=31536000" always;
          add_header X-Content-Type-Options "nosniff" always;
          add_header Referrer-Policy "strict-origin-when-cross-origin" always;
        '';
      } // (if app.kind == "static" then {
        root = current name;
        locations."/".tryFiles = "$uri $uri/ $uri.html =404";
      } else {
        locations."/" = {
          proxyPass       = "http://127.0.0.1:${toString app.port}";
          proxyWebsockets = app.websockets;
          extraConfig     = lib.optionalString app.sse ''
            proxy_buffering off;
            proxy_read_timeout 1h;
          '';
        };
      });

      service = name: app: {
        description = "${name} (${app.domain})";
        wantedBy    = [ "multi-user.target" ];
        after       = [ "network-online.target" ];
        wants       = [ "network-online.target" ];
        environment = { PORT = toString app.port; } // app.environment;
        path        = app.runtimePackages;
        unitConfig.ConditionPathExists = "${current name}/${name}.jar";
        serviceConfig = {
          User             = name;
          Group            = name;
          WorkingDirectory = "/var/lib/${name}/data";
          ExecStart        = lib.escapeShellArgs ([
            "${app.java}/bin/java"
            "-Xmx${toString app.heapMb}m"
          ] ++ app.javaArgs ++ [ "-jar" "${current name}/${name}.jar" ]);
          EnvironmentFile  = lib.mkIf (app.environmentFile != null) app.environmentFile;
          Restart          = "on-failure";
          RestartSec       = "5s";
          # hardening
          NoNewPrivileges  = true;
          PrivateTmp       = true;
          ProtectSystem    = "strict";
          ProtectHome      = true;
          ReadWritePaths   = [ "/var/lib/${name}/data" ];
        };
      };

    in {
      options.web-apps = {
        instances = lib.mkOption {
          type    = lib.types.attrsOf (lib.types.submodule instanceOptions);
          default = { };
        };
        releaseKeys = lib.mkOption {
          type        = lib.types.listOf lib.types.str;
          default     = [ ];
          description = "SSH public keys allowed to ship releases (CI).";
        };
      };

      config = lib.mkIf (cfg.instances != { }) {
        assertions = lib.mapAttrsToList (name: app: {
          assertion = app.kind != "jar" || app.port != null;
          message   = "web-apps.instances.${name}: a jar app needs a port.";
        }) cfg.instances;

        # CI ships releases as this user; it may only restart app services.
        users.users = lib.mapAttrs (name: _: {
          isSystemUser = true;
          group        = name;
        }) jars // {
          release = {
            isNormalUser = true;
            openssh.authorizedKeys.keys = cfg.releaseKeys;
          };
        };
        users.groups = lib.mapAttrs (_: _: { }) jars;

        systemd.tmpfiles.rules = lib.flatten (lib.mapAttrsToList (name: app: [
          "d /var/lib/${name} 0755 root root -"
          "d ${releases name} 0755 release users -"
        ] ++ lib.optionals (app.kind == "static") [
          "L ${current name} - - - - ${comingSoon app}"
        ] ++ lib.optionals (app.kind == "jar") [
          "d /var/lib/${name}/data 0750 ${name} ${name} -"
        ]) cfg.instances);

        systemd.services = lib.mapAttrs' (name: app:
          lib.nameValuePair "app-${name}" (service name app)) jars;

        security.sudo.extraRules = lib.mkIf (jars != { }) [{
          users    = [ "release" ];
          # sudo matches the path as typed: the store path, and the stable one a login's PATH finds (which changes
          # with no systemd update), so `sudo systemctl restart app-<name>.service` works from CI.
          commands = lib.concatLists (lib.mapAttrsToList (name: _:
            map (systemctl: {
              command = "${systemctl} restart app-${name}.service";
              options = [ "NOPASSWD" ];
            }) [ "${pkgs.systemd}/bin/systemctl" "/run/current-system/sw/bin/systemctl" ]) jars);
        }];

        services.nginx.virtualHosts = lib.mapAttrs' (name: app:
          lib.nameValuePair app.domain (vhost name app)) cfg.instances;
      };
    };

}

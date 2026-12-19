# NixOS module: the declarative twin of the .deb's hooks and
# linux/sota-connect.service. Names must match SotaDaemonIdentity.brandSlug
# (lib/core/desktop/sota_daemon_identity.dart) byte for byte: the app derives
# /run/sota-connect/kittend.sock and the socket group from it.
#
# Self-contained: no flake, no `self`. `package` defaults to ./package.nix next
# to this file, which fetches the .deb named in ./sources.nix. The flake imports
# this very file, and CI ships it in sota-connect-nix.tar.gz (ci/nix-bundle.sh).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.sota-connect;
  slug = "sota-connect";
in
{
  options.services.sota-connect = {
    enable = lib.mkEnableOption "Sota Connect VPN client and its KittenCore daemon";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "The sota-connect package (GUI + kittend).";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "alice" ];
      description = ''
        Users added to the `${slug}` group. Only members can drive the tunnel
        (they can also read the tunnel config). Log out and back in after
        the first activation.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # kittend refuses --socket-group for an unknown group, so it exists
    # before the unit starts (users.groups is applied at activation).
    users.groups.${slug} = { };
    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [ slug ];
    });

    environment.systemPackages = [ cfg.package ];

    systemd.services.${slug} = {
      description = "Sota Connect VPN daemon (KittenCore)";
      documentation = [ "https://sotavpn.net/" ];
      after = [ "network.target" ];
      wants = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      startLimitIntervalSec = 0;

      serviceConfig = {
        Type = "simple";
        # User unset (root): sing-tun opens /dev/net/tun, installs routes and
        # manages DNS. Group makes the primary group sota-connect, which
        # gives Runtime/StateDirectory below the right group.
        Group = slug;
        ExecStart = lib.concatStringsSep " " [
          "${cfg.package}/libexec/${slug}/kittend"
          "--state-dir /var/lib/${slug}"
          "--endpoint /run/${slug}/kittend.sock"
          "--socket-group ${slug}"
        ];

        RuntimeDirectory = slug;
        RuntimeDirectoryMode = "0750";
        StateDirectory = slug;
        StateDirectoryMode = "0710";

        Restart = "on-failure";
        RestartSec = 5;

        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        ReadWritePaths = [ "/var/lib/${slug}" ];
        # AF_NETLINK and CAP_SYS_PTRACE / CAP_DAC_READ_SEARCH are load-bearing
        # for per-app split (see linux/sota-connect.service).
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];
        CapabilityBoundingSet = [
          "CAP_NET_ADMIN"
          "CAP_NET_RAW"
          "CAP_NET_BIND_SERVICE"
          "CAP_CHOWN"
          "CAP_FOWNER"
          "CAP_SYS_PTRACE"
          "CAP_DAC_READ_SEARCH"
        ];
        SystemCallFilter = [ "~open_by_handle_at name_to_handle_at" ];

        StandardOutput = "journal";
        StandardError = "journal";
        SyslogIdentifier = "kittend";
      };
    };
  };
}

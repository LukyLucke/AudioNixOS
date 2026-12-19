{ pkgs, ... }:
let
  sota = pkgs.callPackage ../../pkgs/sota-connect.nix { };
in
{
  environment.systemPackages = [ sota ];

  # The GUI talks to the daemon through a socket owned by this group
  users.groups.sota-connect = { };
  users.users.uniarm.extraGroups = [ "sota-connect" ];

  systemd.services.sota-connect = {
    description = "Sota Connect VPN daemon (KittenCore)";
    after = [ "network.target" ];
    wants = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig.StartLimitIntervalSec = 0;
    path = [ pkgs.iproute2 pkgs.systemd ];
    serviceConfig = {
      Type = "simple";
      Group = "sota-connect";
      ExecStart = "${sota}/libexec/sota-connect/kittend --state-dir /var/lib/sota-connect --endpoint /run/sota-connect/kittend.sock --socket-group sota-connect";
      RuntimeDirectory = "sota-connect";
      RuntimeDirectoryMode = "0750";
      StateDirectory = "sota-connect";
      StateDirectoryMode = "0710";
      Restart = "on-failure";
      RestartSec = 5;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      ReadWritePaths = [ "/var/lib/sota-connect" ];
      RestrictAddressFamilies = [ "AF_UNIX" "AF_INET" "AF_INET6" "AF_NETLINK" ];
      CapabilityBoundingSet = [
        "CAP_NET_ADMIN" "CAP_NET_RAW" "CAP_NET_BIND_SERVICE" "CAP_CHOWN"
        "CAP_FOWNER" "CAP_SYS_PTRACE" "CAP_DAC_READ_SEARCH"
      ];
      SystemCallFilter = "~open_by_handle_at name_to_handle_at";
      SyslogIdentifier = "kittend";
    };
  };
}

{ pkgs, cluster, ... }:
{
  services.nomad = {
    enableDocker = true;
    dropPrivileges = false;
    extraPackages = [ pkgs.cni-plugins ];
    # HCL avoids ambiguity around JSON encoding of named host_volume blocks.
    extraSettingsPaths = [ (pkgs.writeText "nomad-volumes.hcl" ''
      client {
        host_volume "nix-store" {
          path = "/nix/store"
          read_only = true
        }
        host_volume "compute-data" {
          path = "/data"
          read_only = false
        }
      }
    '') ];
    settings = {
      bind_addr = cluster.clientAddress;
      server.enabled = false;
      client = {
        enabled = true;
        servers = [ "${cluster.serverAddress}:4647" ];
        node_pool = "default";
        node_class = "compute";
        cni_path = "${pkgs.cni-plugins}/bin";
        options."driver.allowlist" = "exec,docker";
        reserved = {
          memory = 4096;
        };
      };
      telemetry = {
        publish_allocation_metrics = true;
       	publish_node_metrics = true;
      };
    };
  };

  # Docker is used by the Nomad Docker driver. The local registry is plain
  # HTTP on the private LAN, so the daemon must explicitly trust it.
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      insecure-registries = [ "10.1.10.111:5000" ];
    };
  };

  services.dockerRegistry = {
    enable = true;
    listenAddress = "10.1.10.111";
    port = 5000;
    storagePath = "/data/registry";
    openFirewall = true;
    enableDelete = true;
  };

  users.users.docker-registry.extraGroups = [ "compute" ];

  users.groups.compute.gid = 2000;
  users.users.compute = {
    openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDiTUrfaLhqJw7FQuaChPlaf2bxeWet1m9IS6uZW1m0T openpgp:0xC1672829" ];
    isNormalUser = true;
    uid = 2000;
    group = "compute";
    createHome = false;
    hashedPassword = "!";
  };

  # If /data is a separate filesystem, configure that mount in the host module.
  systemd.tmpfiles.rules = [
    "d /data 2770 compute compute - -"
    "d /data/registry 0750 docker-registry compute - -"
  ];
  systemd.services.nomad.unitConfig.RequiresMountsFor = [ "/data" ];
  systemd.services.nomad.after = [ "systemd-tmpfiles-setup.service" ];
  systemd.services.nomad.serviceConfig.Delegate = true;
  services.qemuGuest.enable = true;
  environment.variables.NOMAD_ADDR = "http://${cluster.clientAddress}:4646";
}

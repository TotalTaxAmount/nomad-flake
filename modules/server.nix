{ cluster, ... }:
{
  services.nomad = {
    enableDocker = false;
    dropPrivileges = true;
    settings = {
      bind_addr = cluster.serverAddress;
      server = {
        enabled = true;
        bootstrap_expect = 1;
      };
      client.enabled = false;
      ui.enabled = true;
    };
  };

  environment.variables.NOMAD_ADDR = "http://${cluster.serverAddress}:4646";

  # RPC for the client. HTTP API stays behind the firewall; use SSH forwarding.
  networking.firewall.allowedTCPPorts = [ 4646 4647 ];
}

{ modulesPath, ... }:
{
  imports = [ (modulesPath + "/virtualisation/proxmox-lxc.nix") ];
  proxmoxLXC = {
    privileged = false;
    manageNetwork = false;
    manageHostName = true;
  };
  system.stateVersion = "26.11";
  # REQUIRED: add your real SSH public key before building the template.
  users.users.root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDiTUrfaLhqJw7FQuaChPlaf2bxeWet1m9IS6uZW1m0T openpgp:0xC1672829" ];
  services.openssh.settings = {
    PermitRootLogin = "prohibit-password";
    PasswordAuthentication = false;
  };
}

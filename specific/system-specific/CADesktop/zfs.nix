{ user, ... }:
{
  security.pam.zfs = {
    enable = true;
    homes = "zroot/home";
  };

  # User services need the encrypted home that PAM mounts at login.
  users.users.${user}.linger = false;

  boot.zfs = {
    forceImportRoot = false;
    requestEncryptionCredentials = false;
  };

  networking.hostId = "820df795";
}

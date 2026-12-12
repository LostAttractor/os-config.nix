_: {
  boot.supportedFilesystems = [
    "nfs"
    "cifs"
  ];
  boot.kernelModules = [
    "ntfs3"
  ];

  services.udev.extraRules = ''
    SUBSYSTEM=="block", SUBSYSTEMS=="usb", ENV{ID_FS_USAGE}=="filesystem", ENV{UDISKS_MOUNT_OPTIONS_DEFAULTS}="sync"
  '';
}

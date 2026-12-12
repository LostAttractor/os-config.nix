_: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../general/amd/virtualisation.nix
    ../../general/amdgpu/rocm.nix
  ];

  services.lact.enable = true;

  # Keep concurrent jobs; the slice enforces their shared CPU budget.
  nix.settings.cores = 30;
}

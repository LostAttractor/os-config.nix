_: {
  boot.zswap.enable = true;

  # Avoid decompressing extra zswap pages on each swap-in fault.
  boot.kernel.sysctl."vm.page-cluster" = 0;
}

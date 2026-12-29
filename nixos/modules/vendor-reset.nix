{ config, ... }:

let
  kernel = config.boot.kernelPackages.kernel;
  kbuild = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";

  # nixpkgs 26.11 signs kernel modules with kmodigest and aggregateModules
  # expects a `<module>.ko.cer` next to each external module. The upstream
  # vendor-reset package installs the .ko by hand, so no certificate is
  # produced. Use kbuild's modules_install instead, which signs the module
  # and writes the certificate (same approach as nixpkgs' broadcom-sta).
  vendor-reset = config.boot.kernelPackages.vendor-reset.overrideAttrs (old: {
    installFlags = [
      "-C"
      kbuild
      "M=$(PWD)"
      "INSTALL_MOD_PATH=${placeholder "out"}"
      "INSTALL_MOD_DIR=kernel/drivers/misc"
      "DEPMOD=true"
    ];
    installTargets = [ "modules_install" ];
    installPhase = null;
  });
in
{
  boot.initrd.kernelModules = [
    "vendor-reset"
  ];
  boot.extraModulePackages = [
    vendor-reset
  ];
}

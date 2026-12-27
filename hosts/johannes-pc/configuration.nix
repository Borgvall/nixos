{ ... }:

{
  imports = [
      ./hardware-configuration.nix
      ./btrfs-filesystems.nix
      ./haskell-backup.nix
      ./live-usb-mounts.nix
  ];

  networking.hostName = "johannes-pc";

  hardware.cpu.amd.updateMicrocode = true;

  system.stateVersion = "25.11";

  hostSpecifics.interfaceNames = {
    wlan = "wlo1";
    eth = "enp34s0";
  };

  hostSpecifics.extraFeatures = {
    localai = false;
    gaming = true;
    virtualization = true;
  };

  hostSpecifics.extraPrograms = {
    agenticDevelopment = true;
  };
}

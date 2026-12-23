{ ... }:
{
  fileSystems."/live-usb-root" =
    { device = "/dev/disk/by-uuid/d53ae8be-9807-422a-b33d-2d26ed1b62ab";
      fsType = "btrfs";
      options = [ "compress=zstd" "noatime" "ssd_spread" "noauto" ];
    };
  systemd.tmpfiles.rules = [
    "d /live-usb-root 0755 root root -"
  ];

  fileSystems."/live-usb-root/boot" =
    { device = "/dev/disk/by-uuid/04A5-C402";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" "noauto" ];
    };
}

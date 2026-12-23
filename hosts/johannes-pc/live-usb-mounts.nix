{ ... }:
{
  fileSystems."/live-usb-root" =
    { device = "/dev/disk/by-uuid/d231af2d-b496-460f-855a-ab95770d0714";
      fsType = "btrfs";
      options = [ "compress=zstd" "noatime" "ssd_spread" "noauto" ];
    };
  systemd.tmpfiles.rules = [
    "d /live-usb-root 0755 root root -"
  ];

  fileSystems."/live-usb-root/boot" =
    { device = "/dev/disk/by-uuid/C921-39F3";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" "noauto" ];
    };
}

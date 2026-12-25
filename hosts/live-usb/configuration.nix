{ pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  fileSystems."/" = {
    options = [ "compress=zstd" "noatime" "ssd_spread" ];
  };

  boot.loader.efi.canTouchEfiVariables = lib.mkForce false;
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub = {
    enable = true;
    device = "/dev/disk/by-id/usb-SanDisk_Ultra_4C530001241118103473-0:0";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  networking.hostName = "live-usb";

  system.stateVersion = "26.11";

  # Fish needs implicitly SSE4.1, so use bash for maximum compatibility:
  users.users.johannes.shell = lib.mkForce pkgs.bash;

  hostSpecifics.preferVulkan = false;

  hostSpecifics.extraPrograms = {
    internet = false;
    development = true;
    agenticDevelopment = false;
  };

  hostSpecifics.extraFeatures = {
    multimedia = false;
    officejet = false;
  };

  programs.evolution.enable = false;

  environment.systemPackages = with pkgs; [
    gparted
  ];
}

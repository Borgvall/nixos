{
  pkgs,
  config,
  lib,
  ...
}:

let
  protons = with pkgs; [
    proton-ge-bin
    dwproton-bin
  ];
in
lib.mkIf config.hostSpecifics.extraFeatures.gaming {
  boot.kernelModules = [ "ntsync" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = protons;
    #remotePlay.openFirewall = true; # Optional: Für Steam Remote Play
    #dedicatedServer.openFirewall = true; # Optional: Für Source Dedicated Server
  };

  # Link the Proton nix store paths to the user directory.
  # This is needed for using nixpkgs' protons with Heroic and others.
  #
  # Discussion: https://discourse.nixos.org/t/using-proton-ge-bin-package-outside-of-steam/77598/2
  systemd.user.tmpfiles = {
    enable = true; # Let this fail, if someone changes the default.
    rules =
      let
        steaminstalldir = "%h/.local/share/Steam";
        compatdir = "${steaminstalldir}/compatibilitytools.d";
        steamdir = "%h/.steam";
      in
      [
        "d ${compatdir} - - - - -"

        # When Steam gets started for the first time, it creates a directory with
        # symlinks to the install directory (among other things). Third party
        # tools are using these to find Proton versions.
        "d ${steamdir} - - - - -"
        "L ${steamdir}/root - - - - ${steaminstalldir}"
        "L ${steamdir}/steam - - - - ${steaminstalldir}"
      ]
      ++ map (
        proton:
        let
          link = "${compatdir}/${proton.pname}";
          target = proton.steamcompattool.outPath;
        in
        "L+ ${link} - - - - ${target}"
      ) protons;
  };

  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  environment.sessionVariables = {
    MANGOHUD = 1;
  };

  environment.systemPackages = with pkgs; [
    heroic
    mangohud
    winetricks
    wineWow64Packages.staging

    theforceengine

    ut1999
    ut2004
  ];

  # Keep the Unreal Tournament ISOs in the Nix-store to avoid redownloading them.
  system.extraDependencies = [pkgs.ut2004Packages.image.src] ++ pkgs.ut1999.isos;
}

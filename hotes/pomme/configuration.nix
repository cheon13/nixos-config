# configuration.nix pour pomme

{ config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    #/home/cheon/.dotfiles/hotes/pomme/hardware-configuration.nix
    ./hardware-configuration.nix
    ./kanata.nix
    ../../modules/nixos
    ../../modules/nixos/gnome.nix
    ../../modules/nixos/syncthing.nix
    ../../modules/nixos/calendrier.nix
    ../../modules/nixos/courriel.nix
    ../../modules/nixos/imprimante-hp-athena.nix
  ];
  
   # Créer l'entrée de session pour GDM
  services.displayManager.sessionPackages = [
    (pkgs.writeTextFile rec {
      name = "dwl-session";
      destination = "/share/wayland-sessions/dwl.desktop";
      text = ''
        [Desktop Entry]
        Name=DWL
        Comment=dwm pour Wayland
        Exec=/home/cheon/.config/dwl/startdwl
        Type=Application
      '';
      
      # IMPORTANT : déclarer la session fournie
      passthru.providedSessions = [ "dwl" ];
    })
  ]; 

 # services.displayManager.defaultSession = "river";

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # load broadcom wireless driver and front camera du macbook air 2014
  boot.kernelModules = [ "wl" "facetimehd" ];
  boot.extraModulePackages = with config.boot.kernelPackages; [ broadcom_sta facetimehd ];
  
  # blacklist similar modules to avoid collision
  boot.blacklistedKernelModules = [ "b43" "bcma" ];
  
  # Le nom du paquet inclut la version du noyau : on la dérive de
  # boot.kernelPackages pour ne plus avoir à l'éditer à chaque mise à jour
  # du noyau (sinon l'évaluation échoue avec « marked as insecure »).
  nixpkgs.config.permittedInsecurePackages = [
    "broadcom-sta-6.30.223.271-59-${config.boot.kernelPackages.kernel.version}"
  ];
  # Extraire et installer le firmware nécessaire pour la caméra du macbook air 2014
  hardware.facetimehd.enable = true;

  networking.hostName = "pomme"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # pour permettre les imprimantes autodécouvertes (IPP Everywhere)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Installation de gnugp avec une configuration de base
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    #pinentryPackage = pkgs.pinentry-curses;
    enableSSHSupport = true;
  };

  environment.systemPackages = with pkgs; [
    # compilation de slstatus propre à pomme
    (slstatus.overrideAttrs (oldAttrs: rec {
      src = ./slstatus;
    }))
  ];

  system.stateVersion = "25.11"; 

}

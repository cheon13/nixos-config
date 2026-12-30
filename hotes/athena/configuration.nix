# configuration.nix pour athena
#
# Minisforum AI X1 Pro-370 (AMD Ryzen AI 9 HX 370, Radeon 890M).
# Configuration de départ calquée sur portable ; athena est appelée à
# devenir la machine de travail principale.

{ pkgs, pkgs-unstable, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/kanata.nix
    ../../modules/nixos/gnome.nix
    ../../modules/nixos/syncthing.nix
    ../../modules/nixos/virt-manager.nix
    ../../modules/nixos/calendrier.nix
    ../../modules/nixos/courriel.nix
    ../../modules/nixos/jeux.nix
    ../../modules/nixos/dev-docs.nix
    ../../modules/nixos/llm.nix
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

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "athena";

  # CUPS, ouvert au réseau local pour partager la HP avec portable et pomme
  # (cf. modules/nixos/imprimante-hp-athena.nix). Seule la HP est partagée
  # (printer-is-shared plus bas) : defaultShared reste à false.
  #
  # @LOCAL (sous-réseaux des interfaces locales) et non « 10.0.0.0/24 » :
  # le socket systemd écoute sur [::]:631, où les clients IPv4 arrivent en
  # adresses mappées (::ffff:10.0.0.x). CUPS compare celles-ci au masque
  # IPv4 sans les convertir, et la règle CIDR ne correspond jamais (403).
  services.printing = {
    enable = true;
    listenAddresses = [ "*:631" ];
    allowFrom = [ "localhost" "@LOCAL" ];
    openFirewall = true;
  };
  # pour permettre les imprimantes autodécouvertes (IPP Everywhere)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Imprimante laser HP branchée en USB sur athena.
  # Pilote PostScript générique : celui qui fonctionnait déjà sur portable,
  # sans dépendre de hplip. Le numéro de série dans l'URI désigne cette
  # imprimante précise, quel que soit le port USB utilisé.
  hardware.printers = {
    ensurePrinters = [
      {
        name = "HP-LaserJet-M1536dnf-MFP";
        description = "HP LaserJet M1536dnf MFP";
        deviceUri = "usb://HP/LaserJet%20M1536dnf%20MFP?serial=00CNF8FBRD3H&interface=1";
        model = "drv:///sample.drv/generic.ppd";
        ppdOptions = {
          PageSize = "Letter";
          # Unité recto-verso, « non installée » par défaut dans le PPD
          # générique : sans elle, l'option Duplex est masquée.
          Option1 = "True";
          printer-is-shared = "true";
        };
      }
    ];
    ensureDefaultPrinter = "HP-LaserJet-M1536dnf-MFP";
  };

  environment.systemPackages = with pkgs; [
    # compilation de slstatus propre à athena
    (slstatus.overrideAttrs (oldAttrs: rec {
      src = ./slstatus;
    }))
  ];

  # Installation de gnugp avec une configuration de base
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };

  # Configuration spécifique à athena
  # La configuration générale se trouve dans modules/nixos/kanata.nix
  # Pas de clavier interne sur un mini-PC : seul le Keychron est remappé.
  # Ajouter ici tout autre clavier (ls /dev/input/by-id/*-event-kbd).
  services.kanata = {
    keyboards = {
      internalKeyboard = {
         devices = [
           "/dev/input/by-id/usb-Keychron_Keychron_K2-event-kbd"
         ];
      };
    };
  };

  # service pour installer des logiciel flatpak
  services.flatpak.enable = true;

  # Version de l'installation initiale (clé USB 25.11) : ne pas modifier.
  system.stateVersion = "25.11";

}

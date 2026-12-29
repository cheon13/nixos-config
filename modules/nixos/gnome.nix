{ pkgs, ... }:

{
  # Installation du display manager gnome
  #services.xserver.enable = true;
  services.displayManager.gdm.enable = true; 
  services.desktopManager.gnome.enable = true;

  environment.systemPackages = with pkgs.gnomeExtensions; [ 
    caffeine # pour inhiber le screen lock
    ];

  # Valeurs par défaut de GNOME (dconf). Ce ne sont que des défauts : un
  # réglage fait à la main dans GNOME les remplace.
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface".enable-animations = false;
    }
  ];

}


{ pkgs, ... }:

{
  # Installation du display manager gnome
  #services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  # Le gestionnaire d'énergie de GDM (utilisateur gdm) suspend la machine
  # après ~15 min d'inactivité, même quand une session dwl est ouverte : une
  # session SSH ne compte pas comme activité, donc pomme et portable
  # s'endormaient au milieu d'un rebuild à distance.
  services.displayManager.gdm.autoSuspend = false;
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


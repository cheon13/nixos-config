# Home.nix de athena

{ config, pkgs, inputs, ...}:

{
  imports =
    [
      ../../modules/home-manager
      ../../modules/home-manager/courriel.nix
      ../../modules/home-manager/opencode.nix
    ];

  home.packages = with pkgs; [
    #ajouter les packages propres à athena
    google-chrome
    signal-desktop

    # Pour les livres numériques
    calibre
    foliate
  ];

  # Version de l'installation initiale (clé USB 25.11) : ne pas modifier.
  home.stateVersion = "25.11";

}

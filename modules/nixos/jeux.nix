# Module NixOS pour les jeux : Steam et Lutris
#
# mon-dwl est compilé sans XWayland : le client Steam (X11 seulement) et la
# plupart des jeux ne peuvent pas s'y afficher directement. Deux façons de jouer :
#   - depuis la session GNOME, qui fournit XWayland ;
#   - depuis dwl, à travers gamescope, compositeur imbriqué qui embarque son
#     propre XWayland :  gamescope -f -- steam   (ou  gamescope -f -- lutris).

{ pkgs, ... }:

{
  # Active aussi les pilotes graphiques 32 bits (hardware.graphics.enable32Bit)
  # et les règles udev des manettes (PlayStation : docs/manettes.org).
  programs.steam.enable = true;

  # Sert aussi sous GNOME, à isoler un jeu d'un bug de Xwayland qui fige la
  # session à sa fermeture : voir docs/gel-gnome-xwayland.org.
  programs.gamescope.enable = true;

  # Lutris est empaqueté dans un environnement FHS : les runners Wine/Proton
  # qu'il télécharge lui-même fonctionnent sans adaptation.
  # Exemple d'installation (Epic Games) : docs/rocket-league.org.
  environment.systemPackages = [ pkgs.lutris ];
}

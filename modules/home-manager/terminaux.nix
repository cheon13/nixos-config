# Terminaux : foot, kitty et alacritty.
#
# Comme pour Emacs (cf. emacs.nix), le fichier de configuration principal de
# chaque terminal vit dans modules/home-manager/config/<terminal>/ et est lié
# dans ~/.config via un symlink « out-of-store » : on l'édite sur place, sans
# rebuild. Même revers au déploiement distant : la cible lit sa propre copie
# du dépôt, à mettre à jour par `git pull'.
#
# On lie fichier par fichier, pas le dossier entier : les terminaux et
# d'autres outils peuvent écrire leurs propres fichiers dans ~/.config.
#
# Les couleurs (foot-colors.ini, colors.conf) sont fixes et partagées par
# toutes les machines.

{ config, pkgs, ... }:

let
  src = "${config.home.homeDirectory}/.dotfiles/modules/home-manager/config";
  lien = chemin: config.lib.file.mkOutOfStoreSymlink "${src}/${chemin}";
in
{
  home.packages = with pkgs; [
    foot
    kitty
    alacritty
  ];

  xdg.configFile."foot/foot.ini".source = lien "foot/foot.ini";
  xdg.configFile."foot/foot-colors.ini".source = lien "foot/foot-colors.ini";
  xdg.configFile."kitty/kitty.conf".source = lien "kitty/kitty.conf";
  xdg.configFile."kitty/colors.conf".source = lien "kitty/colors.conf";
  xdg.configFile."alacritty/alacritty.toml".source = lien "alacritty/alacritty.toml";
}

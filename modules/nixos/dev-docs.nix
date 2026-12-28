{ pkgs, ... }:

{
  documentation = {
    enable = true;
    man.enable = true;
    man.cache.enable = true;     # man -k / apropos
    dev.enable = true;           # pages man de développement des paquets
  };

  environment.systemPackages = with pkgs; [
    man-pages          # sections 2 et 3 (appels système, libc)
    man-pages-posix    # pages POSIX (man 3p ...)
    cppreference-doc   # documentation C/C++ hors ligne
    cppman             # optionnel : cppreference en format man
  ];
}

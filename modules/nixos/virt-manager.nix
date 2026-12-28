# Module NixOS pour la virtualisation avec virt-manager

{ lib, ... }:

{
  virtualisation.libvirtd.enable = true;

  # Temporaire : le module libvirtd de 26.05 met cloud-hypervisor 53.1 dans le
  # PATH de virtchd sans condition, et ce paquet est marqué vulnérable
  # (GHSA-v7p5-939x-236r), ce qui bloque l'évaluation. On n'utilise que QEMU,
  # donc on le retire. À supprimer quand le correctif sera rétroporté dans
  # nixos-26.05 (cloud-hypervisor ≥ 55.0).
  systemd.services.virtchd.path = lib.mkForce [ ];

  programs.virt-manager.enable = true;

  users.users.cheon.extraGroups = [ "libvirtd" ];
}

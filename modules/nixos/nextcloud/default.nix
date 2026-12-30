# Nextcloud sur « serveur ».
#
# Le compte administrateur n'est plus déclaré ici : NixOS 26.11 a retiré
# services.nextcloud.config.adminuser et adminpassFile. L'instance existante
# n'est pas touchée — le compte et son mot de passe vivent dans la base de
# données. Il s'appelle « root » (ancienne valeur par défaut de adminuser).
#
# Pour changer son mot de passe :
#
#     sudo nextcloud-occ user:resetpassword root
#
# Pour une réinstallation depuis zéro, créer l'administrateur à la main :
#
#     sudo nextcloud-occ user:add <utilisateur>
#     sudo nextcloud-occ group:adduser admin <utilisateur>
#
# L'ancien mot de passe a séjourné en clair dans ce dépôt public (commit
# 5f1f8a6) : il doit être considéré comme compromis.

{ config, pkgs, ... }:
{
  services.nextcloud = {
    enable = true;
    package = pkgs.nextcloud35;
    hostName = "10.0.0.200";
    config.dbtype = "mysql";
    database.createLocally = true;
    extraApps = {
      inherit (pkgs.nextcloud35Packages.apps) notes;
      # Absente de nixpkgs : prise telle quelle dans l'App Store de Nextcloud.
      # Exige HTTPS. Pour la mettre à jour, prendre la dernière version
      # stable (pas « nightly », pas « lsr-81 ») compatible avec notre
      # Nextcloud sur https://apps.nextcloud.com/apps/passwords, puis
      #     nix store prefetch-file <url>
      # pour obtenir le hash.
      passwords = pkgs.fetchNextcloudApp {
        appName = "passwords";
        appVersion = "2026.11.20";
        url = "https://git.mdns.eu/api/v4/projects/45/packages/generic/passwords/2026.11.0/passwords.tar.gz";
        hash = "sha256-qewaY5uJ1pyCviP9vRwHilTkY9+Gc0kEVr01qWi+CCA=";
        license = "agpl3Plus";
      };
    };
    extraAppsEnable = true;
    settings = {
      # Tâches lourdes quotidiennes la nuit. L'heure est en UTC :
      # 7 h UTC = 2 h à Toronto (3 h à l'heure d'été).
      maintenance_window_start = 7;
      # Valide les numéros de téléphone saisis sans indicatif de pays.
      default_phone_region = "CA";
    };
    # Le module fixe 8, et Nextcloud signale que le tampon est presque plein ;
    # 23 est la valeur que donne en exemple la documentation du module.
    phpOptions."opcache.interned_strings_buffer" = "23";
  };

  # HTTPS par un certificat de l'autorité locale (docs/autorite-locale.org).
  # Le port 80 reste ouvert : nginx y redirige vers HTTPS.
  services.nextcloud.https = true;
  services.nginx.virtualHosts.${config.services.nextcloud.hostName} = {
    forceSSL = true;
    sslCertificate = ../../../certificats/serveur-nextcloud.crt;
    sslCertificateKey = config.sops.secrets.nextcloud-tls-cle.path;
  };
  sops.secrets.nextcloud-tls-cle = {
    sopsFile = ../../../secrets/serveur/secrets.yaml;
    owner = "nginx";
    restartUnits = [ "nginx.service" ];
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}

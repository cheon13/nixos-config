# Accès à la HP LaserJet M1536dnf, branchée en USB sur athena et partagée
# par son CUPS (cf. hotes/athena/configuration.nix).
#
# Importé par portable et pomme. La file locale envoie les travaux à la file
# d'athena par IPP ; athena est résolue par networking.extraHosts.
#
# Pilote PostScript générique plutôt que « everywhere » : ce dernier
# interroge athena au moment de l'activation, qui échouerait si athena est
# éteinte. Ici, la file se crée sans contacter athena ; le document est
# converti en PostScript sur le client, et athena le transmet tel quel.

{ ... }:

{
  hardware.printers = {
    ensurePrinters = [
      {
        name = "HP-LaserJet-athena";
        description = "HP LaserJet M1536dnf MFP (athena)";
        deviceUri = "ipp://athena:631/printers/HP-LaserJet-M1536dnf-MFP";
        model = "drv:///sample.drv/generic.ppd";
        # Option1 : l'unité recto-verso du PPD générique, « non installée »
        # par défaut, ce qui masque l'option Duplex dans les dialogues.
        ppdOptions = {
          PageSize = "Letter";
          Option1 = "True";
        };
      }
    ];
    ensureDefaultPrinter = "HP-LaserJet-athena";
  };
}

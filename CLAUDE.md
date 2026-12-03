# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Contexte

Configuration NixOS déclarative pour 4 machines : `portable`, `serveur`, `pomme`, `athena`. Géré avec Nix Flakes, Home Manager, SOPS-nix et Nixvim. La langue de travail est le **français** (commentaires, documentation, messages de commit).

## Commandes

```bash
# Build + commit (machine locale)
./build.sh "message de commit"

# Rebuild sans commit
sudo nixos-rebuild switch --flake ~/.dotfiles

# Rebuild d'une machine spécifique
sudo nixos-rebuild switch --flake .#portable
sudo nixos-rebuild switch --flake .#serveur
sudo nixos-rebuild switch --flake .#pomme
sudo nixos-rebuild switch --flake .#athena

# Déployer à distance
# --ask-sudo-password est requis depuis nixos-rebuild-ng (réécriture Python,
# devenue le défaut) : contrairement à l'ancien script shell, il ne devine plus
# le mot de passe du sudo distant, et échoue avec « a terminal is required to
# read the password ».
nixos-rebuild switch --flake .#serveur --target-host cheon@serveur --sudo --ask-sudo-password
nixos-rebuild switch --flake .#pomme --target-host cheon@pomme --sudo --ask-sudo-password
nixos-rebuild switch --flake .#athena --target-host cheon@athena --sudo --ask-sudo-password

# Après TOUT déploiement distant : init.el est un lien hors-store vers le dépôt
# de la machine cible, que --target-host ne met pas à jour. Sans ces deux
# lignes, la cible continue de charger un init.el périmé, silencieusement.
# Le -A transmet l'agent SSH : les machines n'ont pas de clé pour GitHub.
ssh -A cheon@pomme git -C ~/.dotfiles pull
ssh cheon@pomme systemctl --user restart emacs.service

# Tester sans appliquer
nixos-rebuild build --flake .#portable

# Mise à jour mensuelle (flake update + rebuild + nettoyage)
./mise-a-jour.sh
```

## Architecture

```
flake.nix                  # Point d'entrée : définit les 4 nixosConfigurations
hotes/<machine>/
  configuration.nix        # Config système NixOS de la machine
  home.nix                 # Config utilisateur Home Manager
modules/nixos/             # Modules système partagés entre les machines
modules/home-manager/      # Modules utilisateur partagés
secrets/
  common/secrets.yaml      # Secrets SOPS chiffrés (mot de passe utilisateur, etc.)
```

Le `flake.nix` utilise une fonction `mkHost` qui assemble chaque machine à partir de son dossier `hotes/<machine>/` en y injectant les modules sops-nix, home-manager et nixvim.

## Secrets (SOPS-nix)

Les secrets sont chiffrés avec des clés age définies dans `.sops.yaml`. Les clés publiques sont dans `clés-publiques.md`.

```bash
# Modifier un secret
sops secrets/common/secrets.yaml

# Changer le mot de passe utilisateur
mkpasswd -m sha-512   # générer le hash, puis l'insérer via sops
```

Voir `docs/changement-mot-de-passe.org` pour la procédure complète.

## Règles importantes

- Toujours utiliser `nixos-rebuild build` pour valider avant de proposer un `switch`
- Ne jamais modifier `flake.lock` manuellement — c'est le rôle de `nix flake update`
- Les secrets ne doivent jamais apparaître en clair — tout passe par `sops`
- `nixpkgs-unstable` est disponible via `pkgs-unstable` pour les paquets qui en ont besoin (ex: claude-code)
- **La documentation s'écrit en `.org`, jamais en Markdown.** Tout fichier de `docs/` est un fichier org, lu et édité dans Emacs : titres `*`, `#+TITLE:` en tête, `~symbole~` pour le code et les options, `=chemin=` pour les fichiers et commandes, blocs `#+begin_src <langage>` (ou `#+begin_example` pour une sortie de terminal), tableaux org, liens `[[url][texte]]`. Penser à mettre à jour les renvois au fichier dans le code lorsqu'on en crée ou renomme un.

# llm.nix — modèles de langage locaux, servis par llama.cpp (Vulkan)
#
# Deux modèles : « qwen4-code » (Qwen4-35B-A3B) pour le codage et
# « gemma4-texte » (Gemma 4 26B-A4B) pour l'analyse de texte. API compatible
# OpenAI et interface web sur http://127.0.0.1:8080, accessibles de cette
# machine seulement. Téléchargement et utilisation : docs/llm-local.org.

{ lib, pkgs, pkgs-unstable, ... }:

let
  # Hors du store Nix : 53 Go, téléchargés à la main.
  dossierModeles = "/home/cheon/.local/share/llm";
  qwen4 = "${dossierModeles}/Qwen4-35B-A3B";
  gemma4 = "${dossierModeles}/gemma-4-26B-A4B";

  prereglages = (pkgs.formats.ini { }).generate "llama-modeles.ini" {
    # Réglages communs
    "*" = {
      n-gpu-layers = "all";
      ctx-size = 131072;
      parallel = 1; # tout le contexte pour une seule conversation

      # Décodage spéculatif par tête MTP.
      spec-type = "draft-mtp";
      spec-draft-n-max = 2;

      # Recommandés à la fois par Qwen (avec réflexion) et par Google.
      temp = 1.0;
      top-p = 0.95;

      # Libère la mémoire du GPU après 15 minutes d'inactivité.
      sleep-idle-seconds = 900;
    };

    qwen4-code = {
      model = "${qwen4}/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      mmproj = "${qwen4}/mmproj-BF16.gguf"; # lecture des images

      # La table « engram » (11,5 Go, second fichier) reste sur le SSD et se
      # lit à la demande, au lieu d'occuper la mémoire.
      load-mode = "mmap";
      lazy-mode = "on";
      override-tensor = "per_layer_token_embd=CPU";

      reasoning-effort = "high";
      top-k = 20;
      min-p = 0.0;
    };

    gemma4-texte = {
      # QAT : entraîné par Google pour conserver sa qualité en 4 bits.
      model = "${gemma4}/gemma-4-26B-A4B-it-qat-UD-Q4_K_XL.gguf";
      mmproj = "${gemma4}/mmproj-BF16.gguf";
      # Contrairement à Qwen4, la tête MTP est un fichier séparé.
      model-draft = "${gemma4}/mtp-gemma-4-26B-A4B-it.gguf";

      reasoning = "on";
      top-k = 64;
    };
  };
in
{
  services.llama-cpp = {
    enable = true;
    # Le llama.cpp de nixpkgs stable (1.0.0) est antérieur à Qwen4.
    package = pkgs-unstable.llama-cpp-vulkan;
    settings = {
      host = "127.0.0.1";
      port = 8080;
      models-preset = "${prereglages}";
      models-max = 1; # les deux ne tiendraient pas ensemble en mémoire GPU
    };
  };

  systemd.services.llama-cpp = {
    # Cache des shaders Vulkan : le service n'a pas de dossier personnel.
    environment.XDG_CACHE_HOME = "/var/cache/llama-cpp";
    # Du dossier personnel, le service ne voit que les modèles.
    serviceConfig = {
      ProtectHome = lib.mkForce "tmpfs";
      BindReadOnlyPaths = [ dossierModeles ];
    };
  };
}

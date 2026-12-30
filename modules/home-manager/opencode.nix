# opencode.nix — agent de codage en terminal, branché sur les modèles locaux
#
# Le serveur et les modèles sont définis dans modules/nixos/llm.nix ; les noms
# ci-dessous doivent correspondre aux siens. Utilisation : docs/llm-local.org.

{ pkgs-unstable, ... }:

let
  # Doit suivre ctx-size dans modules/nixos/llm.nix : OpenCode s'en sert pour
  # résumer la conversation avant que le contexte ne déborde.
  limit = {
    context = 131072;
    output = 32000;
  };
  regle = effect: action: resource: { inherit action resource effect; };
in
{
  programs.opencode = {
    enable = true;
    package = pkgs-unstable.opencode;
    validateFiles.config = true;

    settings = {
      model = "athena/qwen4-code";

      providers.athena = {
        name = "athena (local)";
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "http://127.0.0.1:8080/v1";
          apiKey = "aucune"; # llama.cpp n'en demande pas
        };
        models = {
          qwen4-code = { name = "Qwen4 35B (code)"; inherit limit; };
          gemma4-texte = { name = "Gemma 4 26B (texte)"; inherit limit; };
        };
      };

      # Modèles locaux seulement : rien n'est envoyé à un fournisseur en ligne.
      policies = [
        (regle "deny" "provider.use" "*")
        (regle "allow" "provider.use" "athena")
      ];
      share = "disabled";
      autoupdate = false; # les mises à jour passent par Nix

      # Par défaut, OpenCode autorise tout. La dernière règle qui correspond
      # l'emporte : les exceptions suivent donc la règle générale.
      permissions = [
        (regle "ask" "edit" "*")
        (regle "ask" "external_directory" "*")
        (regle "ask" "webfetch" "*")
        (regle "ask" "websearch" "*")
        (regle "ask" "shell" "*")
        (regle "allow" "shell" "git status *")
        (regle "allow" "shell" "git diff *")
        (regle "allow" "shell" "git log *")
      ];
    };
  };
}

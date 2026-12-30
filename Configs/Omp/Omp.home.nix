{
  inputs,
  config,
  lib,
  my-lib,
  specialArgs,
  ...
}:
let
  current-dir = "Configs/Omp";
  outOfStrore =
    x: config.lib.file.mkOutOfStoreSymlink (my-lib.maybeOutOfStore specialArgs current-dir x);
in
{
  imports = [ inputs.sops-nix.homeManagerModules.sops ];

  sops = {
    defaultSopsFile = "${inputs.MyConfigSecrets}/secrets/secrets.yaml";
    # user age key, symlinked from the system sops secret by Secrets.os.nix
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    # secrets (MyConfigSecrets), keys under `omp:` — decrypted to the sops-nix
    # defaults (~/.config/sops-nix/secrets → $XDG_RUNTIME_DIR/secrets.d tmpfs,
    # re-rendered at login by the sops-nix user service): no plaintext lands
    # under ~/.omp, the raw secrets stay invisible to the omp sandbox.
    secrets = {
      omp-openrouter-api-key.key = "omp/openrouter_api_key";
      omp-hermes-api-key.key = "omp/hermes_api_key";
      # sops key keeps the historical name github_mcp_authorization (one PAT)
      omp-github-token.key = "omp/github_mcp_authorization";
      omp-hermes-mcp-ssh-key.key = "omp/hermes_mcp_ssh_private_key";
    };
    # every omp-* secret rendered into ~/.omp/agent/.env (eagerly loaded by
    # omp before provider lookup); secret name → env var:
    # omp-openrouter-api-key → OPENROUTER_API_KEY. The raw secrets stay outside
    # the jail; omp-sandboxed sources this file on the host and exports the
    # needed vars into the sandboxed process.
    templates.omp-secrets = {
      path = "${config.home.homeDirectory}/.omp/agent/.env";
      mode = "0400";
      content = lib.concatStrings (
        lib.mapAttrsToList (
          name: ph:
          "${lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] (lib.removePrefix "omp-" name))}='${ph}'\n"
        ) (lib.filterAttrs (name: _: lib.hasPrefix "omp-" name) config.sops.placeholder)
      );
    };

    # ssh identity for mcp.json's hermes-mcp — a file ssh reads directly
    templates.omp-hermes-mcp-ssh-key = {
      path = "${config.home.homeDirectory}/.omp/agent/ssh/hermes-mcp";
      mode = "0600";
      content = config.sops.placeholder.omp-hermes-mcp-ssh-key;
    };
  };

  # omp (llm.omp) reads its config from ~/.omp/agent. The declarative files
  # live here and are symlinked out-of-store so edits apply without a rebuild;
  # the rest of ~/.omp/agent (databases, sessions, cache) is runtime state.
  home.file.".omp/agent/config.yml".source = outOfStrore "config.yml";
  home.file.".omp/agent/models.yml".source = outOfStrore "models.yml";
  # mcp.json IS tracked: it stores no literal credentials. (Auth-bearing entries would use
  # omp's `!command` header hooks, resolved per-connect and never written to the file — the
  # github MCP server doing that is gone, replaced by the native github tool, whose gh calls
  # authenticate from the GH_TOKEN set in Configs/scripts/omp-sandboxed.)
  home.file.".omp/agent/mcp.json".source = outOfStrore "mcp.json";
  home.file.".omp/agent/AGENTS.md".source = outOfStrore "AGENTS.md";
  # cloudflare/security-audit-skill (flake input): the store copy is immutable,
  # so an audit cannot mix files from two versions of the skill.
  home.file.".omp/agent/skills/security-audit".source =
    "${inputs.security-audit-skill}/skills/security-audit";
  home.file.".omp/agent/ssh/config".source = outOfStrore "ssh/config";
  home.file.".omp/agent/extensions/dart-fence-alias.ts".source = ./extensions/dart-fence-alias.ts;
  home.file.".omp/agent/extensions/discuss.ts".source = ./extensions/discuss.ts;

  # prints one key from the env template above; works both from the host
  # (sources ~/.omp/agent/.env) and inside the sandbox (var exported by
  # omp-sandboxed, env file hidden by firejail). no literal secrets in it
  home.file.".omp/agent/omp-secrets.sh" = {
    text = ''
      #!/bin/sh
      # usage: omp-secrets.sh <ENV_VAR>
      set -eu
      if [ -r "$HOME/.omp/agent/.env" ]; then
        . "$HOME/.omp/agent/.env"
      fi
      eval "printf '%s' \"\$$1\""
    '';
    executable = true;
  };
}

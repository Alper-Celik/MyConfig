{ pkgs, ... }:
{
  documentation.man.cache.generateAtRuntime = true;
  environment.systemPackages = with pkgs; [
    fish
    any-nix-shell
  ];
  programs.fish.enable = true;
  programs.fish.promptInit = ''
    any-nix-shell fish --info-right | source
  '';
  users.users.alper.shell = pkgs.fish;

  programs.starship = {
    enable = true;
    presets = [ "nerd-font-symbols" ];
    settings = {
      # Same as the default prompt order, but the git/fossil/hg/pijul modules
      # are folded into $vcs so a Jujutsu repo shows jj modules instead.
      format =
        "$username$hostname$localip$shlvl$singularity$kubernetes$nats$directory$vcsh"
        + "$vcs"
        + "$docker_context$package"
        + "$bun$c$cmake$cobol$cpp$daml$dart$deno$dotnet$elixir$elm$erlang$fennel"
        + "$fortran$gleam$golang$gradle$haskell$haxe$helm$java$julia$kotlin$lua$maven"
        + "$mojo$nim$nodejs$ocaml$odin$opa$perl$php$pulumi$purescript$python$quarto"
        + "$raku$rlang$red$ruby$rust$scala$solidity$swift$terraform$typst$vlang"
        + "$vagrant$xmake$zig$buf$guix_shell$nix_shell$conda$pixi$meson$spack"
        + "$memory_usage$aws$gcloud$openstack$azure$direnv$env_var$mise$crystal"
        + "$custom$sudo$cmd_duration$line_break$jobs$battery$time$status$container"
        + "$netns$os$shell$character";
      vcs.order = [
        "jj"
        "git"
        "hg"
        "pijul"
        "fossil"
      ];
    };
  };
}

{
  pkgs,
  ...
}: {
  # jj-dirdiff [REVSET]: whole-change nvim diff, one tab per changed file,
  # revision vs parent (Configs/Jj/jj-dirdiff.sh).
  home.packages = [
    (pkgs.writeShellApplication {
      name = "jj-dirdiff";
      text = builtins.readFile ./jj-dirdiff.sh;
    })
  ];
}

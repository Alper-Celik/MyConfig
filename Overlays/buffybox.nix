inputs: final: prev: {
  # Alper/buffybox forks upstream main (3.6.0 + display rotation + reliable
  # DRM device selection) with the Turkish-Q (trq) and numpad (PIN) layouts
  # that unl0kr uses in the Steam Deck initrd; nixpkgs' buffybox is 3.5.1 and
  # only compiles us/de/es/fr in. Bump the rev + hash together.
  buffybox = prev.buffybox.overrideAttrs (oldAttrs: {
    version = "3.6.0";
    src = prev.fetchFromGitLab {
      domain = "git.auth.how";
      owner = "Alper";
      repo = "buffybox";
      rev = "bbdbd0bad53e07ec33f459892d079a2e28c2f0d9";
      fetchSubmodules = true;
      hash = "sha256-DJR3Eq+ZUlqDk10iWyMh01dXcPoh62vdj73uO2MQ1Qw=";
    };
    patches = [ ];
  });
}

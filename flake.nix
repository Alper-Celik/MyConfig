{
  description = "all of my configurations";
  inputs = {
    # Nixpkgs
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # omp upstream flake. Its package keeps the native-library dirs in
    # OMP_NATIVE_LIBRARY_PATH (inference workers only); numtide/llm-agents exported
    # them process-wide, which put gcc-15.3.0-lib ahead of lix's RUNPATH and broke
    # every `nix` call spawned from omp's shells.
    omp.url = "github:can1357/oh-my-pi";

    nixos-hardware.url = "github:nixos/nixos-hardware";

    flake-parts.url = "github:hercules-ci/flake-parts";
    get-flake.url = "github:Alper-Celik/get-flake";

    dankcalendar = {
      url = "github:AvengeMedia/dankcalendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    jovian-NixOS.url = "github:Jovian-Experiments/Jovian-NixOS";

    # MAKO renderer source, pinned by tag. Not a flake; consumed by
    # my-pkgs/mako-renderer.nix. Bump with `nix flake update mako`.
    mako = {
      url = "github:eugeniosegala/MAKO/render-v4.6.0";
      flake = false;
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    MyConfigSecrets = {
      url = "git+ssh://git@github.com/Alper-Celik/MyConfigSecrets.git";
      flake = false;
    };

    nixos-apple-silicon.url = "github:nix-community/nixos-apple-silicon";

    macbook-m1-alper-firmware = {
      url = "git+ssh://forgejo@git.alper-celik.dev/Alper/macbook-m1-alper-firmware.git";
      flake = false;
    };

    vicinae.url = "github:vicinaehq/vicinae";
    vicinae-extensions.url = "github:vicinaehq/extensions";

    # Neovim nightly (built-in multicursor, `mcursor`). On purpose without
    # `nixpkgs.follows`: upstream builds and caches the default package against
    # its own pin, and overriding that package set breaks its bundled
    # tree-sitter hash (see the overlay's README).
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    keyd = {
      url = "github:Alper-Celik/keyd";
      flake = false;
    };

    stylix.url = "github:danth/stylix";
    nightfox-nvim = {
      url = "github:EdenEast/nightfox.nvim";
      flake = false;
    };

    impermanence.url = "github:nix-community/impermanence";

    # nix on droid
    nix-on-droid = {
      url = "github:t184256/nix-on-droid";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # nix index
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dwarffs = {
      url = "github:edolstra/dwarffs";
    };
    # NUR
    nur.url = "github:nix-community/NUR";

    fastfetch-theme = {
      url = "github:Alper-Celik/fastfetch-theme-backup";
      flake = false;
    };

    # fish plugins
    tide-fish = {
      url = "github:IlanCosman/tide";
      flake = false;
    };
    fzf-fish = {
      url = "github:PatrickF1/fzf.fish";
      flake = false;
    };
    autopair-fish = {
      url = "github:jorgebucaran/autopair.fish";
      flake = false;
    };
    bang-bang-fish = {
      url = "github:oh-my-fish/plugin-bang-bang";
      flake = false;
    };

    Quickshell-master.url = "github:quickshell-mirror/quickshell/master";

    # Cloudflare security-audit skill (skills/security-audit), installed for
    # omp in Configs/Omp/Omp.home.nix. Not a flake: consumed as a source tree.
    security-audit-skill = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };

    QmlMaterail = {
      url = "github:hypengw/QmlMaterial";
      flake = false;
    };

  };
  outputs =
    {
      self,
      flake-parts,
      get-flake,
      nixpkgs,
      home-manager,
      nix-on-droid,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { withSystem, ... }:
      {

        systems = [
          "x86_64-linux"
          "aarch64-linux"
        ];

        perSystem =
          {
            config,
            system,
            ...
          }:
          let
            pkgs-unstable = import inputs.nixpkgs-unstable {
              inherit system;
              inherit (self.my) overlays;
              config.allowUnfree = true;
              config.permittedInsecurePackages = [
                "electron-39.8.10"
              ];
            };

            pkgs-stable = import inputs.nixpkgs-stable {
              inherit system;
              inherit (self.my) overlays;
              config.allowUnfree = true;
              config.permittedInsecurePackages = [
                "electron-39.8.10"
              ];
            };

          in
          rec {

            packages =
              import ./my-pkgs/my-pkgs.nix {
                pkgs = pkgs-unstable;
                inherit inputs;
                my-lib = self.lib;
              }
              // {
                inherit (inputs) MyConfigSecrets;
              };

            _module.args.pkgs = pkgs-stable;
            # TODO: maybe use let in ?
            _module.args.my-specialArgs = {
              hardware = "unknown";
              my-lib = self.lib;
              my-pkgs = packages;
              inherit inputs system;
              inherit (self.my) stateVersion overlays caches;
              inherit pkgs-stable pkgs-unstable;
              neovim-nightly = inputs.neovim-nightly-overlay.packages.${system}.default;

            };

          };

        flake = {

          lib = import ./my-lib/my-lib.nix {
            inherit (nixpkgs) lib;
          }; # no stablity guarantee

          nixosModules = {
            apply-my-overlays = {
              nixpkgs.overlays = self.my.overlays;
            };
            enable-nixseparatedebuginfod = {
              services.nixseparatedebuginfod2.enable = true;
            };

            default-modules = {
              imports = [
                inputs.nur.modules.nixos.default
                inputs.impermanence.nixosModules.impermanence
                inputs.stylix.nixosModules.stylix
                # inputs.jovian-NixOS.nixosModules.default

                self.nixosModules.apply-my-overlays
                self.nixosModules.enable-nixseparatedebuginfod
                # inputs.dwarffs.nixosModules.dwarffs
              ];
            };
          };

          nixosConfigurations = {
            /* Legacy hosts — commented out, re-enable by uncommenting
               (they also need `nproc` in specialArgs or rely on the
               _module.args.nproc fallback in nixos/configuration.nix).

            lenovo-ideapad-510 = withSystem "x86_64-linux" (
              { my-specialArgs, ... }:
              nixpkgs.lib.nixosSystem {
                specialArgs = my-specialArgs // {

                  configDir = "/home/alper/MyConfig"; # TODO: abstract it ?
                  hardware = "lenovo-ideapad-510";
                };
                modules = [
                  self.nixosModules.default-modules
                  ./nixos/configuration.nix
                ];
              }
            );

            strix-scar-17 = withSystem "x86_64-linux" (
              { my-specialArgs, ... }:
              nixpkgs.lib.nixosSystem {
                specialArgs = my-specialArgs // {

                  configDir = "/home/alper/MyConfig"; # TODO: abstract it ?
                  hardware = "strix-scar-17";
                };
                modules = [
                  self.nixosModules.default-modules
                  ./nixos/configuration.nix
                ];
              }
            );
            */

            macbook-m1-alper = withSystem "aarch64-linux" (
              { my-specialArgs, ... }:
              nixpkgs.lib.nixosSystem {
                specialArgs = my-specialArgs // {

                  configDir = "/home/alper/MyConfig"; # TODO: abstract it ?
                  hardware = "macbook-m1-alper";
                  nproc = 8; # M1: 4P + 4E, no SMT
                };
                modules = [
                  self.nixosModules.default-modules
                  ./nixos/configuration.nix
                ];
              }
            );

            steamdeck = withSystem "x86_64-linux" (
              { my-specialArgs, ... }:
              nixpkgs.lib.nixosSystem {
                specialArgs = my-specialArgs // {

                  configDir = "/home/alper/MyConfig"; # TODO: abstract it ?
                  hardware = "steamdeck";
                  # TODO: move these per-host constants into a NixOS module
                  # (e.g. a Hardware/Systemd module keyed off `hardware`) once
                  # the legacy hosts are gone; modules derive from `nproc` for
                  # now because NixOS/systemd has no "share of all cores"
                  # CPU option. 4c/8t Zen 2 APU.
                  nproc = 8;
                };
                modules = [
                  self.nixosModules.default-modules
                  ./nixos/configuration.nix
                ];
              }
            );
          };

          homeConfigurations = withSystem "x86_64-linux" (
            { my-specialArgs, pkgs, ... }:
            let
              generic-args = my-specialArgs // {
                configDir = "/home/alper/MyConfig"; # TODO: abstract it ?
              };

              generic-home = {
                inherit pkgs;
                extraSpecialArgs = generic-args;
                modules = [
                  inputs.stylix.homeModules.stylix
                  ./home-manager/home.nix
                ];
              };
            in
            {

              "alper" = home-manager.lib.homeManagerConfiguration generic-home;
              "alper@lenovo-ideapad-510" = home-manager.lib.homeManagerConfiguration (
                generic-home
                // {
                  extraSpecialArgs = generic-args // {
                    hardware = "lenovo-ideapad-510";
                  };
                }
              );
            }
          );

          nixOnDroidConfigurations.default = withSystem "aarch64-linux" (
            { my-specialArgs, pkgs, ... }:
            nix-on-droid.lib.nixOnDroidConfiguration {
              extraSpecialArgs = my-specialArgs // {
                configDir = "/data/data/com.termux.nix/files/home/MyConfig";
                isFlake = true;
              };

              modules = [ ./nix-on-droid/nix-on-droid.nix ];
              inherit pkgs;
            }
          );

          ## nonstandard outputs
          my = {
            overlays = import ./Overlays/allOverlays.nix inputs ++ [
              # (get-flake ./Configs/Neovim).overlays.default
            ];

            caches = {
              substituters = [
                "https://nix-community.cachix.org"
                "https://cache.nixos-cuda.org"
                "https://nixos-apple-silicon.cachix.org"
                "https://cache.numtide.com"
                "https://vicinae.cachix.org"
                # own cache (R2 bucket, public-read, objects under the nixcache/
                # key prefix); populated by the Crow pipeline (.crow.yaml)
                # building these configs on nixbuild.net
                "https://nixcache.auth.how/nixcache"
              ];
              trusted-public-keys = [
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
                "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
                "nixos-apple-silicon.cachix.org-1:8psDu5SA5dAD7qA0zMy5UT292TxeEPzIz8VVEr2Js20="
                "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
                "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
                "nixcache.auth.how-1:EgPvrbLz8fvC+Rzff0ESjn7ZJ0SARmBSG+68ao2lVtM="
              ];
            };

            stateVersion = "22.11";
          };

        };

      }
    );
}

{ inputs, outputs, stateVersion, ... }:
{
  mkDarwin = { hostname, username ? "antonzimin", system ? "aarch64-darwin",}:
  let
    inherit (inputs.nixpkgs) lib;
    unstablePkgs = inputs.nixpkgs-unstable.legacyPackages.${system};
    customConfPath = ./../hosts/darwin/${hostname};
    customConf = if builtins.pathExists (customConfPath) then (customConfPath + "/default.nix") else ./../hosts/common/darwin-common-dock.nix;
  in
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit system inputs username unstablePkgs; };
      #extraSpecialArgs = { inherit inputs; }
      modules = [
        ./../hosts/common/common-packages.nix
        ./../hosts/common/darwin-common.nix
        customConf
        # Add nodejs overlay to fix build issues (https://github.com/NixOS/nixpkgs/issues/402079)
        {
          nixpkgs.overlays = [
            (final: prev: {
              nodejs = prev.nodejs_22;
              nodejs-slim = prev.nodejs-slim_22;
            })
            # FIXME: временно, исправляет сборку gfxstream на macOS
            (final: prev: {
              gfxstream = prev.gfxstream.overrideAttrs (old: {
                postPatch = (old.postPatch or "") + ''
                  substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
                    --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' 'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
                '';
              });
            })
          ];
        }
        inputs.home-manager.darwinModules.home-manager {
            networking.hostName = hostname;
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs username stateVersion; };
            home-manager.backupFileExtension = "backup";
            #home-manager.sharedModules = [ inputs.nixvim.homeManagerModules.nixvim ];
            home-manager.users.${username} = { imports = [
              ./../home/${username}.nix
            ]; };
        }
        inputs.nix-homebrew.darwinModules.nix-homebrew {
          nix-homebrew = {
            enable = true;
            enableRosetta = true;
            autoMigrate = true;
            mutableTaps = true;
            user = "${username}";
            taps = with inputs; {
              "homebrew/homebrew-core" = homebrew-core;
              "homebrew/homebrew-cask" = homebrew-cask;
              "homebrew/homebrew-bundle" = homebrew-bundle;
            };
          };
        }
      ];
    };

  mkLinuxConfig = { hostname, username ? "anton", system ? "x86_64-linux",}:
  let
    inherit (inputs.nixpkgs) lib;
  in
    inputs.home-manager.lib.homeManagerConfiguration {
      #specialArgs = { inherit system inputs username unstablePkgs; };
      extraSpecialArgs = { inherit inputs username stateVersion; };

      pkgs = import inputs.nixpkgs {
        system = system;
        config.allowUnfree = true;
      };

      modules = [
        ./../hosts/common/home-manager-packages.nix
        # Готовая база для nix-index, чтобы не строить её локально
        inputs.nix-index-database.homeModules.default
      ];
    };
}

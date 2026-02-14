{
  description = "DSPy";

  inputs = {
    devenv-root = {
      url = "file+file:///dev/null";
      flake = false;
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:cachix/devenv-nixpkgs/rolling";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    devenv.url = "github:cachix/devenv";
    nix2container.url = "github:nlewo/nix2container";
    nix2container.inputs.nixpkgs.follows = "nixpkgs";
    mk-shell-bin.url = "github:rrbutani/nix-mk-shell-bin";
  };

  nixConfig = {
    extra-trusted-public-keys = "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=";
    extra-substituters = "https://devenv.cachix.org";
  };

  outputs = inputs@{ flake-parts, devenv-root, ... }:
    flake-parts.lib.mkFlake { inherit inputs; }
      {
        imports = [
          inputs.devenv.flakeModule
        ];

        systems = [ "x86_64-linux" "i686-linux" "x86_64-darwin" "aarch64-linux" "aarch64-darwin" ];

        perSystem = { config, self', inputs', pkgs, system, ... }: {
          formatter = pkgs.nixpkgs-fmt;

          devenv.shells.default =
            let
              pkgs-unstable = import inputs.nixpkgs-unstable { system = pkgs.stdenv.system; };
              uv = pkgs-unstable.uv;
              python = pkgs.python311;
            in
            {
              name = "pydantic-ai";

              imports = [];

              packages = with pkgs; [
                python
                uv
              ];

              # python
              languages.python.enable = true;
              languages.python.package = python;
              languages.python.uv.enable = true;
              languages.python.uv.package = uv;
              languages.python.venv.enable = true;
            };

        };
        flake = {};
      };
}

{
  description = "Magnum Slots Collection, an iPhone game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        magnum-slots-collection = pkgs.callPackage ./package.nix { };
        default = magnum-slots-collection;
      };

      overlays.default = final: _prev: {
        magnum-slots-collection = final.callPackage ./package.nix { };
      };

      # programs.magnum-slots-collection.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./magnum-slots-collection} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}

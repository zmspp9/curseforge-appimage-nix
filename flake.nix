{
  description = "CurseForge AppImage";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    appimage = rec {
      pname = "curseforge";
      version = "1.342.0-45837.45837";
      url = "https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage";
      hash = "sha256-pGOpXXjBV5zbcxqA6rCCR936iFvDzV+Yf7KxQ/MFnog=";
    };

    mkPackage = pkgs: appimage:
      import ./nix/package.nix {inherit pkgs appimage;};
    mkModule = target: import ./nix/module.nix {inherit appimage target;};

    eachSystem = nixpkgs.lib.genAttrs [
      "x86_64-linux"
    ];
  in {
    appimage = appimage;

    formatter = eachSystem (system: nixpkgs.legacyPackages.${system}.alejandra);

    packages = eachSystem (system: {
      default = self.packages.${system}.curseforge;
      curseforge = mkPackage nixpkgs.legacyPackages.${system} appimage;
    });

    checks = eachSystem (system: {
      inherit (self.packages.${system}) curseforge;
    });

    overlays.default = final: _prev: {
      ${appimage.pname} = mkPackage final appimage;
    };

    nixosModules.default = mkModule "nixos";
    homeManagerModules.default = mkModule "home-manager";
  };
}

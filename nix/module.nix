# Module shared between NixOS (`target = "nixos"`) and Home Manager
# (`target = "home-manager"`). The package, AppImage and desktop entry are
# fixed in flake.nix and are not configurable.
{
  appimage,
  target,
}: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.curseforge;
  package = import ./package.nix {inherit pkgs appimage;};

  urlSchemes = [
    "x-scheme-handler/curseforge"
    "x-scheme-handler/cfauth"
    "x-scheme-handler/curseforge-checkout"
  ];

  packagesTarget =
    if target == "nixos"
    then "environment.systemPackages"
    else if target == "home-manager"
    then "home.packages"
    else throw "lib/module.nix: unknown target '${target}'";
in {
  options.programs.curseforge =
    {
      enable = lib.mkEnableOption "CurseForge AppImage package";
    }
    // lib.optionalAttrs (target == "home-manager") {
      registerUrlSchemes = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to register CurseForge URL handlers for browser login and checkout links.";
      };
    };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable (
      lib.setAttrByPath (lib.splitString "." packagesTarget) [package]
    ))
    (lib.mkIf (target == "home-manager" && cfg.enable && cfg.registerUrlSchemes) {
      xdg.mimeApps = {
        enable = lib.mkDefault true;
        defaultApplications = lib.genAttrs urlSchemes (_: lib.mkDefault ["curseforge.desktop"]);
      };
    })
  ];
}

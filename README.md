# curseforge-appimage-nix

Nix Flake for the [CurseForge app](https://www.curseforge.com/download/app).

[![CI and smoke](https://github.com/zmspp9/curseforge-appimage-nix/actions/workflows/build.yml/badge.svg)](https://github.com/zmspp9/curseforge-appimage-nix/actions/workflows/build.yml)

## Usage

First, add this flake to your inputs:

```nix
curseforge = {
  url = "github:zmspp9/curseforge-appimage-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

### Overlay

```nix
{
  outputs = { nixpkgs, curseforge, ... }: {
    nixosConfigurations.host = nixpkgs.lib.nixosSystem {
      modules = [
        { nixpkgs.overlays = [ curseforge.overlays.default ]; }
        # now `pkgs.curseforge` is available
      ];
    };
  };
}
```

### NixOS module

Installs the package to `environment.systemPackages`, including the `.desktop` entry under `share/applications` (discovered via `$XDG_DATA_DIRS`).

```nix
{
  imports = [ curseforge.nixosModules.default ];

  programs.curseforge.enable = true;
}
```

### Home Manager module

The Home Manager module also registers the URL handlers embedded in the
upstream AppImage. This allows browser-based authentication and CurseForge
checkout links to return to the app.

```nix
{
  imports = [ curseforge.homeManagerModules.default ];

  programs.curseforge.enable = true;
}
```

## Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `enable` | bool | `false` | Enable the package. |
| `registerUrlSchemes` | bool | `true` | Register the `curseforge`, `cfauth`, and `curseforge-checkout` URL handlers (Home Manager only). |

## How it works

The AppImage is downloaded at build time with `fetchurl`, then extracted and
wrapped with `appimageTools.wrapType2`. The package preserves CurseForge's
embedded desktop entry and icons while changing its command to the wrapped
`curseforge` executable. In particular, the upstream URL-scheme declarations
are retained instead of being replaced by a generic desktop entry.

Because CurseForge serves the AppImage directly from a mutable, versionless
URL, a new upstream release makes an older pin unavailable from that URL. The
hash still prevents Nix from accepting unexpected content, but a clean build of
an old lock may fail after upstream replaces the file unless it remains in a
Nix store or binary cache. `.github/workflows/update-appimage-hash.yml` checks
the URL daily and opens a pull request with the new SRI hash and the version
read from the AppImage's embedded desktop entry.

## Footnote

Not affiliated with CurseForge in any way. Just a QoL flake.

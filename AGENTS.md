# AGENTS.md

## Development commands
- `nix build .#curseforge` — build package (CI command; run after hash edits)
- `nix fmt -- .` — format with alejandra (flake formatter); `nix fmt -- --check .` for verification
- `nix flake check` — evaluate outputs and build the package check (emits warnings for custom "appimage" and "homeManagerModules" attrs)
- `nix develop` — shell with alejandra; or `direnv allow` (`.envrc` = `use flake`)

## AppImage pinning & updates (key gotcha)
- The AppImage URL is versionless; the SRI `hash` in `flake.nix` pins the exact binary via `fetchurl`.
- `.github/workflows/update-appimage-hash.yml` runs daily (and on dispatch) to prefetch, patch hash & version via sed, `nix build`, and open PR.
- PRs from update workflow use GITHUB_TOKEN → do not trigger `build.yml`; always `nix build` locally before merge if branch protection applies.
- To manually update: replicate prefetch/compare/patch steps from the workflow (uses `nix eval --raw .#appimage.*` and `nix store prefetch-file`).
- Upstream serves the binary from a mutable URL without an immutable redirect. The hash protects integrity, but an old lock cannot fetch its original binary after upstream replaces it unless that binary remains cached.

## Repository structure & boundaries
- `flake.nix` owns metadata (`appimage` attr), outputs, system list (x86_64-linux only), overlays, modules, formatter, devShells.
- `nix/package.nix` — `fetchurl` + `appimageTools.wrapType2`; preserves the embedded desktop entry, URL schemes, and icons.
- `nix/module.nix` — shared; sets `environment.systemPackages` or `home.packages` under `programs.curseforge.enable`. The Home Manager variant can register the upstream URL schemes with `xdg.mimeApps`.
- The flake check builds the package; there are no other packages, code generation steps, or language-specific tools.

## Conventions
- Format Nix with alejandra (not nixpkgs-fmt or others).
- Keep hash edit in `flake.nix` exact (update script greps for single occurrence).
- `result` and `.direnv` are build artifacts (see `.gitignore`).
- Modules are intentionally non-configurable beyond enable (package + desktop fixed).

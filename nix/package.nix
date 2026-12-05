{
  pkgs,
  appimage,
}: let
  inherit (appimage) pname version;

  src = pkgs.fetchurl {
    inherit (appimage) url hash;
  };

  contents = pkgs.appimageTools.extract {
    inherit pname version src;
  };
in
  pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraInstallCommands = ''
      install -Dm444 ${contents}/curseforge.desktop \
        $out/share/applications/curseforge.desktop
      substituteInPlace $out/share/applications/curseforge.desktop \
        --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=curseforge %U'

      cp -r ${contents}/usr/share/icons $out/share/
    '';

    meta = {
      description = "Desktop application for managing CurseForge mods and modpacks";
      homepage = "https://www.curseforge.com/download/app";
      license = pkgs.lib.licenses.unfree;
      mainProgram = "curseforge";
      platforms = ["x86_64-linux"];
      sourceProvenance = with pkgs.lib.sourceTypes; [binaryNativeCode];
    };
  }

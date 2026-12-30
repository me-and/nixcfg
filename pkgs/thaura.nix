{
  lib,
  fetchurl,
  appimageTools,
  stdenv,
  makeDesktopItem,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "thaura";
  version = "1.1.37";

  src =
    {
      # Hashes are in sha512 format so they can be directly copied / verified
      # against the hashes at https://thaura.ai/download
      x86_64-linux = fetchurl {
        url = "https://thaura.ai/downloads/Thaura-${finalAttrs.version}-x86_64.AppImage";
        sha512 = "7a28d5a7c16e0ae8f164f8768ae353b9486d26d4c25f726880d66d402ef4316a884b367b1260d2072dd6f8571250da0aa4c452551d815101c867791b4f6ff644";
      };
      aarch64-linux = fetchurl {
        url = "https://thaura.ai/downloads/Thaura-${finalAttrs.version}-arm64.AppImage";
        sha512 = "19218f84b219cdf679d3e1d2c815fbc828c737fa6957715fed0efcdd68194e8631c669a32a0afbd99d662ec5b4a860e4217270aa362cdc637999be5cb51c89e6";
      };
    }
    .${stdenv.hostPlatform.system};

  extraInstallCommands =
    let
      desktopItem = makeDesktopItem {
        name = "thaura";
        desktopName = "Thaura";
        icon = fetchurl {
          url = "https://thaura.ai/downloads/thaura-icon.png";
          hash = "sha256-9DsZNt3vx+wUrCZqiClxyPa6bPGI31cs2cWbf8eAEsw=";
        };

        comment = "Privacy-first AI desktop app";
        exec = "thaura";
        type = "Application";
        categories = [
          "Office"
          "Science"
          "Education"
        ];
        startupWMClass = "Thaura";
        terminal = false;
      };
    in
    ''
      mkdir "$out"/share
      ln -s ${desktopItem}/share/applications "$out"/share
    '';

  # TODO write passthru.updateScript
  # https://thaura.ai/downloads/latest-linux.yml
  # https://thaura.ai/downloads/latest-linux-arm64.yml
  # passthru.updateScript = ...

  meta = {
    description = "Desktop AI client";
    homepage = "https://thaura.ai";
    downloadPage = "https://thaura.ai/download";
    license = lib.licenses.unfree;
    sourceProvenance = lib.sourceTypes.binaryNativeCode;
    maintainers = [ lib.maintainers.me-and ];
    mainProgram = "thaura";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})

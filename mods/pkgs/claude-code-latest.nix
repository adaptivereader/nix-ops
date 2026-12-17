{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.351";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "1csqscdl6avz8ki35i33synnrayi673mc131n2msgv29k3hsq9r0";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "03r0bf321n8xfggsq5g6d5fvhbi6k92vwgigrwv6nkn164qrjccs";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "1blglgdi0m30ky4dkkn4am5i7chvv6nxw2hd7i8dcxplml7v63fd";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "07vn64hsbj4nbykrml2582izp5b6sznz819kj2xcqa9b5lh3z95m";
    };
  };

  platform = platformMap.${stdenv.hostPlatform.system}
    or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  src = fetchurl {
    url = "https://registry.npmjs.org/@anthropic-ai/claude-code-${platform.npmPlatform}/-/claude-code-${platform.npmPlatform}-${version}.tgz";
    inherit (platform) sha256;
  };
in
stdenv.mkDerivation {
  pname = "claude-code-latest";
  inherit version src;

  sourceRoot = "package";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    install -m755 claude $out/bin/claude
    runHook postInstall
  '';

  meta = with lib; {
    description = "Claude Code CLI - AI-powered coding assistant by Anthropic";
    homepage = "https://github.com/anthropics/claude-code";
    license = licenses.unfree;
    platforms = [ "aarch64-darwin" "x86_64-darwin" "x86_64-linux" "aarch64-linux" ];
    mainProgram = "claude";
  };
}

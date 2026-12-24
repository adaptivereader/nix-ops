{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.357";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "0s0cnsq63ynk00qa6pni7nc6fp8cb9h74al3804gg43sfg7ax1x1";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1iifl720cmanaxqkhc752slgwi1bq7f1ghgkyjxmr8ny4akyh6w9";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0mhc8cf6lql6w9arwm0bdivqj79g0mf3psbyklxkf8h2l2a1y5yn";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0ixix24qrx92knah4jaa5k4xb5sh74zdnzdhrjihq4lmlqdq660y";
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

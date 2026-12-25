{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.358";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "1vhhffh8lqaf7vq0yvx11fpi8kszfcrpqr203fzv5bka88q5ad5v";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1cvb5yzjz1nfyvx17wdw2rfn57x2z3ky6w05r4p52paqy2pxy7yy";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "12inhg6p9rn3fkgi0vqmzbgs2f8bsk5y1wpri5vz51zcc5y9r91d";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0i1qd4ih3j0annwbjcririfghj73jjg0mlfvlcmip0jhpap884j8";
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

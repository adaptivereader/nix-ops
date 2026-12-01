{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.333";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "028j81g675fh4mc86n9l0hd98m1ac63x8ccqj5ba84wxzanpr8ny";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1plsl20b7g7v1yxdys87js2x24dh92hpg8kfhpr8dsr5nczf7y3q";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0673d6v7gwlmak36gnqw5yjjnmgfyl78x83j1wmxnp9ycnimf16h";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0gbwvbycgyb1xdcblhhs9ml7774dnir37ifgwybrlkqih8szzwg4";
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

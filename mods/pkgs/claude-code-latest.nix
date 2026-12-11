{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.341";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "16fj7ckw78bkdm151lvawmh7b09bsl5fydkqrp8npp6i67nh5f4b";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "148kmkm4vfrc1gjaymn7zbmdn8s3d1jvyjaafymiqx3qad7drsyg";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0r83465k06z18gn10mw8n78nz36yj1nddkq8zcbl6wp4y1h8dzp2";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "057cm9q87k7nnczrgpsik8rx22ah9vq00nmagvhj2wbxw01m516p";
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

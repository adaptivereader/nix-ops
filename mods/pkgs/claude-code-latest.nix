{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.352";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "145a5n7jypgv6yf5ppvir86z2ny164i316080d266n6kx6da3j4r";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1v4grjz01pq0vypvv79mn88srwqmpwgcywl7g26qdscqmlvsl8fs";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "1dmj684hrqpsq6rbfc7asj62lc3zqclamvrn2dj92sf92zk5yv5a";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0c8bj274i39y9pjixj5945qc0kdcrsqnqi4x53lbhgms7831bx1l";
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

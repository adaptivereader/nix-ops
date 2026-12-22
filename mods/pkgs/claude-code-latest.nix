{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.354";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "0hc4qcdlhdhwq94ykdaqjk6mngnkjvz46yn5j0cna7ik23qnn22s";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "0alxv1lx1rsqpiglb468zdrwaybwvhfg6lc87ls8miwxjwqc0ni4";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "1qihc01rpqvqdkfa0wq5fsby9k5p82han9caxg3fn182ymp45n1d";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "1dccv9wg0c1njnk8f4b72cy202b90jb5g2nyk3szrdsb73blhnd0";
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

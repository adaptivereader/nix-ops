{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.346";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "1cd3klnkwnlz45mlmiab04hc6d5yblr9s1qnrid0l0zjwzci8bh2";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "09aqyb0rlrppgws5p33b3ll060l2896avg46ckl5l8lg4afl0q7v";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "16mx2wm80w1ganvw2g0c43ikgqy7c6zmk287izwgari44dbh44wr";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0qmykfkc7qy7hrdh753aiidswv9b4z78bbbwn5sz0k471n7rbcqc";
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

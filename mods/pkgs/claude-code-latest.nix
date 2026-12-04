{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.336";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "1qn6xvvs21f85x92bkmk10qd6ag9fm23rn5crg07jczk33crx0xa";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "028isz0ld7fgw73qkfwqirk7gbfp6717glvxs6qsd0l3jmwm1ia1";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0q12shbqwbbai5vpri8r08swrs6yiqw819c293f7zi0vab682ifk";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "1p19w8a9pls4gs6gpn6ha39h0msqzlkvjx4dmq15h1mkr5380z3h";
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

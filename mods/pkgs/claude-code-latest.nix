{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.335";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "13bb7v568lnkpkbmnfcky1nybkxzszwkq1iis6dyli3bm83nqw9p";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1pqnrkiyhi52bz20flgmhl1cnlwsl89a1l4wx9xzqy42adijsdqf";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0bwjgsfm1lcgw5ddj4glpzyywjljx9mzrqxv0p98jmy74bnslhwz";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "1lgwgj2gd346kpp7iwnq7wsq1qdn17asba3z5cxbs3p655byz57y";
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

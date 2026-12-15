{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.347";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "04mg4lxfwjixvi8qrfrglhflzavicw06sg1wlhi5cn147jaw8929";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1c6jjx6g6hgmd8qh6gd2rd053bk4jhaj6w8gl37yq0z024sbhw8f";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "0kgsmwcf460s2myc40ixyb7qskph4bfzaqq1v82m7b1wbxn298mx";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "12kxnnrinpd5afcb9xr1yc5fh8029jia2n1h4v9vbny7vbhhy9ik";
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

{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.334";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "0l45h56ww6bz2j9y4jhvplnn9dqxl05smyxdkg7x4pczkx8xsgqx";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "19z7yb19pwpyxh6fmqmz6li7xdywppyb60i3fzi4z2hw8lccd1gb";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "04a528pfngpmx8xdq3mdf015d25c7172ik9mwbhnl6q7jqza17bw";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0m6vjr34ymbv4s3w92bggjgknp4525yk99v3slx9vh27p9pym3sp";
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

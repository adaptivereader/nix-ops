{ lib
, stdenv
, fetchurl
, autoPatchelfHook
}:

let
  version = "2.1.356";

  platformMap = {
    "aarch64-darwin" = {
      npmPlatform = "darwin-arm64";
      sha256 = "1rgyz5xsrnlw4hj04hy2ddrmya6grsw0340y2sk93yx3zx5swyq1";
    };
    "x86_64-darwin" = {
      npmPlatform = "darwin-x64";
      sha256 = "1szs0qax73z7vg2ml7i4mdy687gials31wvn1ypgqqbk7204jnmw";
    };
    "x86_64-linux" = {
      npmPlatform = "linux-x64";
      sha256 = "1ln00rv973q8c4zzdahlh0mr097i0d1v8g0apjlqqpjmscrv7pxl";
    };
    "aarch64-linux" = {
      npmPlatform = "linux-arm64";
      sha256 = "0kkwja74b69nm18nn0ynh9rbskdhwkw9np6g3hz1cgfxqbgl28rq";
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

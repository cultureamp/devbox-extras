# get updated hashes with:
# `nix hash convert --hash-algo sha256 --to sri $(nix-prefetch-url --unpack https://github.com/warpstreamlabs/bento/releases/download/v${version}/bento_${version}_${os}_${arch}.tar.gz)`

{ system, lib, stdenv, fetchzip }:
let
  inherit (lib) licenses;
  pname = "bento-${version}";
  version = "1.4.0";

  sources = {
    x86_64-darwin = {
      platform = "darwin_amd64";
      hash = "sha256-R+SC8u2Nje6tDCb5jzxQ+o/wHe9NFYDTBr05tuU+DUY=";
    };
    aarch64-darwin = {
      platform = "darwin_arm64";
      hash = "sha256-Db1u1MmPRLLcH8q4sGqr29UqJqNJf7XTNAoxU023K60=";
    };
    x86_64-linux = {
      platform = "linux_amd64";
      hash = "sha256-uIbVjGbMM/jawrKiFKoVpUtilgek9APym78C015zFDg=";
    };
    aarch64-linux = {
      platform = "linux_arm64";
      hash = "sha256-jNz/LXbfwHkDdyy4EFGIbp3P2sq6fFedCU7trYryhlg=";
    };
  };

  source = sources.${system} or (abort "unsupported system: ${system}");
in

stdenv.mkDerivation {
  inherit pname version;

  src = fetchzip {
    url = "https://github.com/warpstreamlabs/bento/releases/download/v${version}/bento_${version}_${source.platform}.tar.gz";
    inherit (source) hash;
    stripRoot = false;
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp bento $out/bin/bento
    runHook postInstall
  '';

  dontStrip = true;

  meta = with lib; {
    description = "Fancy stream processing made operationally mundane";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
  };
}

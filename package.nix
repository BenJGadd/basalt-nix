# Basalt's official Linux release, unpacked as it is, with its programs pointed at nixpkgs' CUDA
# libraries and the NixOS GPU driver. sources.json says which release.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  autoAddDriverRunpath,
  cudaPackages_13,
  ffmpeg,
  python3,
}:
let
  source = lib.importJSON ./sources.json;
  inherit (source) version;

  # The packages in upstream's requirements.txt, for `basalt serve`.
  python = python3.withPackages (
    ps: with ps; [
      numpy
      jinja2
      markupsafe
      regex
      pyyaml
      tqdm
      pillow
      pypdf
      psutil
    ]
  );
in
stdenv.mkDerivation {
  pname = "basalt";
  inherit version;

  src = fetchurl { inherit (source) url sha256; };

  nativeBuildInputs = [
    autoPatchelfHook
    autoAddDriverRunpath
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    cudaPackages_13.cuda_cudart
    cudaPackages_13.libcublas
  ];

  dontConfigure = true;
  dontBuild = true;

  # The release keeps everything under one folder, and `basalt serve` finds that folder from its
  # own path, then runs `.venv/bin/python` inside it. So the folder goes in as it is.
  installPhase = ''
    runHook preInstall
    mkdir -p $out/.venv/bin
    cp -r . $out/
    ln -s ${python}/bin/python3 $out/.venv/bin/python
    runHook postInstall
  '';

  # Video input loads FFmpeg only when it is needed, so the linker can't see it. This puts it on
  # the programs' search path anyway.
  runtimeDependencies = [ ffmpeg.lib ];

  meta = {
    description = "Local inference engine for NVIDIA Blackwell (unofficial package of the upstream release)";
    homepage = "https://basaltllm.com";
    license = lib.licenses.mit;
    mainProgram = "basalt";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}

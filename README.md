<div align="center">

<br>
<p>
  <img src="assets/basalt.svg" height="64" alt="Basalt">
  <img src="assets/plus.svg" height="64" alt="+">
  <img src="https://raw.githubusercontent.com/NixOS/nixos-artwork/master/logo/nix-snowflake-colours.svg" height="64" alt="Nix">
</p>

# basalt-nix

A Nix package that runs Basalt's official prebuilt Linux release on NixOS.

<p>
  <a href="https://github.com/jesdga95/basalt/releases/latest"><img src="https://img.shields.io/github/v/release/jesdga95/basalt?display_name=tag&amp;label=Basalt&amp;style=flat-square&amp;labelColor=2F353D&amp;color=F2662B" alt="Latest Basalt release"></a>&nbsp;
  <a href="https://github.com/BenJGadd/basalt-nix?tab=MIT-1-ov-file"><img src="https://img.shields.io/badge/license-MIT-1A1E24?style=flat-square&amp;labelColor=2F353D" alt="MIT"></a>&nbsp;
  <img src="https://img.shields.io/badge/platform-x86__64--linux-1A1E24?style=flat-square&amp;labelColor=2F353D" alt="x86_64 Linux">&nbsp;
  <a href="https://github.com/jesdga95/basalt/releases"><img src="https://img.shields.io/badge/binary-official%20release-1A1E24?style=flat-square&amp;labelColor=2F353D" alt="Official release"></a>
</p>

</div>

## Use

```sh
nix run github:BenJGadd/basalt-nix -- --version
```

As a flake input, on NixOS:

```nix
{
  inputs.basalt.url = "github:BenJGadd/basalt-nix";
  inputs.basalt.inputs.nixpkgs.follows = "nixpkgs"; # optional

  # in a nixosSystem's modules:
  #   basalt.nixosModules.default   (adds pkgs.basalt)
  #   { environment.systemPackages = [ pkgs.basalt ]; }
}
```

Or take only the package: `basalt.packages.x86_64-linux.default`, or the overlay
`basalt.overlays.default`. Update with `nix flake update basalt`.

Basalt needs CUDA's libraries, which are unfree. The flake's own packages allow them; with the
overlay, your nixpkgs has to allow them (`nixpkgs.config.allowUnfreePredicate`).

## Overview

The flake downloads Basalt's official Linux tarball and keeps it as it is, without recompiling.
The only change is where the programs look for libraries: nixpkgs' CUDA 13 runtime and cuBLAS,
the NixOS GPU driver, and FFmpeg for video input. `basalt serve` runs Basalt's own Python server
with the packages from upstream's `requirements.txt`, taken from nixpkgs.

`update.sh` writes `sources.json`. It holds the pinned release and its sha256, copied from
[Basalt's GitHub releases](https://github.com/jesdga95/basalt/releases).

`tests/run.nix` must pass for every new release. It needs no GPU. It checks that every program
finds its libraries, that the version matches, and that `basalt serve`, with upstream's stand-in
engine, answers a chat request.


Basalt runs on NVIDIA Blackwell GPUs (`sm_120`).

## License

Basalt's binary, packaged for nix. Not an official Basalt package.

This packaging is MIT. Basalt is MIT.

The Basalt logo is from [Basalt's repository](https://github.com/jesdga95/basalt). The Nix
snowflake is from [nixos-artwork](https://github.com/NixOS/nixos-artwork), CC BY 4.0.

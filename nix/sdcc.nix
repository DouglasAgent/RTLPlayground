# Patched SDCC 4.6.0, the nix equivalent of sdcc/build.sh.
# The patches in sdcc/ fix miscompilations of this code (see README.md).
{
  lib,
  stdenv,
  fetchurl,
  bison,
  flex,
  boost,
  texinfo,
  zlib,
}:

let
  patchDir = ../sdcc;
  # Keep the same port selection as sdcc/build.sh: only mcs51 (and the
  # ports nobody bothered to disable) are built.
  disabledPorts = [
    "z80" "z180" "r2k" "r2ka" "r3ka" "r4k" "r5k" "r6k" "sm83" "tlcs90"
    "ez80" "ez80_z80" "z80n" "r800" "ds390" "ds400" "pic14" "pic16"
    "hc08" "s08" "stm8" "pdk13" "pdk14" "pdk15" "mos6502" "mos65c02"
    "huc6280" "f8" "f8l"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sdcc-rtlplayground";
  version = "4.6.0";

  src = fetchurl {
    url = "mirror://sourceforge/sdcc/sdcc/${finalAttrs.version}/sdcc-src-${finalAttrs.version}.tar.bz2";
    sha256 = "5fd6a93e5997ce01756868fe35e441095cfb637894a80c262514a634094973b6";
  };

  # The patches are written for `patch -p0`.
  patches = lib.sort lib.lessThan (
    map (f: patchDir + "/${f}") (
      lib.filter (lib.hasSuffix ".patch") (lib.attrNames (builtins.readDir patchDir))
    )
  );
  patchFlags = [ "-p0" ];

  nativeBuildInputs = [ bison flex texinfo ];
  buildInputs = [ boost zlib ];

  configureFlags =
    map (p: "--disable-${p}-port") disabledPorts
    ++ [ "--disable-sdcdb" "--disable-ucsim" "--disable-non-free" ];

  # SDCC's bundled gcc-derived cpp trips -Werror=format-security.
  hardeningDisable = [ "format" ];

  enableParallelBuilding = true;

  meta = {
    description = "SDCC ${finalAttrs.version} with the RTLPlayground mcs51 fixes";
    homepage = "https://sdcc.sourceforge.net/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})

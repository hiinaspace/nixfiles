# Adapt the upstream WiVRn flake / nixpkgs recipe for the Frame experiment.
# Override wivrn-src with path:/home/s/code/wivrn to build local modifications.
{ lib, wivrn, applyPatches, fetchFromGitLab, libpng, util-linux, src }:
let
  source = lib.cleanSourceWith {
    inherit src;
    filter = name: type:
      let base = baseNameOf name; in
      lib.cleanSourceFilter name type
      && !(lib.hasPrefix "build" base && type == "directory")
      && !(lib.hasPrefix "result" base);
  };
in (wivrn.override { cudaSupport = true; }).overrideAttrs (final: old: {
  pname = "wivrn-frame";
  version = "26.11-frame-abe0722";
  src = source;
  postUnpack = null;
  monado = applyPatches {
    src = fetchFromGitLab {
      domain = "gitlab.freedesktop.org";
      owner = "monado";
      repo = "monado";
      rev = lib.strings.trim (builtins.readFile (src + "/monado-rev"));
      hash = "sha256-yGkuD2jAG/ACSGkH1Cz8o23wHLtEqtNCUe2kS5OyC68=";
    };
    postPatch = ''${source}/patches/apply.sh ${source}/patches/monado/*'';
  };
  buildInputs = old.buildInputs ++ [ libpng ];
  nativeBuildInputs = old.nativeBuildInputs ++ [ util-linux ];
  cmakeFlags = (lib.filter (flag:
    !(lib.hasPrefix "-DGIT_" flag || lib.hasPrefix "-DFETCHCONTENT_SOURCE_DIR_MONADO" flag)
  ) old.cmakeFlags) ++ [
    "-DGIT_DESC=26.11-frame-abe0722"
    "-DGIT_COMMIT=abe0722ecc76f5fef40d01268396eadc503c4ee6"
    "-DFETCHCONTENT_SOURCE_DIR_MONADO=${final.monado}"
  ];
})

{
  description = "eigen-qld allow to use the QLD QP solver with the Eigen3 library.";

  inputs = {
    mc-rtc-nix.url = "github:mc-rtc/nixpkgs";
    flake-parts.follows = "mc-rtc-nix/flake-parts";
    systems.follows = "mc-rtc-nix/systems";

    ccache-trigger.url = "github:boolean-option/true";
  };

  outputs =
    inputs:
    inputs.mc-rtc-nix.lib.mkFlakoboros inputs (
      { lib, ... }:
      let
        cppStandards = [
          "17"
          "20"
        ];
        mkCppOverlay = std: _final: prev: {
          eigen-qld = prev.eigen-qld.overrideAttrs {
            cmakeFlags = prev.eigen-qld.cmakeFlags ++ [ "-DCMAKE_CXX_STANDARD=${std}" ];
          };
        };
      in
      {
        overrideAttrs.eigen-qld = { pkgs-final, drv-prev, ... }: {
          src = lib.cleanSource ./.;
          buildInputs = (drv-prev.buildInputs or [ ]) ++ [ pkgs-final.jrl-cmakemodulesv2 ];
          outputs = [
            "out"
            "doc"
          ];
          cmakeFlags = (drv-prev.cmakeFlags or [ ]) ++ [
            (lib.cmakeBool "BUILD_DOCUMENTATION" true)
            (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
          ];
          nativeBuildInputs = (drv-prev.nativeBuildInputs or [ ]) ++ (with pkgs-final; [
            cmake
            doxygen
            graphviz
            jrl-cmakemodulesv2
          ]);
          dontWrapQtApps = true; # FIXME
        };
        extends = lib.foldl' (acc: std: acc // { "cpp${std}" = mkCppOverlay std; }) { } cppStandards;
      }
    );
}

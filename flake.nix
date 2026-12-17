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
        overrideAttrs.eigen-qld =
          { pkgs-final, drv-prev, ... }:
          let
            fontconfigFile = pkgs-final.runCommand "eigen-qld-fontconfig" { } ''
              sed 's#/var/cache/fontconfig#/tmp/eigen-qld-fontconfig/system#' \
                ${pkgs-final.fontconfig.out}/etc/fonts/fonts.conf > $out
            '';
          in
          {
            src = lib.cleanSource ./.;
            buildInputs = (drv-prev.buildInputs or [ ]) ++ [ pkgs-final.jrl-cmakemodulesv2 ];
            outputs = [
              "out"
              "doc"
            ];
            cmakeFlags = (drv-prev.cmakeFlags or [ ]) ++ [
              (lib.cmakeBool "PYTHON_BINDING" true)
              (lib.cmakeBool "PYTHON_DOCUMENTATION" true)
              (lib.cmakeBool "BUILD_DOCUMENTATION" true)
              (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
            ];
            nativeBuildInputs =
              (drv-prev.nativeBuildInputs or [ ])
              ++ (with pkgs-final; [
                cmake
                doxygen
                graphviz
                jrl-cmakemodulesv2
                python3Packages.nanobind
                python3Packages.python
                python3Packages.pythonImportsCheckHook
                python3Packages.pytestCheckHook
                sphinx
                sphinx-cmake
                python3Packages.sphinx-autodoc2
                python3Packages.sphinx-book-theme
              ]);
            propagatedBuildInputs = with pkgs-final; [
              python3Packages.nanoeigenpy
              python3Packages.nanobind
              python3Packages.numpy
            ];
            dontWrapQtApps = true; # FIXME
            pythonImportsCheck = [ "eigen_qld" ];
            pytestFlagsArray = [ "$src/binding/nanobind/tests" ];
            env.FONTCONFIG_FILE = fontconfigFile;
            env.XDG_CACHE_HOME = "/tmp/eigen-qld-fontconfig";
          };
        pyPackages = {
          eigen-qld =
            {
              pkgs,
              toPythonModule,
            }:
            (toPythonModule (pkgs.eigen-qld.override { }));
        };
        extends = lib.foldl' (acc: std: acc // { "cpp${std}" = mkCppOverlay std; }) { } cppStandards;
      }
    );
}

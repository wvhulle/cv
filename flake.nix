{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      forEachSupportedSystem =
        buildOutputsForSystem:
        nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ] (
          system: buildOutputsForSystem nixpkgs.legacyPackages.${system}
        );
    in
    {
      packages = forEachSupportedSystem (pkgs: rec {
        resume-pdf =
          let
            resumeSourceFiles = pkgs.lib.fileset.toSource {
              root = ./.;
              fileset = pkgs.lib.fileset.unions [
                ./resume.typ
                ./template.typ
                ./willem.jpg
              ];
            };
          in
          pkgs.runCommand "willem-vanhulle-resume" { nativeBuildInputs = [ pkgs.typst ]; } ''
            mkdir -p $out
            typst compile \
              --ignore-system-fonts \
              --font-path ${pkgs.fira-sans}/share/fonts \
              --font-path ${pkgs.nerd-fonts.fira-code}/share/fonts \
              --root ${resumeSourceFiles} \
              ${resumeSourceFiles}/resume.typ \
              $out/resume.pdf
          '';
        default = resume-pdf;
      });

      devShells = forEachSupportedSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.typst
            pkgs.tinymist
          ];
        };
      });
    };
}

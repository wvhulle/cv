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
      packages = forEachSupportedSystem (
        pkgs:
        let
          resumeSourceFiles = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./resume.typ
              ./template.typ
              ./willem.jpg
            ];
          };
          typstCompileResume = pkgs.lib.concatStringsSep " " [
            "typst compile"
            "--ignore-system-fonts"
            "--font-path ${pkgs.fira-sans}/share/fonts"
            "--font-path ${pkgs.nerd-fonts.fira-code}/share/fonts"
            "--root ${resumeSourceFiles}"
          ];
        in
        rec {
          resume-pdf = pkgs.runCommand "willem-vanhulle-resume" { nativeBuildInputs = [ pkgs.typst ]; } ''
            mkdir -p $out
            ${typstCompileResume} ${resumeSourceFiles}/resume.typ $out/resume.pdf
          '';

          resume-site =
            pkgs.runCommand "willem-vanhulle-resume-site"
              {
                nativeBuildInputs = [
                  pkgs.typst
                  pkgs.woff2
                ];
                webFontFiles = [
                  "${pkgs.fira-sans}/share/fonts/truetype/FiraSans-Regular.ttf"
                  "${pkgs.fira-sans}/share/fonts/truetype/FiraSans-Italic.ttf"
                  "${pkgs.fira-sans}/share/fonts/truetype/FiraSans-Bold.ttf"
                ];
              }
              ''
                mkdir -p $out
                ${typstCompileResume} --features html --format html ${resumeSourceFiles}/resume.typ $out/index.html
                substituteInPlace $out/index.html \
                  --replace-fail '</head>' '<link rel="stylesheet" href="resume.css"></head>'
                cp ${./resume.css} $out/resume.css
                cp ${resume-pdf}/resume.pdf $out/resume.pdf
                install -Dm 0644 -t $out/fonts $webFontFiles
                for font_file in $out/fonts/*.ttf; do woff2_compress "$font_file"; done
                rm $out/fonts/*.ttf
              '';

          default = resume-pdf;
        }
      );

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

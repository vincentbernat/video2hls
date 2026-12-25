{
  description = "Convert a video into a set of files to play it using HLS";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { self, nixpkgs }:
    let
      systems = nixpkgs.lib.systems.flakeExposed;
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system: f nixpkgs.legacyPackages.${system}
        );
    in
    {
      packages = forAllSystems (pkgs: {
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.video2hls;
        video2hls = pkgs.stdenvNoCC.mkDerivation {
          pname = "video2hls";
          version = self.shortRev or self.dirtyShortRev or "dev";
          src = self;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          buildInputs = [ (pkgs.python3.withPackages (ps: [ ps.babel ])) ];
          dontBuild = true;
          installPhase = ''
            runHook preInstall
            install -Dm755 video2hls $out/bin/video2hls
            wrapProgram $out/bin/video2hls --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.ffmpeg ]}
            runHook postInstall
          '';
          meta = {
            inherit (import ./flake.nix) description;
            homepage = "https://github.com/vincentbernat/video2hls";
            license = pkgs.lib.licenses.isc;
            mainProgram = "video2hls";
          };
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ self.packages.${pkgs.stdenv.hostPlatform.system}.video2hls ];
          packages = [ pkgs.ffmpeg ];
        };
      });
    };
}

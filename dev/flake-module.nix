{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    {
      # Build every skill package and the aggregate under `nix flake
      # check`, so a skill that fails to build fails the check rather
      # than only `nix build`. `default` is the aggregate again. Then run
      # each skill's "Your preferences" command line against a skill
      # folder symlinked into a fake Nix store.
      checks = removeAttrs self.packages.${system} [ "default" ] // {
        preferences-section-test = pkgs.runCommand "preferences-section-test" { } ''
          ${pkgs.bash}/bin/bash ${../tests/preferences-section-test.sh} ${../skills}
          touch $out
        '';
      };

      # `nix fmt` runs nixfmt over `.nix`, shfmt over `.sh`, yamlfmt over
      # `.yaml` / `.yml`, and markdown-sentence-per-line over `.md`; the
      # module also surfaces a `checks.${system}.treefmt` so `nix flake
      # check` fails on any unformatted file.
      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          shfmt.enable = true;
          yamlfmt.enable = true;
        };
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe inputs.document-skills.packages.${system}.markdown-sentence-per-line;
          includes = [ "*.md" ];
        };
      };

      devshells.default = {
        name = "rust-skills";
        motd = ''
          {bold}{14}🚀 Entering rust-skills dev shell{reset}
          Run {bold}menu{reset} to list available commands.
        '';
        commands = [
          # ci
          {
            name = "check";
            category = "ci";
            help = "Run all flake checks";
            command = "nix flake check";
          }

          # dev
          {
            name = "fmt";
            category = "dev";
            help = "Format all files";
            command = "nix fmt";
          }

          # maintenance
          {
            name = "update-flake";
            category = "maintenance";
            help = "Update flake inputs";
            command = "nix flake update";
          }
        ];
      };
    };
}
